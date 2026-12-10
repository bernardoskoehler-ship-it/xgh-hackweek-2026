package com.xgh.nexus.people;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

import com.xgh.nexus.common.dto.IdName;

/**
 * Leitura das pessoas com cargo, unidade e times, usada por vários módulos (perfil, organograma, home,
 * progresso do time). A empresa do MVP tem poucas pessoas: carregar todas de uma vez é simples e rápido.
 */
@Component
public class PeopleDirectory {

	private static final String SELECT = """
			SELECT u.id, u.name, u.email, u.role, u.active, u.manager_id, u.buddy_id, u.admission_date,
			       u.birth_date, u.education, u.show_education,
			       p.id AS position_id, p.name AS position_name, un.id AS unit_id, un.name AS unit_name
			FROM users u
			JOIN positions p ON p.id = u.position_id
			JOIN units un ON un.id = u.unit_id
			""";

	private final JdbcClient jdbc;

	public PeopleDirectory(JdbcClient jdbc) {
		this.jdbc = jdbc;
	}

	/** Uma pessoa como está no banco, sem a senha. */
	public record Person(Long id, String name, String email, Role role, boolean active, Long managerId,
			Long buddyId, LocalDate admissionDate, LocalDate birthDate, String education, boolean showEducation,
			IdName position, IdName unit, List<IdName> teams) {

		public String firstName() {
			return name.trim().split("\\s+")[0];
		}

		public String initials() {
			String[] parts = name.trim().split("\\s+");
			String last = parts.length > 1 ? parts[parts.length - 1].substring(0, 1) : "";
			return (parts[0].substring(0, 1) + last).toUpperCase();
		}

		/** Primeiro time (menor id), ou null. */
		public String mainTeam() {
			return teams.isEmpty() ? null : teams.get(0).name();
		}

		public IdName ref() {
			return new IdName(id, name);
		}
	}

	/** Todas as pessoas, ativas e inativas, por id. */
	public Map<Long, Person> all() {
		Map<Long, List<IdName>> teams = teamsByUser();
		Map<Long, Person> people = new LinkedHashMap<>();
		jdbc.sql(SELECT + " ORDER BY u.id").query((rs, n) -> {
			long id = rs.getLong("id");
			return new Person(id, rs.getString("name"), rs.getString("email"), Role.valueOf(rs.getString("role")),
					rs.getBoolean("active"), rs.getObject("manager_id", Long.class),
					rs.getObject("buddy_id", Long.class), rs.getObject("admission_date", LocalDate.class),
					rs.getObject("birth_date", LocalDate.class), rs.getString("education"),
					rs.getBoolean("show_education"),
					new IdName(rs.getLong("position_id"), rs.getString("position_name")),
					new IdName(rs.getLong("unit_id"), rs.getString("unit_name")),
					teams.getOrDefault(id, List.of()));
		}).list().forEach(p -> people.put(p.id(), p));
		return people;
	}

	public Optional<Person> find(Long id) {
		return Optional.ofNullable(all().get(id));
	}

	/** Equipe direta ativa, em ordem alfabética. */
	public List<Person> directReports(Long managerId, Collection<Person> everyone) {
		List<Person> reports = new ArrayList<>();
		for (Person p : everyone) {
			if (p.active() && managerId.equals(p.managerId())) {
				reports.add(p);
			}
		}
		reports.sort(PeopleDirectory::byName);
		return reports;
	}

	public boolean hasActiveReports(Long managerId) {
		return jdbc.sql("SELECT COUNT(*) FROM users WHERE manager_id = ? AND active")
				.param(managerId).query(Long.class).single() > 0;
	}

	public static int byName(Person a, Person b) {
		return a.name().compareToIgnoreCase(b.name());
	}

	private Map<Long, List<IdName>> teamsByUser() {
		Map<Long, List<IdName>> teams = new HashMap<>();
		jdbc.sql("""
				SELECT tm.user_id, t.id, t.name FROM team_members tm JOIN teams t ON t.id = tm.team_id
				ORDER BY t.id
				""").query(rs -> {
			teams.computeIfAbsent(rs.getLong("user_id"), k -> new ArrayList<>())
					.add(new IdName(rs.getLong("id"), rs.getString("name")));
		});
		return teams;
	}
}
