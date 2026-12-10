package com.xgh.nexus.people;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.xgh.nexus.common.dto.IdName;
import com.xgh.nexus.common.error.ApiException;
import com.xgh.nexus.common.error.ErrorCode;
import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.paths.ProgressService;
import com.xgh.nexus.people.PeopleDirectory.Person;
import com.xgh.nexus.people.PeopleDtos.CompletedPath;
import com.xgh.nexus.people.PeopleDtos.CreatedPersonResponse;
import com.xgh.nexus.people.PeopleDtos.OnboardingAssignment;
import com.xgh.nexus.people.PeopleDtos.OrgNode;
import com.xgh.nexus.people.PeopleDtos.PersonRequest;
import com.xgh.nexus.people.PeopleDtos.PersonResponse;
import com.xgh.nexus.people.PeopleDtos.PersonSummary;
import com.xgh.nexus.people.PeopleDtos.Profile;
import com.xgh.nexus.people.PeopleDtos.Report;
import com.xgh.nexus.people.PeopleDtos.ResponsibilitiesResponse;
import com.xgh.nexus.people.PeopleDtos.Responsibility;
import com.xgh.nexus.people.PeopleDtos.StatusResponse;

/** docs/api/pessoas.md: organograma, perfil, cadastro e status. */
@Service
public class PeopleService {

	static final String PERSON_NOT_FOUND = "Pessoa não encontrada.";

	private final JdbcClient jdbc;
	private final PeopleDirectory directory;
	private final ProgressService progress;
	private final PasswordEncoder passwordEncoder;

	public PeopleService(JdbcClient jdbc, PeopleDirectory directory, ProgressService progress,
			PasswordEncoder passwordEncoder) {
		this.jdbc = jdbc;
		this.directory = directory;
		this.progress = progress;
		this.passwordEncoder = passwordEncoder;
	}

	// ---------------------------------------------------------------- organograma e perfil

	/** RF08. Só ativos; quem não tem gestor ativo vira raiz. Filhos em ordem alfabética. */
	@Transactional(readOnly = true)
	public List<OrgNode> orgChart() {
		Map<Long, Person> people = directory.all();
		List<Person> active = people.values().stream().filter(Person::active).sorted(PeopleDirectory::byName).toList();
		List<OrgNode> roots = new ArrayList<>();
		for (Person p : active) {
			Person manager = p.managerId() == null ? null : people.get(p.managerId());
			if (manager == null || !manager.active()) {
				roots.add(node(p, active));
			}
		}
		return roots;
	}

	private OrgNode node(Person p, List<Person> active) {
		List<OrgNode> children = active.stream().filter(c -> p.id().equals(c.managerId()))
				.map(c -> node(c, active)).toList();
		return new OrgNode(p.id(), p.name(), p.position().name(), p.mainTeam(), p.initials(), children);
	}

	/** RF15, RN13, RN17 a RN20, RN08. */
	@Transactional(readOnly = true)
	public Profile profile(Long id, CurrentUser me) {
		Map<Long, Person> people = directory.all();
		Person p = people.get(id);
		if (p == null || (!p.active() && !me.is(Role.RH))) {
			throw new ApiException(ErrorCode.NOT_FOUND, PERSON_NOT_FOUND);
		}
		Person manager = p.managerId() == null ? null : people.get(p.managerId());
		List<Report> reports = directory.directReports(p.id(), people.values()).stream()
				.map(r -> new Report(r.id(), r.name(), r.position().name())).toList();
		List<CompletedPath> completed = progress.completedPaths(p.id()).stream()
				.map(c -> new CompletedPath(c.pathId(), c.title(), c.completedAt())).toList();
		boolean seesEducation = p.showEducation() || p.id().equals(me.id()) || me.is(Role.RH);
		return new Profile(p.id(), p.name(), p.email(), p.initials(), p.role(), p.active(), p.position(), p.unit(),
				p.teams(), manager == null ? null : manager.ref(), p.admissionDate(), reports,
				responsibilities(p.id()), completed, p.showEducation(), seesEducation ? p.education() : null,
				me.id().equals(p.managerId()));
	}

