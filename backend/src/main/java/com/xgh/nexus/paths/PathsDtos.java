package com.xgh.nexus.paths;

import java.time.LocalDate;
import java.util.List;

import com.xgh.nexus.paths.ProgressService.Status;

import jakarta.validation.constraints.NotNull;

/** Corpos e respostas de docs/api/trilhas.md. Os nomes dos campos são os do contrato. */
public final class PathsDtos {

	private PathsDtos() {
	}

	// ---- Catálogo e trilha ----

	public record MyPath(Long id, String title, String description, int courseCount, boolean mandatory,
			String origin, LocalDate dueDate, Status status, int progressPercent, String label) {
	}

	public record OpenPath(Long id, String title, String description, int courseCount) {
	}

	public record PathCatalog(List<MyPath> mine, List<OpenPath> open) {
	}

	public record AssignmentState(boolean mandatory, String origin, LocalDate dueDate, Status status,
			int progressPercent, String label) {
	}

	public record PathCourse(Long id, String title, int position, int moduleCount, int completedModules,
			boolean quizPassed, Status status) {
	}

	public record PathDetail(Long id, String title, String description, boolean onboarding, boolean open,
			AssignmentState assignment, List<PathCourse> courses) {
	}

	public record Enrollment(Long pathId, String title, boolean mandatory, String origin, LocalDate dueDate,
			Status status, int progressPercent, String label) {
	}

	// ---- Curso, módulo e quiz ----

	public record ModuleItem(Long id, int position, String type, String title, String content, boolean completed) {
	}

	public record QuizSummary(int questionCount, boolean available, Integer bestScore, boolean passed) {
	}

	public record CourseDetail(Long id, String title, String description, int minScore, Status status,
			List<ModuleItem> modules, QuizSummary quiz) {
	}

	public record ModuleCompleted(Long moduleId, boolean completed, Long courseId, int completedModules,
			int moduleCount, boolean quizAvailable, Long nextModuleId) {
	}

	public record Question(Long id, String statement, List<String> options) {
	}

	public record Quiz(Long courseId, String title, int minScore, boolean available, List<Question> questions) {
	}

	public record Answer(Long questionId, Integer optionIndex) {
	}

	public record AttemptRequest(List<Answer> answers) {
	}

	public record AttemptResult(Long attemptId, int score, int minScore, boolean passed, boolean courseCompleted,
			Long pathId, Integer pathProgressPercent, Boolean pathCompleted) {
	}

	// ---- Atribuição, time e relatório ----

	public record AssignRequest(@NotNull(message = "Escolha uma trilha") Long pathId, Long userId, Long teamId,
			LocalDate dueDate) {
	}

	public record AssignResult(int assigned, int skipped) {
	}

	public record MemberPath(Long pathId, String title, boolean mandatory, LocalDate dueDate, Status status,
			int progressPercent, String label) {
	}

	public record Member(Long userId, String name, String position, List<MemberPath> paths) {
	}

	public record TeamProgress(String teamName, List<Member> members) {
	}

	public record CompletionSummary(int completionPercent, int completedCount, int inProgressCount,
			int notStartedCount, int overdueCount) {
	}

	/** Só o status, sem progresso detalhado e sem notas (RN20). */
	public record CompletionRow(Long userId, String name, String team, Long pathId, String pathTitle,
			boolean mandatory, LocalDate dueDate, Status status, String label) {
	}

	public record CompletionReport(CompletionSummary summary, List<CompletionRow> rows) {
	}
}
