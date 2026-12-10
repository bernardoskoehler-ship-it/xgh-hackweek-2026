package com.xgh.nexus.paths;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.xgh.nexus.common.error.ApiException;
import com.xgh.nexus.common.error.ErrorCode;
import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.paths.PathsDtos.Answer;
import com.xgh.nexus.paths.PathsDtos.AssignRequest;
import com.xgh.nexus.paths.PathsDtos.AssignResult;
import com.xgh.nexus.paths.PathsDtos.AssignmentState;
import com.xgh.nexus.paths.PathsDtos.AttemptResult;
import com.xgh.nexus.paths.PathsDtos.CompletionReport;
import com.xgh.nexus.paths.PathsDtos.CompletionRow;
import com.xgh.nexus.paths.PathsDtos.CompletionSummary;
import com.xgh.nexus.paths.PathsDtos.CourseDetail;
import com.xgh.nexus.paths.PathsDtos.Enrollment;
import com.xgh.nexus.paths.PathsDtos.Member;
import com.xgh.nexus.paths.PathsDtos.MemberPath;
import com.xgh.nexus.paths.PathsDtos.ModuleCompleted;
import com.xgh.nexus.paths.PathsDtos.ModuleItem;
import com.xgh.nexus.paths.PathsDtos.MyPath;
import com.xgh.nexus.paths.PathsDtos.OpenPath;
import com.xgh.nexus.paths.PathsDtos.PathCatalog;
import com.xgh.nexus.paths.PathsDtos.PathCourse;
import com.xgh.nexus.paths.PathsDtos.PathDetail;
import com.xgh.nexus.paths.PathsDtos.Question;
import com.xgh.nexus.paths.PathsDtos.Quiz;
import com.xgh.nexus.paths.PathsDtos.QuizSummary;
import com.xgh.nexus.paths.PathsDtos.TeamProgress;
import com.xgh.nexus.paths.ProgressService.Assignment;
import com.xgh.nexus.paths.ProgressService.Catalog;
import com.xgh.nexus.paths.ProgressService.CourseInfo;
import com.xgh.nexus.paths.ProgressService.Learner;
import com.xgh.nexus.paths.ProgressService.Module;
import com.xgh.nexus.paths.ProgressService.PathInfo;
import com.xgh.nexus.paths.ProgressService.PathState;
import com.xgh.nexus.paths.ProgressService.Status;
import com.xgh.nexus.people.PeopleDirectory;
import com.xgh.nexus.people.PeopleDirectory.Person;
import com.xgh.nexus.people.Role;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/** docs/api/trilhas.md: catálogo, trilha, curso, módulos, quiz, atribuição, "Meu time" e relatório. */
@Service
@Transactional(readOnly = true)
public class PathsService {

	static final String NO_TEAM = "Você não tem uma equipe para acompanhar.";
	private static final String PATH_NOT_FOUND = "Trilha não encontrada.";
	private static final String COURSE_NOT_FOUND = "Curso não encontrado.";
	private static final String COURSE_FORBIDDEN = "Este curso não está disponível para você.";
	private static final TypeReference<List<String>> STRING_LIST = new TypeReference<>() {
	};

	private final JdbcClient jdbc;
	private final ProgressService progress;
	private final PeopleDirectory directory;
	private final JsonMapper json;

	public PathsService(JdbcClient jdbc, ProgressService progress, PeopleDirectory directory, JsonMapper json) {
		this.jdbc = jdbc;
		this.progress = progress;
		this.directory = directory;
		this.json = json;
	}

	// ---------------------------------------------------------------- catálogo e trilha

	public PathCatalog catalog(CurrentUser me) {
		Catalog catalog = progress.catalog();
		Learner learner = progress.learner(me.id());
		List<MyPath> mine = new ArrayList<>();
		Set<Long> mineIds = new HashSet<>();
		for (Assignment a : progress.assignments(List.of(me.id()))) {
			PathInfo path = catalog.paths().get(a.pathId());
			PathState s = progress.state(catalog, learner, a.pathId(), a);
			mine.add(new MyPath(path.id(), path.title(), path.description(), catalog.courses(path.id()).size(),
					a.mandatory(), a.origin(), a.dueDate(), s.status(), s.progressPercent(), s.label()));
			mineIds.add(a.pathId());
		}
		List<OpenPath> open = catalog.paths().values().stream()
				.filter(p -> p.open() && !mineIds.contains(p.id()))
				.map(p -> new OpenPath(p.id(), p.title(), p.description(), catalog.courses(p.id()).size()))
				.toList();
		return new PathCatalog(mine, open);
	}