	/** RF09, RN08: só o gestor direto. Troca a lista inteira. */
	@Transactional
	public ResponsibilitiesResponse replaceResponsibilities(Long id, List<String> items, CurrentUser me) {
		Person p = activePerson(id, me);
		if (!me.id().equals(p.managerId())) {
			throw new ApiException(ErrorCode.FORBIDDEN, "Só o gestor direto pode editar as responsabilidades.");
		}
		if (items == null) {
			throw ApiException.validation("responsibilities", "Informe a lista de responsabilidades");
		}
		if (items.size() > 10) {
			throw ApiException.validation("responsibilities", "No máximo 10 responsabilidades");
		}
		List<String> clean = new ArrayList<>();
		for (String item : items) {
			String text = item == null ? "" : item.trim();
			if (text.length() < 2 || text.length() > 255) {
				throw ApiException.validation("responsibilities",
						"Cada responsabilidade precisa ter entre 2 e 255 caracteres");
			}
			clean.add(text);
		}
		jdbc.sql("DELETE FROM responsibilities WHERE user_id = ?").param(id).update();
		for (int i = 0; i < clean.size(); i++) {
			jdbc.sql("INSERT INTO responsibilities (user_id, description, position) VALUES (?, ?, ?)")
					.params(id, clean.get(i), i + 1).update();
		}
		return new ResponsibilitiesResponse(id, responsibilities(id));
	}

	private List<Responsibility> responsibilities(Long userId) {
		return jdbc.sql("SELECT id, description FROM responsibilities WHERE user_id = ? ORDER BY position, id")
				.param(userId).query(Responsibility.class).list();
	}

	// ---------------------------------------------------------------- cadastro (RH)

	/** RF01. {@code q} sem diferenciar maiúsculas nem acentos: a collation do MySQL (ai_ci) cuida disso. */
	@Transactional(readOnly = true)
	public List<PersonSummary> list(String q, Boolean active) {
		Map<Long, Person> people = directory.all();
		Set<Long> matches = new HashSet<>(jdbc.sql("""
				SELECT id FROM users
				WHERE (:q IS NULL OR name LIKE CONCAT('%', :q, '%') OR email LIKE CONCAT('%', :q, '%'))
				  AND (:active IS NULL OR active = :active)
				""").param("q", q == null || q.isBlank() ? null : q.trim()).param("active", active)
				.query(Long.class).list());
		return people.values().stream().filter(p -> matches.contains(p.id())).sorted(PeopleDirectory::byName)
				.map(p -> summary(p, people)).toList();
	}

	private static PersonSummary summary(Person p, Map<Long, Person> people) {
		Person manager = p.managerId() == null ? null : people.get(p.managerId());
		return new PersonSummary(p.id(), p.name(), p.email(), p.role(), p.active(), p.position(), p.unit(),
				p.teams(), manager == null ? null : manager.ref());
	}

