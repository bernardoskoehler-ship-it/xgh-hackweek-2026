package com.xgh.nexus.paths;

import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;

import com.xgh.nexus.common.time.Labels;

/**
 * Status e progresso das trilhas, calculados a cada leitura e nunca gravados (docs/api/trilhas.md):
 * <ul>
 * <li>{@code COMPLETED}: todos os cursos da trilha concluídos (RN33: módulos vistos e quiz aprovado);</li>
 * <li>{@code OVERDUE}: obrigatória, prazo antes de hoje e não concluída (RN37);</li>
 * <li>{@code IN_PROGRESS}: pelo menos um módulo visto;</li>
 * <li>{@code NOT_STARTED}: nada feito.</li>
 * </ul>
 * Progresso = itens feitos ÷ total de itens, contando cada módulo e cada quiz como um item.
 */
@Service
public class ProgressService {

	public enum Status {
		NOT_STARTED, IN_PROGRESS, COMPLETED, OVERDUE
	}

	public record PathInfo(Long id, String title, String description, boolean open, boolean onboarding) {
	}

	public record CourseInfo(Long id, String title, String description, int minScore, int questionCount) {
	}

	public record Module(Long id, Long courseId, int position, String type, String title, String content) {
	}

	/** Trilhas, cursos e módulos do catálogo (são poucos: carregados inteiros). */
	public record Catalog(Map<Long, PathInfo> paths, Map<Long, List<Long>> coursesByPath,
			Map<Long, CourseInfo> courses, Map<Long, List<Module>> modulesByCourse) {

		public List<Long> courses(Long pathId) {
			return coursesByPath.getOrDefault(pathId, List.of());
		}

		public List<Module> modules(Long courseId) {
			return modulesByCourse.getOrDefault(courseId, List.of());
		}

		/** Trilhas que contêm o curso. */
		public Set<Long> pathsWith(Long courseId) {
			Set<Long> ids = new HashSet<>();
			coursesByPath.forEach((path, courses) -> {
				if (courses.contains(courseId)) {
					ids.add(path);
				}
			});
			return ids;
		}
	}

	/** O que uma pessoa já fez. */
	public record Learner(Long userId, Set<Long> seenModules, Map<Long, LocalDateTime> completedCourses,
			Set<Long> passedQuizzes) {

		public boolean completed(Long courseId) {
			return completedCourses.containsKey(courseId);
		}
	}

	public record Assignment(Long userId, Long pathId, boolean mandatory, LocalDate dueDate, String origin,
			LocalDateTime assignedAt) {
	}

	/**
	 * Situação de uma trilha para uma pessoa. {@code nextModule} é o primeiro módulo não visto, na ordem dos
	 * cursos e dos módulos; {@code nextCourseId} é o curso dele ou, se só falta quiz, o curso do quiz.
	 */
	public record PathState(Status status, int progressPercent, String label, Module nextModule, Long nextCourseId) {

		public boolean completed() {
			return status == Status.COMPLETED;
		}
	}

	public record CompletedPathInfo(Long pathId, String title, LocalDate completedAt) {
	}

	private final JdbcClient jdbc;
	private final Clock clock;

	public ProgressService(JdbcClient jdbc, Clock clock) {
		this.jdbc = jdbc;
		this.clock = clock;
	}

	public LocalDate today() {
		return LocalDate.now(clock);
	}

	public LocalDateTime now() {
		return LocalDateTime.now(clock).withNano(0);
	}

	// ---------------------------------------------------------------- leitura

	public Catalog catalog() {
		Map<Long, PathInfo> paths = new LinkedHashMap<>();
		jdbc.sql("SELECT id, title, description, open, onboarding FROM paths ORDER BY id")
				.query(PathInfo.class).list().forEach(p -> paths.put(p.id(), p));

		Map<Long, List<Long>> coursesByPath = new HashMap<>();
		jdbc.sql("SELECT path_id, course_id FROM path_courses ORDER BY path_id, position").query(rs -> {
			coursesByPath.computeIfAbsent(rs.getLong("path_id"), k -> new ArrayList<>()).add(rs.getLong("course_id"));
		});

		Map<Long, CourseInfo> courses = new LinkedHashMap<>();
		jdbc.sql("""
				SELECT c.id, c.title, c.description, c.min_score,
				       (SELECT COUNT(*) FROM quiz_questions q WHERE q.course_id = c.id) AS question_count
				FROM courses c ORDER BY c.id
				""").query(CourseInfo.class).list().forEach(c -> courses.put(c.id(), c));

		Map<Long, List<Module>> modules = new HashMap<>();
		jdbc.sql("SELECT id, course_id, position, type, title, content FROM course_modules ORDER BY course_id, position")
				.query(Module.class).list()
				.forEach(m -> modules.computeIfAbsent(m.courseId(), k -> new ArrayList<>()).add(m));
		return new Catalog(paths, coursesByPath, courses, modules);
	}

	public Learner learner(Long userId) {
		return learners(List.of(userId)).get(userId);
	}

