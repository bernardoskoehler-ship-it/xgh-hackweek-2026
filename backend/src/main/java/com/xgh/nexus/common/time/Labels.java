package com.xgh.nexus.common.time;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;

/**
 * Os campos {@code label} vêm prontos do back-end (docs/api/README.md): "Hoje", "Seg 9h", "Até 31/12",
 * "Atrasado 2 dias". O app só mostra.
 */
public final class Labels {

	private static final DateTimeFormatter DAY_MONTH = DateTimeFormatter.ofPattern("dd/MM");
	private static final String[] WEEKDAYS = { "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom" };

	private Labels() {
	}

	/** Prazo de trilha: "Concluído", "Sem prazo", "Atrasado 2 dias" ou "Até 31/12". */
	public static String due(boolean completed, boolean overdue, LocalDate dueDate, LocalDate today) {
		if (completed) {
			return "Concluído";
		}
		if (dueDate == null) {
			return "Sem prazo";
		}
		if (overdue) {
			long days = ChronoUnit.DAYS.between(dueDate, today);
			return "Atrasado " + days + (days == 1 ? " dia" : " dias");
		}
		return "Até " + dueDate.format(DAY_MONTH);
	}

	/** Data de notícia: "Hoje", "Ontem", dia da semana ("Seg") nesta semana, ou "02/12". */
	public static String day(LocalDateTime when, LocalDate today) {
		LocalDate date = when.toLocalDate();
		if (date.equals(today)) {
			return "Hoje";
		}
		if (date.equals(today.minusDays(1))) {
			return "Ontem";
		}
		if (!date.isBefore(weekStart(today)) && date.isBefore(today)) {
			return weekday(date.getDayOfWeek());
		}
		return date.format(DAY_MONTH);
	}

	/** Evento: dia da semana e hora, "Seg 9h" ou "Qua 14h30". */
	public static String event(LocalDateTime when) {
		String hour = when.getHour() + "h" + (when.getMinute() == 0 ? "" : "%02d".formatted(when.getMinute()));
		return weekday(when.getDayOfWeek()) + " " + hour;
	}

	public static String weekday(DayOfWeek day) {
		return WEEKDAYS[day.getValue() - 1];
	}

	/** Segunda-feira da semana de {@code date}. */
	public static LocalDate weekStart(LocalDate date) {
		return date.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
	}

	/** Data e hora do banco (horário de Brasília) no formato ISO com fuso: 2026-12-09T14:00:00-03:00. */
	public static OffsetDateTime offset(LocalDateTime when) {
		return when == null ? null : when.atZone(ClockConfig.ZONE).toOffsetDateTime();
	}
}