	/** RF01, RN01 e RF33: cria a conta e já atribui a trilha de onboarding. */
	@Transactional
	public CreatedPersonResponse create(PersonRequest req) {
		Map<String, String> fields = validateReferences(req, null);
		if (req.password() == null) {
			fields.putIfAbsent("password", "A senha precisa ter pelo menos 8 caracteres");
		}
		failIfAny(fields);
		requireUniqueEmail(req.email(), null);

		var key = new GeneratedKeyHolder();
		jdbc.sql("""
				INSERT INTO users (name, email, password_hash, role, position_id, unit_id, manager_id, buddy_id,
				                   admission_date, birth_date)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
				""").params(req.name(), req.email(), passwordEncoder.encode(req.password()), req.role().name(),
				req.positionId(), req.unitId(), req.managerId(), req.buddyId(), req.admissionDate(), req.birthDate())
				.update(key, "id");
		Long id = key.getKey().longValue();
		saveTeams(id, req.teamIds());

		OnboardingAssignment onboarding = jdbc.sql("""
				SELECT id, title, due_days FROM paths WHERE onboarding ORDER BY id LIMIT 1
				""").query((rs, n) -> {
			int days = rs.getObject("due_days") == null ? 30 : rs.getInt("due_days");
			return new OnboardingAssignment(rs.getLong("id"), rs.getString("title"), true, "AUTO",
					req.admissionDate().plusDays(days));
		}).optional().orElse(null);
		if (onboarding != null) {
			jdbc.sql("""
					INSERT INTO assignments (user_id, path_id, mandatory, due_date, origin)
					VALUES (?, ?, TRUE, ?, 'AUTO')
					""").params(id, onboarding.pathId(), onboarding.dueDate()).update();
		}

		PersonResponse saved = response(id);
		return new CreatedPersonResponse(saved.id(), saved.name(), saved.email(), saved.role(), saved.active(),
				saved.position(), saved.unit(), saved.teams(), saved.manager(), saved.buddy(), saved.admissionDate(),
				saved.birthDate(), onboarding);
	}

	/** Mesmo corpo do cadastro. Senha opcional; o onboarding não é atribuído de novo. RN04 sem ciclos. */
	@Transactional
	public PersonResponse update(Long id, PersonRequest req) {
		if (directory.find(id).isEmpty()) {
			throw new ApiException(ErrorCode.NOT_FOUND, PERSON_NOT_FOUND);
		}
		failIfAny(validateReferences(req, id));
		requireUniqueEmail(req.email(), id);
		checkNoCycle(id, req.managerId());

		jdbc.sql("""
				UPDATE users SET name = ?, email = ?, role = ?, position_id = ?, unit_id = ?, manager_id = ?,
				                 buddy_id = ?, admission_date = ?, birth_date = ?
				WHERE id = ?
				""").params(req.name(), req.email(), req.role().name(), req.positionId(), req.unitId(),
				req.managerId(), req.buddyId(), req.admissionDate(), req.birthDate(), id).update();
		if (req.password() != null) {
			jdbc.sql("UPDATE users SET password_hash = ? WHERE id = ?")
					.params(passwordEncoder.encode(req.password()), id).update();
		}
		jdbc.sql("DELETE FROM team_members WHERE user_id = ?").param(id).update();
		saveTeams(id, req.teamIds());
		return response(id);
	}

	/**
	 * RN04: a partir do gestor escolhido, sobe pela cadeia de gestores. Se chegar na própria pessoa, é ciclo
	 * (inclusive ser gestor de si mesmo).
	 */
	void checkNoCycle(Long personId, Long newManagerId) {
		if (newManagerId == null) {
			return;
		}
		if (newManagerId.equals(personId)) {
			throw new ApiException(ErrorCode.HIERARCHY_CYCLE, ErrorCode.HIERARCHY_CYCLE.defaultMessage(),
					Map.of("managerId", "Uma pessoa não pode ser gestora de si mesma"));
		}
		Map<Long, Person> people = directory.all();
		Set<Long> visited = new HashSet<>();
		Long current = newManagerId;
		while (current != null && visited.add(current)) {
			Person p = people.get(current);
			if (p == null) {
				return;
			}
			if (personId.equals(p.managerId())) {
				throw new ApiException(ErrorCode.HIERARCHY_CYCLE, ErrorCode.HIERARCHY_CYCLE.defaultMessage(),
						Map.of("managerId", people.get(newManagerId).name()
								+ " já está abaixo desta pessoa na hierarquia"));
			}
			current = p.managerId();
		}
	}

