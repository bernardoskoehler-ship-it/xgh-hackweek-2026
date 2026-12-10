package com.xgh.nexus.home;

import java.time.LocalDate;
import java.util.List;

/** Resposta de docs/api/home.md. Blocos de lista vazios voltam como [], blocos de objeto como null. */
public final class HomeDtos {

	private HomeDtos() {
	}

	public record Greeting(String name, String position, String team) {
	}

	public record Onboarding(Long pathId, String title, int progressPercent, String next, Long nextCourseId,
			Long nextModuleId, LocalDate dueDate, String label) {
	}

	public record CurrentPath(Long id, String title, int progressPercent, String nextLesson, Long nextCourseId,
			Long nextModuleId) {
	}

	public record NewsLink(Long id, String title, String label) {
	}

	public record Contact(Long id, String name, String relation) {
	}

	public record AgendaItem(Long id, String title, String label) {
	}

	public record PendingAction(String type, Long targetId, Long courseId, String title, String label) {
	}

	public record Highlight(Long id, String name, String label) {
	}

	public record TeamAlert(Long userId, String name, String pathTitle, String label) {
	}

	public record RhSummary(int completionPercent, int overdueCount, long openSuggestions) {
	}

	public record Home(Greeting greeting, Integer moodToday, Onboarding onboarding, CurrentPath currentPath,
			List<NewsLink> latestNews, List<Contact> contacts, List<AgendaItem> weekAgenda,
			List<PendingAction> pendingActions, List<Highlight> highlights, List<TeamAlert> teamAlerts,
			RhSummary rhSummary) {
	}
}
