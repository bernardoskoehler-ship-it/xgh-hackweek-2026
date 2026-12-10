package com.xgh.nexus.comms;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.List;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Corpos e respostas de docs/api/comunicacao.md. Os nomes dos campos são os do contrato. */
public final class CommsDtos {

	private CommsDtos() {
	}

	// ---- Humor ----

	public record MoodRequest(
			@NotNull(message = "Escolha um valor de 1 a 5")
			@Min(value = 1, message = "Escolha um valor de 1 a 5")
			@Max(value = 5, message = "Escolha um valor de 1 a 5")
			Integer value) {
	}

	public record MoodResponse(Long id, LocalDate day, int value) {
	}

	/** RN28: com menos de 3 respostas no período, a média não aparece. */
	public record TeamMood(int periodDays, LocalDate from, LocalDate to, int answers, boolean enoughAnswers,
			Double average) {
	}

	// ---- Cultura ----

	public record CultureValue(Long id, String title, String body) {
	}

	public record Policy(Long id, String title, String body, String fileUrl, OffsetDateTime createdAt) {
	}

	public record Culture(List<CultureValue> values, List<Policy> policies) {
	}

	// ---- Notícias ----

	public record NewsItem(Long id, String title, String body, Long teamId, String teamName, String authorName,
			OffsetDateTime publishedAt, String label) {
	}

	public record NewsRequest(
			@NotBlank(message = "Digite o título")
			@Size(min = 2, max = 150, message = "Digite entre 2 e 150 caracteres")
			String title,

			@NotBlank(message = "Escreva o texto da notícia")
			@Size(max = 5000, message = "Use no máximo 5000 caracteres")
			String body,

			Long teamId) {

		public NewsRequest {
			title = title == null ? null : title.trim();
		}
	}

	// ---- Sugestões ----

	public record SuggestionRequest(
			@NotNull(message = "Escreva pelo menos 10 caracteres")
			@Size(min = 10, message = "Escreva pelo menos 10 caracteres")
			@Size(max = 2000, message = "Use no máximo 2000 caracteres")
			String text,

			@NotNull(message = "Informe se a sugestão é anônima")
			Boolean anonymous) {

		public SuggestionRequest {
			text = text == null ? null : text.trim();
		}
	}

	public record SuggestionCreated(Long id, String protocol, boolean anonymous, String status,
			OffsetDateTime createdAt) {
	}

	/** Consulta pelo protocolo: nunca traz o autor. */
	public record SuggestionTracking(String protocol, String text, OffsetDateTime createdAt, String status,
			String reply, OffsetDateTime repliedAt) {
	}

	/** Visão do RH. {@code authorName} é sempre null quando a sugestão é anônima (RN31). */
	public record SuggestionItem(Long id, String protocol, String text, boolean anonymous, String authorName,
			OffsetDateTime createdAt, String status, String reply, OffsetDateTime repliedAt) {
	}

	public record ReplyRequest(
			@NotBlank(message = "Escreva a resposta")
			@Size(min = 2, max = 2000, message = "Escreva entre 2 e 2000 caracteres")
			String reply) {
	}
}