	public PathDetail path(Long pathId, CurrentUser me) {
		Catalog catalog = progress.catalog();
		PathInfo path = catalog.paths().get(pathId);
		if (path == null) {
			throw new ApiException(ErrorCode.NOT_FOUND, PATH_NOT_FOUND);
		}
		Assignment assignment = assignmentOf(me.id(), pathId);
		if (assignment == null && !path.open() && !me.is(Role.RH)) {
			throw new ApiException(ErrorCode.FORBIDDEN, "Esta trilha não está disponível para você.");
		}
		Learner learner = progress.learner(me.id());
		AssignmentState state = null;
		if (assignment != null) {
			PathState s = progress.state(catalog, learner, pathId, assignment);
			state = new AssignmentState(assignment.mandatory(), assignment.origin(), assignment.dueDate(), s.status(),
					s.progressPercent(), s.label());
		}
		List<PathCourse> courses = new ArrayList<>();
		List<Long> courseIds = catalog.courses(pathId);
		for (int i = 0; i < courseIds.size(); i++) {
			Long courseId = courseIds.get(i);
			List<Module> modules = catalog.modules(courseId);
			int seen = (int) modules.stream().filter(m -> learner.seenModules().contains(m.id())).count();
			courses.add(new PathCourse(courseId, catalog.courses().get(courseId).title(), i + 1, modules.size(), seen,
					learner.passedQuizzes().contains(courseId), progress.courseStatus(catalog, learner, courseId)));
		}
		return new PathDetail(path.id(), path.title(), path.description(), path.onboarding(), path.open(), state,
				courses);
	}

	/** RF34, RN42: inscrição livre, sem prazo e sem cobrança. */
	@Transactional
	public Enrollment enroll(Long pathId, CurrentUser me) {
		Catalog catalog = progress.catalog();
		PathInfo path = catalog.paths().get(pathId);
		if (path == null) {
			throw new ApiException(ErrorCode.NOT_FOUND, PATH_NOT_FOUND);
		}
		if (assignmentOf(me.id(), pathId) != null) {
			throw new ApiException(ErrorCode.ALREADY_ENROLLED);
		}
		if (!path.open()) {
			throw new ApiException(ErrorCode.FORBIDDEN, "Esta trilha não está aberta para inscrição.");
		}
		jdbc.sql("INSERT INTO assignments (user_id, path_id, mandatory, due_date, origin, assigned_at) "
				+ "VALUES (?, ?, FALSE, NULL, 'SELF', ?)").params(me.id(), pathId, progress.now()).update();
		Assignment a = assignmentOf(me.id(), pathId);
		PathState s = progress.state(catalog, progress.learner(me.id()), pathId, a);
		return new Enrollment(pathId, path.title(), false, "SELF", null, s.status(), s.progressPercent(), s.label());
	}

	// ---------------------------------------------------------------- curso, módulo e quiz

	public CourseDetail course(Long courseId, CurrentUser me) {
		Catalog catalog = progress.catalog();
		CourseInfo course = requireCourse(catalog, courseId, me);
		Learner learner = progress.learner(me.id());
		List<ModuleItem> modules = catalog.modules(courseId).stream()
				.map(m -> new ModuleItem(m.id(), m.position(), m.type(), m.title(), m.content(),
						learner.seenModules().contains(m.id())))
				.toList();
		Integer best = jdbc.sql("SELECT MAX(score) FROM quiz_attempts WHERE user_id = ? AND course_id = ?")
				.params(me.id(), courseId).query(Integer.class).optional().orElse(null);
		QuizSummary quiz = new QuizSummary(course.questionCount(), allSeen(catalog, learner, courseId), best,
				learner.passedQuizzes().contains(courseId));
		return new CourseDetail(course.id(), course.title(), course.description(), course.minScore(),
				progress.courseStatus(catalog, learner, courseId), modules, quiz);
	}