	/** RN02: nunca exclui. Inativa perde o acesso na hora (o filtro do JWT relê a pessoa a cada chamada). */
	@Transactional
	public StatusResponse changeStatus(Long id, boolean active, CurrentUser me) {
		if (directory.find(id).isEmpty()) {
			throw new ApiException(ErrorCode.NOT_FOUND, PERSON_NOT_FOUND);
		}
		if (!active) {
			if (id.equals(me.id())) {
				throw new ApiException(ErrorCode.VALIDATION_ERROR, "Você não pode inativar a própria conta.");
			}
			if (directory.hasActiveReports(id)) {
				throw new ApiException(ErrorCode.VALIDATION_ERROR,
						"Troque o gestor das pessoas da equipe antes de inativar.");
			}
		}
		jdbc.sql("UPDATE users SET active = ? WHERE id = ?").params(active, id).update();
		return new StatusResponse(id, active);
	}

	// ---------------------------------------------------------------- apoio

	private Person activePerson(Long id, CurrentUser me) {
		Person p = directory.find(id).orElse(null);
		if (p == null || (!p.active() && !me.is(Role.RH))) {
			throw new ApiException(ErrorCode.NOT_FOUND, PERSON_NOT_FOUND);
		}
		return p;
	}

	private PersonResponse response(Long id) {
		Map<Long, Person> people = directory.all();
		Person p = people.get(id);
		Person manager = p.managerId() == null ? null : people.get(p.managerId());
		Person buddy = p.buddyId() == null ? null : people.get(p.buddyId());
		return new PersonResponse(p.id(), p.name(), p.email(), p.role(), p.active(), p.position(), p.unit(),
				p.teams(), manager == null ? null : manager.ref(), buddy == null ? null : buddy.ref(),
				p.admissionDate(), p.birthDate());
	}

	/** Cargo, unidade, times, gestor e padrinho precisam existir (gestor e padrinho, ativos). */
	private Map<String, String> validateReferences(PersonRequest req, Long selfId) {
		Map<String, String> fields = new LinkedHashMap<>();
		if (!exists("positions", req.positionId())) {
			fields.put("positionId", "Escolha um cargo");
		}
		if (!exists("units", req.unitId())) {
			fields.put("unitId", "Escolha uma unidade");
		}
		for (Long teamId : req.teamIds()) {
			if (!exists("teams", teamId)) {
				fields.put("teamIds", "Time não encontrado");
			}
		}
		if (req.managerId() != null && !req.managerId().equals(selfId) && !activeUser(req.managerId())) {
			fields.put("managerId", "Gestor não encontrado ou inativo");
		}
		if (req.buddyId() != null && (req.buddyId().equals(selfId) || !activeUser(req.buddyId()))) {
			fields.put("buddyId", "Padrinho não encontrado ou inativo");
		}
		return fields;
	}

	private static void failIfAny(Map<String, String> fields) {
		if (!fields.isEmpty()) {
			throw new ApiException(ErrorCode.VALIDATION_ERROR, ErrorCode.VALIDATION_ERROR.defaultMessage(), fields);
		}
	}

	/** RN01: e-mail único entre ativos e inativos. */
	private void requireUniqueEmail(String email, Long exceptId) {
		long count = jdbc.sql("SELECT COUNT(*) FROM users WHERE email = ? AND (? IS NULL OR id <> ?)")
				.params(email, exceptId, exceptId).query(Long.class).single();
		if (count > 0) {
			throw new ApiException(ErrorCode.EMAIL_ALREADY_EXISTS, ErrorCode.EMAIL_ALREADY_EXISTS.defaultMessage(),
					Map.of("email", "Já existe uma pessoa com este e-mail"));
		}
	}

	private boolean exists(String table, Long id) {
		return id != null && jdbc.sql("SELECT COUNT(*) FROM " + table + " WHERE id = ?").param(id)
				.query(Long.class).single() > 0;
	}

	private boolean activeUser(Long id) {
		return jdbc.sql("SELECT COUNT(*) FROM users WHERE id = ? AND active").param(id).query(Long.class)
				.single() > 0;
	}

	private void saveTeams(Long userId, Collection<Long> teamIds) {
		for (Long teamId : new HashSet<>(teamIds)) {
			jdbc.sql("INSERT INTO team_members (team_id, user_id) VALUES (?, ?)").params(teamId, userId).update();
		}
	}
}