	public Map<Long, Learner> learners(Collection<Long> userIds) {
		Map<Long, Learner> learners = new HashMap<>();
		for (Long id : userIds) {
			learners.put(id, new Learner(id, new HashSet<>(), new HashMap<>(), new HashSet<>()));
		}
		if (userIds.isEmpty()) {
			return learners;
		}
		jdbc.sql("SELECT user_id, module_id FROM module_progress WHERE user_id IN (:ids)").param("ids", userIds)
				.query(rs -> {
					learners.get(rs.getLong("user_id")).seenModules().add(rs.getLong("module_id"));
				});
		jdbc.sql("SELECT user_id, course_id, completed_at FROM course_completions WHERE user_id IN (:ids)")
				.param("ids", userIds).query(rs -> {
					learners.get(rs.getLong("user_id")).completedCourses()
							.put(rs.getLong("course_id"), rs.getObject("completed_at", LocalDateTime.class));
				});
		jdbc.sql("SELECT DISTINCT user_id, course_id FROM quiz_attempts WHERE passed AND user_id IN (:ids)")
				.param("ids", userIds).query(rs -> {
					learners.get(rs.getLong("user_id")).passedQuizzes().add(rs.getLong("course_id"));
				});
		return learners;
	}

	/** Atribuições das pessoas: obrigatórias primeiro (pelo prazo), depois as livres (pela data). */
	public List<Assignment> assignments(Collection<Long> userIds) {
		if (userIds.isEmpty()) {
			return List.of();
		}
		return jdbc.sql("""
				SELECT user_id, path_id, mandatory, due_date, origin, assigned_at
				FROM assignments WHERE user_id IN (:ids)
				""").param("ids", userIds).query(Assignment.class).list().stream()
				.sorted(MANDATORY_FIRST).toList();
	}

	public static final Comparator<Assignment> MANDATORY_FIRST = Comparator
			.comparing((Assignment a) -> !a.mandatory())
			.thenComparing(Assignment::dueDate, Comparator.nullsLast(Comparator.naturalOrder()))
			.thenComparing(Assignment::assignedAt, Comparator.nullsLast(Comparator.naturalOrder()))
			.thenComparing(Assignment::pathId);

	// ---------------------------------------------------------------- cálculo

	public PathState state(Catalog catalog, Learner learner, Long pathId, Assignment assignment) {
		List<Long> courses = catalog.courses(pathId);
		int total = 0;
		int done = 0;
		boolean anySeen = false;
		Module next = null;
		Long nextCourse = null;
		for (Long courseId : courses) {
			boolean courseDone = learner.completed(courseId);
			for (Module m : catalog.modules(courseId)) {
				total++;
				if (learner.seenModules().contains(m.id())) {
					done++;
					anySeen = true;
				}
				else if (next == null && !courseDone) {
					next = m;
					nextCourse = courseId;
				}
			}
			total++; // o quiz do curso
			if (courseDone || learner.passedQuizzes().contains(courseId)) {
				done++;
			}
			else if (nextCourse == null) {
				nextCourse = courseId;
			}
		}
		boolean completed = !courses.isEmpty() && courses.stream().allMatch(learner::completed);
		LocalDate today = today();
		LocalDate due = assignment == null ? null : assignment.dueDate();
		boolean mandatory = assignment != null && assignment.mandatory();
		boolean overdue = !completed && mandatory && due != null && due.isBefore(today);

		Status status = completed ? Status.COMPLETED
				: overdue ? Status.OVERDUE
				: anySeen ? Status.IN_PROGRESS
				: Status.NOT_STARTED;
		int percent = completed ? 100 : total == 0 ? 0 : Math.round(done * 100f / total);
		String label = Labels.due(completed, overdue, mandatory ? due : null, today);
		return new PathState(status, percent, label, completed ? null : next, completed ? null : nextCourse);
	}

	/** Status de um curso: igual ao da trilha, sem atraso. */
	public Status courseStatus(Catalog catalog, Learner learner, Long courseId) {
		if (learner.completed(courseId)) {
			return Status.COMPLETED;
		}
		boolean anySeen = catalog.modules(courseId).stream().anyMatch(m -> learner.seenModules().contains(m.id()));
		return anySeen ? Status.IN_PROGRESS : Status.NOT_STARTED;
	}

	/** Selos do perfil (RN17 a RN20): só as trilhas concluídas, com a data do último curso concluído. */
	public List<CompletedPathInfo> completedPaths(Long userId) {
		Catalog catalog = catalog();
		Learner learner = learner(userId);
		List<CompletedPathInfo> result = new ArrayList<>();
		for (Assignment a : assignments(List.of(userId))) {
			List<Long> courses = catalog.courses(a.pathId());
			if (!courses.isEmpty() && courses.stream().allMatch(learner::completed)) {
				LocalDate at = courses.stream().map(c -> learner.completedCourses().get(c).toLocalDate())
						.max(Comparator.naturalOrder()).orElseThrow();
				result.add(new CompletedPathInfo(a.pathId(), catalog.paths().get(a.pathId()).title(), at));
			}
		}
		result.sort(Comparator.comparing(CompletedPathInfo::completedAt));
		return result;
	}

	/** RN33: grava a conclusão do curso quando todos os módulos foram vistos e há tentativa aprovada. */
	public boolean completeCourseIfDone(Long userId, Long courseId) {
		boolean allSeen = jdbc.sql("""
				SELECT COUNT(*) FROM course_modules m
				WHERE m.course_id = :course
				  AND NOT EXISTS (SELECT 1 FROM module_progress p WHERE p.module_id = m.id AND p.user_id = :user)
				""").param("course", courseId).param("user", userId).query(Long.class).single() == 0;
		boolean passed = jdbc.sql("SELECT COUNT(*) FROM quiz_attempts WHERE user_id = ? AND course_id = ? AND passed")
				.params(userId, courseId).query(Long.class).single() > 0;
		if (allSeen && passed) {
			jdbc.sql("INSERT IGNORE INTO course_completions (user_id, course_id, completed_at) VALUES (?, ?, ?)")
					.params(userId, courseId, now()).update();
			return true;
		}
		return false;
	}
}