	/** Pode ser chamada de novo sem erro. Nunca conclui o curso sozinha: falta o quiz. */
	@Transactional
	public ModuleCompleted completeModule(Long moduleId, CurrentUser me) {
		Catalog catalog = progress.catalog();
		Module module = catalog.modulesByCourse().values().stream().flatMap(List::stream)
				.filter(m -> m.id().equals(moduleId)).findFirst()
				.orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND, "Módulo não encontrado."));
		requireCourse(catalog, module.courseId(), me);
		jdbc.sql("INSERT IGNORE INTO module_progress (user_id, module_id, completed_at) VALUES (?, ?, ?)")
				.params(me.id(), moduleId, progress.now()).update();
		progress.completeCourseIfDone(me.id(), module.courseId());

		Learner learner = progress.learner(me.id());
		List<Module> modules = catalog.modules(module.courseId());
		int seen = (int) modules.stream().filter(m -> learner.seenModules().contains(m.id())).count();
		Long next = modules.stream().filter(m -> !learner.seenModules().contains(m.id())).map(Module::id)
				.findFirst().orElse(null);
		return new ModuleCompleted(moduleId, true, module.courseId(), seen, modules.size(), seen == modules.size(),
				next);
	}

	/** A resposta certa nunca sai daqui. */
	public Quiz quiz(Long courseId, CurrentUser me) {
		Catalog catalog = progress.catalog();
		CourseInfo course = requireCourse(catalog, courseId, me);
		List<Question> questions = jdbc.sql(
				"SELECT id, statement, options FROM quiz_questions WHERE course_id = ? ORDER BY position, id")
				.param(courseId)
				.query((rs, n) -> new Question(rs.getLong("id"), rs.getString("statement"),
						json.readValue(rs.getString("options"), STRING_LIST)))
				.list();
		return new Quiz(course.id(), course.title(), course.minScore(),
				allSeen(catalog, progress.learner(me.id()), courseId), questions);
	}

	/** Tentativas ilimitadas; vale a melhor nota. Aprovou com tudo visto: curso concluído (RN33). */
	@Transactional
	public AttemptResult attempt(Long courseId, List<Answer> answers, CurrentUser me) {
		Catalog catalog = progress.catalog();
		CourseInfo course = requireCourse(catalog, courseId, me);
		if (!allSeen(catalog, progress.learner(me.id()), courseId)) {
			throw new ApiException(ErrorCode.MODULES_PENDING);
		}

		record Key(int correct, int optionCount) {
		}
		Map<Long, Key> keys = new HashMap<>();
		jdbc.sql("SELECT id, options, correct_option FROM quiz_questions WHERE course_id = ?").param(courseId)
				.query(rs -> {
					keys.put(rs.getLong("id"), new Key(rs.getInt("correct_option"),
							json.readValue(rs.getString("options"), STRING_LIST).size()));
				});

		Set<Long> answered = new HashSet<>();
		int correct = 0;
		for (Answer a : answers == null ? List.<Answer>of() : answers) {
			Key key = a == null ? null : keys.get(a.questionId());
			if (key == null || !answered.add(a.questionId())) {
				throw ApiException.validation("answers", "Responda todas as perguntas");
			}
			if (a.optionIndex() == null || a.optionIndex() < 0 || a.optionIndex() >= key.optionCount()) {
				throw ApiException.validation("answers", "Escolha uma das opções de cada pergunta");
			}
			if (a.optionIndex() == key.correct()) {
				correct++;
			}
		}
		if (keys.isEmpty() || answered.size() != keys.size()) {
			throw ApiException.validation("answers", "Responda todas as perguntas");
		}

		int score = Math.round(correct * 100f / keys.size());
		boolean passed = score >= course.minScore();
		var key = new GeneratedKeyHolder();
		jdbc.sql("INSERT INTO quiz_attempts (user_id, course_id, score, passed, created_at) VALUES (?, ?, ?, ?, ?)")
				.params(me.id(), courseId, score, passed, progress.now()).update(key, "id");
		boolean courseCompleted = passed && progress.completeCourseIfDone(me.id(), courseId);

		// A trilha da pessoa que contém o curso (a obrigatória primeiro).
		Set<Long> pathsWithCourse = catalog.pathsWith(courseId);
		Assignment assignment = progress.assignments(List.of(me.id())).stream()
				.filter(a -> pathsWithCourse.contains(a.pathId())).findFirst().orElse(null);
		if (assignment == null) {
			return new AttemptResult(key.getKey().longValue(), score, course.minScore(), passed, courseCompleted,
					null, null, null);
		}
		PathState s = progress.state(catalog, progress.learner(me.id()), assignment.pathId(), assignment);
		return new AttemptResult(key.getKey().longValue(), score, course.minScore(), passed, courseCompleted,
				assignment.pathId(), s.progressPercent(), s.completed());
	}

	// ---------------------------------------------------------------- atribuição (RH)

	/** RF32: sempre obrigatória, com prazo, para uma pessoa ou um time. Quem já tem a trilha é ignorado. */
	@Transactional
	public AssignResult assign(AssignRequest req) {
		Map<String, String> fields = new LinkedHashMap<>();
		if ((req.userId() == null) == (req.teamId() == null)) {
			fields.put("userId", "Escolha uma pessoa ou um time");
		}
		if (req.dueDate() == null) {
			fields.put("dueDate", "Informe o prazo");
		}
		else if (req.dueDate().isBefore(progress.today())) {
			fields.put("dueDate", "O prazo não pode estar no passado");
		}
		if (!fields.isEmpty()) {
			throw new ApiException(ErrorCode.VALIDATION_ERROR, ErrorCode.VALIDATION_ERROR.defaultMessage(), fields);
		}
		if (!progress.catalog().paths().containsKey(req.pathId())) {
			throw new ApiException(ErrorCode.NOT_FOUND, PATH_NOT_FOUND);
		}

		List<Long> targets;
		if (req.userId() != null) {
			Person person = directory.find(req.userId()).filter(Person::active)
					.orElseThrow(() -> new ApiException(ErrorCode.NOT_FOUND, "Pessoa não encontrada."));
			targets = List.of(person.id());
		}
		else {
			if (jdbc.sql("SELECT COUNT(*) FROM teams WHERE id = ?").param(req.teamId()).query(Long.class).single() == 0) {
				throw new ApiException(ErrorCode.NOT_FOUND, "Time não encontrado.");
			}
			targets = jdbc.sql("""
					SELECT u.id FROM users u JOIN team_members tm ON tm.user_id = u.id
					WHERE tm.team_id = ? AND u.active ORDER BY u.id
					""").param(req.teamId()).query(Long.class).list();
		}

		int assigned = 0;
		int skipped = 0;
		for (Long userId : targets) {
			if (assignmentOf(userId, req.pathId()) != null) {
				skipped++;
				continue;
			}
			jdbc.sql("INSERT INTO assignments (user_id, path_id, mandatory, due_date, origin, assigned_at) "
					+ "VALUES (?, ?, TRUE, ?, 'RH', ?)").params(userId, req.pathId(), req.dueDate(), progress.now())
					.update();
			assigned++;
		}
		return new AssignResult(assigned, skipped);
	}

	// ---------------------------------------------------------------- "Meu time" e relatório

	/** RF39, RN18: só a equipe direta, só trilhas e progresso, nunca as notas. */
	public TeamProgress teamProgress(CurrentUser me) {
		Map<Long, Person> people = directory.all();
		List<Person> reports = directory.directReports(me.id(), people.values());
		if (reports.isEmpty()) {
			throw new ApiException(ErrorCode.FORBIDDEN, NO_TEAM);
		}
		Catalog catalog = progress.catalog();
		List<Long> ids = reports.stream().map(Person::id).toList();
		Map<Long, Learner> learners = progress.learners(ids);
		List<Assignment> assignments = progress.assignments(ids);

		List<Member> members = new ArrayList<>();
		for (Person p : reports) {
			List<MemberPath> paths = new ArrayList<>();
			for (Assignment a : assignments) {
				if (a.userId().equals(p.id())) {
					PathState s = progress.state(catalog, learners.get(p.id()), a.pathId(), a);
					paths.add(new MemberPath(a.pathId(), catalog.paths().get(a.pathId()).title(), a.mandatory(),
							a.dueDate(), s.status(), s.progressPercent(), s.label()));
				}
			}
			// Atrasadas primeiro; a ordem estável mantém obrigatórias por prazo e depois as livres.
			paths.sort(Comparator.comparing((MemberPath mp) -> mp.status() != Status.OVERDUE));
			members.add(new Member(p.id(), p.name(), p.position().name(), paths));
		}
		return new TeamProgress(people.get(me.id()).mainTeam(), members);
	}

	/** RF40, RN20: só o status de cada atribuição de pessoas ativas. */
	public CompletionReport completion(Long teamId) {
		if (teamId != null
				&& jdbc.sql("SELECT COUNT(*) FROM teams WHERE id = ?").param(teamId).query(Long.class).single() == 0) {
			throw new ApiException(ErrorCode.NOT_FOUND, "Time não encontrado.");
		}
		Map<Long, Person> people = directory.all();
		List<Long> ids = people.values().stream().filter(Person::active)
				.filter(p -> teamId == null || p.teams().stream().anyMatch(t -> t.id().equals(teamId)))
				.map(Person::id).toList();
		Catalog catalog = progress.catalog();
		Map<Long, Learner> learners = progress.learners(ids);

		List<CompletionRow> rows = new ArrayList<>();
		for (Assignment a : progress.assignments(ids)) {
			Person p = people.get(a.userId());
			PathState s = progress.state(catalog, learners.get(p.id()), a.pathId(), a);
			rows.add(new CompletionRow(p.id(), p.name(), p.mainTeam(), a.pathId(),
					catalog.paths().get(a.pathId()).title(), a.mandatory(), a.dueDate(), s.status(), s.label()));
		}
		rows.sort(Comparator.comparing((CompletionRow r) -> r.status() != Status.OVERDUE)
				.thenComparing(CompletionRow::name, String.CASE_INSENSITIVE_ORDER)
				.thenComparing(CompletionRow::pathId));

		int completed = count(rows, Status.COMPLETED);
		CompletionSummary summary = new CompletionSummary(
				rows.isEmpty() ? 0 : Math.round(completed * 100f / rows.size()), completed,
				count(rows, Status.IN_PROGRESS), count(rows, Status.NOT_STARTED), count(rows, Status.OVERDUE));
		return new CompletionReport(summary, rows);
	}

	private static int count(List<CompletionRow> rows, Status status) {
		return (int) rows.stream().filter(r -> r.status() == status).count();
	}

	// ---------------------------------------------------------------- apoio

	private Assignment assignmentOf(Long userId, Long pathId) {
		return progress.assignments(List.of(userId)).stream().filter(a -> a.pathId().equals(pathId)).findFirst()
				.orElse(null);
	}

	/** O curso existe e a pessoa tem alguma trilha com ele (ou é RH). */
	private CourseInfo requireCourse(Catalog catalog, Long courseId, CurrentUser me) {
		CourseInfo course = catalog.courses().get(courseId);
		if (course == null) {
			throw new ApiException(ErrorCode.NOT_FOUND, COURSE_NOT_FOUND);
		}
		if (!me.is(Role.RH)) {
			Set<Long> paths = catalog.pathsWith(courseId);
			boolean hasPath = progress.assignments(List.of(me.id())).stream()
					.anyMatch(a -> paths.contains(a.pathId()));
			if (!hasPath) {
				throw new ApiException(ErrorCode.FORBIDDEN, COURSE_FORBIDDEN);
			}
		}
		return course;
	}

	private static boolean allSeen(Catalog catalog, Learner learner, Long courseId) {
		return catalog.modules(courseId).stream().allMatch(m -> learner.seenModules().contains(m.id()));
	}
}
