package com.xgh.nexus.home;

import static org.hamcrest.Matchers.contains;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;

import com.xgh.nexus.ApiTest;

/** docs/api/home.md com os dados de exemplo da V2 e hoje = 10/12/2026 (semana de 07 a 13/12). */
class HomeApiTest extends ApiTest {

	@Test
	void collaboratorHome() throws Exception {
		get_(ANA, "/home")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.greeting.name").value("Ana"))
				.andExpect(jsonPath("$.greeting.position").value("Dev Júnior"))
				.andExpect(jsonPath("$.greeting.team").value("Produto"))
				.andExpect(jsonPath("$.moodToday").value(4))
				.andExpect(jsonPath("$.onboarding.pathId").value(1))
				.andExpect(jsonPath("$.onboarding.next").value("Ler o código de conduta"))
				.andExpect(jsonPath("$.onboarding.nextCourseId").value(2))
				.andExpect(jsonPath("$.onboarding.nextModuleId").value(4))
				.andExpect(jsonPath("$.onboarding.label").value("Até 31/12"))
				.andExpect(jsonPath("$.currentPath.id").value(3))
				.andExpect(jsonPath("$.currentPath.nextLesson").value("Escuta ativa"))
				.andExpect(jsonPath("$.currentPath.nextModuleId").value(13))
				.andExpect(jsonPath("$.latestNews[*].id").value(contains(3, 2, 4)))
				.andExpect(jsonPath("$.contacts[*].relation").value(contains("RH", "Meu gestor", "Meu padrinho")))
				.andExpect(jsonPath("$.contacts[*].name").value(contains("Carla", "Bruno", "Diego")))
				.andExpect(jsonPath("$.weekAgenda[*].label").value(contains("Seg 9h", "Qua 14h", "Sex 10h")))
				.andExpect(jsonPath("$.pendingActions[*].type").value(contains("MODULE", "MODULE", "POLICY")))
				.andExpect(jsonPath("$.pendingActions[0].targetId").value(4))
				.andExpect(jsonPath("$.pendingActions[0].courseId").value(2))
				.andExpect(jsonPath("$.pendingActions[2].label").value("Ler"))
				.andExpect(jsonPath("$.highlights[*].label").value(contains("Aniversário", "1 ano de casa")))
				.andExpect(jsonPath("$.highlights[*].name").value(contains("Diego", "Rafael")))
				.andExpect(jsonPath("$.teamAlerts").value((Object) null))
				.andExpect(jsonPath("$.rhSummary").value((Object) null));
	}

	@Test
	void moodTodayIsNullUntilRegistered() throws Exception {
		get_(PAULA, "/home")
				.andExpect(jsonPath("$.moodToday").value((Object) null))
				.andExpect(jsonPath("$.onboarding").value((Object) null))
				.andExpect(jsonPath("$.currentPath").value((Object) null))
				.andExpect(jsonPath("$.latestNews[*].id").value(contains(3, 2, 1)));
	}

	@Test
	void managerSeesOverdueAlerts() throws Exception {
		get_(BRUNO, "/home")
				.andExpect(jsonPath("$.teamAlerts.length()").value(1))
				.andExpect(jsonPath("$.teamAlerts[0].name").value("Diego Rocha"))
				.andExpect(jsonPath("$.teamAlerts[0].pathTitle").value("Segurança da informação"))
				.andExpect(jsonPath("$.teamAlerts[0].label").value("Atrasado 3 dias"))
				.andExpect(jsonPath("$.rhSummary").value((Object) null));
	}

	/** Obrigatórias de pessoas ativas: Ana (em andamento), Diego (atrasada) e Bruno (concluída). */
	@Test
	void rhSeesCompanyNumbers() throws Exception {
		get_(CARLA, "/home")
				.andExpect(jsonPath("$.teamAlerts").value((Object) null))
				.andExpect(jsonPath("$.rhSummary.completionPercent").value(33))
				.andExpect(jsonPath("$.rhSummary.overdueCount").value(1))
				.andExpect(jsonPath("$.rhSummary.openSuggestions").value(2));
	}
}
