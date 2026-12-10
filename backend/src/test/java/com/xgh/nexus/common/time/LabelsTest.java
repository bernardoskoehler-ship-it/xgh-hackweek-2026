package com.xgh.nexus.common.time;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;

/** Os rótulos prontos dos contratos ("Hoje", "Seg 9h", "Até 31/12", "Atrasado 2 dias"). */
class LabelsTest {

	static final LocalDate THURSDAY = LocalDate.of(2026, 12, 10);

	@Test
	void dueLabels() {
		assertThat(Labels.due(true, false, LocalDate.of(2026, 12, 1), THURSDAY)).isEqualTo("Concluído");
		assertThat(Labels.due(false, false, null, THURSDAY)).isEqualTo("Sem prazo");
		assertThat(Labels.due(false, false, LocalDate.of(2026, 12, 31), THURSDAY)).isEqualTo("Até 31/12");
		assertThat(Labels.due(false, true, LocalDate.of(2026, 12, 8), THURSDAY)).isEqualTo("Atrasado 2 dias");
		assertThat(Labels.due(false, true, LocalDate.of(2026, 12, 9), THURSDAY)).isEqualTo("Atrasado 1 dia");
	}

	@Test
	void newsDayLabels() {
		assertThat(Labels.day(LocalDateTime.of(2026, 12, 10, 8, 0), THURSDAY)).isEqualTo("Hoje");
		assertThat(Labels.day(LocalDateTime.of(2026, 12, 9, 8, 0), THURSDAY)).isEqualTo("Ontem");
		assertThat(Labels.day(LocalDateTime.of(2026, 12, 7, 8, 0), THURSDAY)).isEqualTo("Seg");
		assertThat(Labels.day(LocalDateTime.of(2026, 12, 2, 8, 0), THURSDAY)).isEqualTo("02/12");
	}

	@Test
	void eventLabels() {
		assertThat(Labels.event(LocalDateTime.of(2026, 12, 7, 9, 0))).isEqualTo("Seg 9h");
		assertThat(Labels.event(LocalDateTime.of(2026, 12, 9, 14, 30))).isEqualTo("Qua 14h30");
	}
}
