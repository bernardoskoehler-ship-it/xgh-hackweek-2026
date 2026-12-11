package com.xgh.nexus.home;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.MonthDay;
import java.time.Period;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.xgh.nexus.comms.CommsService;
import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.common.time.Labels;
import com.xgh.nexus.home.HomeDtos.AgendaItem;
import com.xgh.nexus.home.HomeDtos.Contact;
import com.xgh.nexus.home.HomeDtos.CurrentPath;
import com.xgh.nexus.home.HomeDtos.Greeting;
import com.xgh.nexus.home.HomeDtos.Highlight;
import com.xgh.nexus.home.HomeDtos.Home;
import com.xgh.nexus.home.HomeDtos.NewsLink;
import com.xgh.nexus.home.HomeDtos.Onboarding;
import com.xgh.nexus.home.HomeDtos.PendingAction;
import com.xgh.nexus.home.HomeDtos.RhSummary;
import com.xgh.nexus.home.HomeDtos.TeamAlert;
import com.xgh.nexus.paths.ProgressService;
import com.xgh.nexus.paths.ProgressService.Assignment;
import com.xgh.nexus.paths.ProgressService.Catalog;
import com.xgh.nexus.paths.ProgressService.Learner;
import com.xgh.nexus.paths.ProgressService.Module;
import com.xgh.nexus.paths.ProgressService.PathInfo;
import com.xgh.nexus.paths.ProgressService.PathState;
import com.xgh.nexus.paths.ProgressService.Status;
import com.xgh.nexus.people.PeopleDirectory;
import com.xgh.nexus.people.PeopleDirectory.Person;
import com.xgh.nexus.people.Role;

/** docs/api/home.md: todos os blocos da página inicial numa chamada só, sempre do usuário do token. */
@Service
@Transactional(readOnly = true)
public class HomeService {

	static final int MAX_PENDING = 5;
	static final int MAX_HIGHLIGHTS = 6;
	static final int NEW_PERSON_DAYS = 30;
	static final int NEW_POLICY_DAYS = 7;

	private final JdbcClient jdbc;
	private final ProgressService progress;
	private final PeopleDirectory directory;
	private final CommsService comms;

	public HomeService(JdbcClient jdbc, ProgressService progress, PeopleDirectory directory, CommsService comms) {
		this.jdbc = jdbc;
		this.progress = progress;
		this.directory = directory;
		this.comms = comms;
	}

	public Home home(CurrentUser me) {
		LocalDate today = progress.today();
		Map<Long, Person> people = directory.all();
		Person self = people.get(me.id());
		Catalog catalog = progress.catalog();
		Learner learner = progress.learner(me.id());
		List<Assignment> assignments = progress.assignments(List.of(me.id()));

		Onboarding onboarding = null;
		CurrentPath current = null;
		LocalDateTime currentAssignedAt = null;
		for (Assignment a : assignments) {
			PathInfo path = catalog.paths().get(a.pathId());
			PathState s = progress.state(catalog, learner, a.pathId(), a);
			if (path.onboarding()) {
				if (onboarding == null && !s.completed()) {
					onboarding = new Onboarding(path.id(), path.title(), s.progressPercent(), nextTitle(catalog, s),
							s.nextCourseId(), moduleId(s), a.dueDate(), s.label());
				}
			}
			else if (s.status() == Status.IN_PROGRESS
					&& (currentAssignedAt == null || a.assignedAt().isAfter(currentAssignedAt))) {
				current = new CurrentPath(path.id(), path.title(), s.progressPercent(), nextTitle(catalog, s),
						s.nextCourseId(), moduleId(s));
				currentAssignedAt = a.assignedAt();
			}
		}

		List<NewsLink> news = comms.news(me.id(), false, 3).stream()
				.map(n -> new NewsLink(n.id(), n.title(), n.label())).toList();

		return new Home(
				new Greeting(self.firstName(), self.position().name(), self.mainTeam()),
				comms.moodOf(me.id(), today),
				onboarding,
				current,
				news,
				contacts(self, people),
				weekAgenda(me.id(), today),
				pendingActions(catalog, learner, assignments, today),
				highlights(self, people, today),
				teamAlerts(me.id(), people, catalog),
				me.is(Role.RH) ? rhSummary(people, catalog) : null);
	}

	private static String nextTitle(Catalog catalog, PathState s) {
		if (s.nextModule() != null) {
			return s.nextModule().title();
		}
		return s.nextCourseId() == null ? null : "Quiz: " + catalog.courses().get(s.nextCourseId()).title();
	}

	private static Long moduleId(PathState s) {
		return s.nextModule() == null ? null : s.nextModule().id();
	}

	/** Uma pessoa do RH (a ativa de menor id), o gestor direto e o padrinho. */
	private static List<Contact> contacts(Person self, Map<Long, Person> people) {
		List<Contact> contacts = new ArrayList<>();
		people.values().stream()
				.filter(p -> p.active() && p.role() == Role.RH && !p.id().equals(self.id()))
				.min(Comparator.comparing(Person::id))
				.ifPresent(rh -> contacts.add(new Contact(rh.id(), rh.firstName(), "RH")));
		Person manager = self.managerId() == null ? null : people.get(self.managerId());
		if (manager != null && manager.active()) {
			contacts.add(new Contact(manager.id(), manager.firstName(), "Meu gestor"));
		}
		Person buddy = self.buddyId() == null ? null : people.get(self.buddyId());
		if (buddy != null && buddy.active()) {
			contacts.add(new Contact(buddy.id(), buddy.firstName(), "Meu padrinho"));
		}
		return contacts;
	}

	/** Eventos de segunda a domingo da semana atual, da empresa toda ou de um time da pessoa. */
	private List<AgendaItem> weekAgenda(Long userId, LocalDate today) {
		LocalDate monday = Labels.weekStart(today);
		return jdbc.sql("""
				SELECT id, title, starts_at FROM events
				WHERE starts_at >= :from AND starts_at < :to
				  AND (team_id IS NULL OR team_id IN (SELECT team_id FROM team_members WHERE user_id = :user))
				ORDER BY starts_at, id
				""").param("from", monday.atStartOfDay()).param("to", monday.plusDays(7).atStartOfDay())
				.param("user", userId)
				.query((rs, n) -> new AgendaItem(rs.getLong("id"), rs.getString("title"),
						Labels.event(rs.getObject("starts_at", LocalDateTime.class))))
				.list();
	}

	/** Módulos não vistos das trilhas obrigatórias (pelo prazo) e políticas dos últimos 7 dias. No máximo 5. */
	private List<PendingAction> pendingActions(Catalog catalog, Learner learner, List<Assignment> assignments,
			LocalDate today) {
		List<PendingAction> pending = new ArrayList<>();
		for (Assignment a : assignments) { // já vêm obrigatórias primeiro, pelo prazo
			if (!a.mandatory()) {
				continue;
			}
			PathState s = progress.state(catalog, learner, a.pathId(), a);
			if (s.completed()) {
				continue;
			}
			for (Long courseId : catalog.courses(a.pathId())) {
				for (Module m : catalog.modules(courseId)) {
					if (!learner.seenModules().contains(m.id())) {
						pending.add(new PendingAction("MODULE", m.id(), courseId, m.title(), s.label()));
					}
				}
			}
		}
		jdbc.sql("""
				SELECT id, title FROM culture_items WHERE kind = 'POLICY' AND created_at >= ?
				ORDER BY created_at DESC, id DESC
				""").param(today.minusDays(NEW_POLICY_DAYS).atStartOfDay())
				.query((rs, n) -> new PendingAction("POLICY", rs.getLong("id"), null, rs.getString("title"), "Ler"))
				.list().forEach(pending::add);
		return pending.size() > MAX_PENDING ? pending.subList(0, MAX_PENDING) : pending;
	}

	/** Aniversários da semana, quem chegou há menos de 30 dias e aniversários de empresa da semana. */
	private static List<Highlight> highlights(Person self, Map<Long, Person> people, LocalDate today) {
		LocalDate monday = Labels.weekStart(today);
		LocalDate sunday = monday.plusDays(6);
		List<Person> others = people.values().stream().filter(p -> p.active() && !p.id().equals(self.id()))
				.sorted(PeopleDirectory::byName).toList();
		List<Highlight> result = new ArrayList<>();
		for (Person p : others) {
			if (p.birthDate() != null && inWeek(MonthDay.from(p.birthDate()), monday, sunday)) {
				result.add(new Highlight(p.id(), p.firstName(), "Aniversário"));
			}
		}
		for (Person p : others) {
			if (!p.admissionDate().isAfter(today) && p.admissionDate().isAfter(today.minusDays(NEW_PERSON_DAYS))) {
				result.add(new Highlight(p.id(), p.firstName(), "Chegou no time"));
			}
		}
		for (Person p : others) {
			int years = Period.between(p.admissionDate(), sunday).getYears();
			if (years >= 1 && inWeek(MonthDay.from(p.admissionDate()), monday, sunday)) {
				result.add(new Highlight(p.id(), p.firstName(), years + (years == 1 ? " ano" : " anos") + " de casa"));
			}
		}
		return result.size() > MAX_HIGHLIGHTS ? result.subList(0, MAX_HIGHLIGHTS) : result;
	}

	private static boolean inWeek(MonthDay day, LocalDate monday, LocalDate sunday) {
		for (LocalDate d = monday; !d.isAfter(sunday); d = d.plusDays(1)) {
			if (MonthDay.from(d).equals(day)) {
				return true;
			}
		}
		return false;
	}

	/** Trilhas obrigatórias atrasadas da equipe direta. Null para quem não tem equipe. */
	private List<TeamAlert> teamAlerts(Long userId, Map<Long, Person> people, Catalog catalog) {
		List<Person> reports = directory.directReports(userId, people.values());
		if (reports.isEmpty()) {
			return null;
		}
		List<Long> ids = reports.stream().map(Person::id).toList();
		Map<Long, Learner> learners = progress.learners(ids);
		List<TeamAlert> alerts = new ArrayList<>();
		for (Assignment a : progress.assignments(ids)) {
			PathState s = progress.state(catalog, learners.get(a.userId()), a.pathId(), a);
			if (s.status() == Status.OVERDUE) {
				alerts.add(new TeamAlert(a.userId(), people.get(a.userId()).name(),
						catalog.paths().get(a.pathId()).title(), s.label()));
			}
		}
		return alerts;
	}

	/** Números da empresa toda: só atribuições obrigatórias de pessoas ativas. */
	private RhSummary rhSummary(Map<Long, Person> people, Catalog catalog) {
		List<Long> active = people.values().stream().filter(Person::active).map(Person::id).toList();
		Map<Long, Learner> learners = progress.learners(active);
		int total = 0;
		int completed = 0;
		int overdue = 0;
		for (Assignment a : progress.assignments(active)) {
			if (!a.mandatory()) {
				continue;
			}
			total++;
			Status status = progress.state(catalog, learners.get(a.userId()), a.pathId(), a).status();
			if (status == Status.COMPLETED) {
				completed++;
			}
			else if (status == Status.OVERDUE) {
				overdue++;
			}
		}
		return new RhSummary(total == 0 ? 0 : Math.round(completed * 100f / total), overdue, comms.openSuggestions());
	}
}
