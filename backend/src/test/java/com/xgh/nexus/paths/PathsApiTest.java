package com.xgh.nexus.paths;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;

import com.xgh.nexus.ApiTest;

/** docs/api/trilhas.md com os dados de exemplo da V2 e hoje = 10/12/2026. */
class PathsApiTest extends ApiTest {

	/** Respostas certas do quiz do curso 4 (Comunicação no trabalho): 1, 1, 0, 1. */
	static final String RIGHT = """
			{ "answers": [ { "questionId": 21, "optionIndex": 1 }, { "questionId": 22, "optionIndex": 1 },
			               { "questionId": 23, "optionIndex": 0 }, { "questionId": 24, "optionIndex": 1 } ] }
			""";
	static final String ONE_RIGHT = """
			{ "answers": [ { "questionId": 21, "optionIndex": 1 }, { "questionId": 22, "optionIndex": 0 },
			               { "questionId": 23, "optionIndex": 1 }, { "questionId": 24, "optionIndex": 0 } ] }
			""";

	@Test
	void catalogSplitsMinePathsAndOpenOnes() throws Exception {
		get_(ANA, "/paths")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.mine[*].id").value(contains(1, 3)))
				// Primeiros passos: curso 1 inteiro (3 módulos + quiz) de 7 itens = 57%.
				.andExpect(jsonPath("$.mine[0].mandatory").value(true))
				.andExpect(jsonPath("$.mine[0].origin").value("AUTO"))
				.andExpect(jsonPath("$.mine[0].status").value("IN_PROGRESS"))
				.andExpect(jsonPath("$.mine[0].progressPercent").value(57))
				.andExpect(jsonPath("$.mine[0].label").value("Até 31/12"))
				.andExpect(jsonPath("$.mine[0].courseCount").value(2))
				// Comunicação: 2 de 4 itens.
				.andExpect(jsonPath("$.mine[1].origin").value("SELF"))
				.andExpect(jsonPath("$.mine[1].progressPercent").value(50))
				.andExpect(jsonPath("$.mine[1].label").value("Sem prazo"))
				.andExpect(jsonPath("$.open[*].id").value(contains(4)));
	}

	@Test
	void pathDetailAccessRules() throws Exception {
		get_(ANA, "/paths/1")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.onboarding").value(true))
				.andExpect(jsonPath("$.assignment.dueDate").value("2026-12-31"))
				.andExpect(jsonPath("$.courses[0].status").value("COMPLETED"))
				.andExpect(jsonPath("$.courses[0].quizPassed").value(true))
				.andExpect(jsonPath("$.courses[1].status").value("NOT_STARTED"))
				.andExpect(jsonPath("$.courses[1].moduleCount").value(2));
		get_(ANA, "/paths/4").andExpect(status().isOk()).andExpect(jsonPath("$.assignment").value((Object) null));
		get_(ANA, "/paths/2")
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.message").value("Esta trilha não está disponível para você."));
		get_(CARLA, "/paths/2").andExpect(status().isOk());
		get_(ANA, "/paths/99").andExpect(status().isNotFound());
	}

	/** RF34, RN42: inscrição livre só em trilha aberta, sem prazo. */
	@Test
	void enrollOnlyOnceAndOnlyInOpenPaths() throws Exception {
		post_(ANA, "/paths/4/enroll", null)
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.origin").value("SELF"))
				.andExpect(jsonPath("$.mandatory").value(false))
				.andExpect(jsonPath("$.dueDate").value((Object) null))
				.andExpect(jsonPath("$.status").value("NOT_STARTED"))
				.andExpect(jsonPath("$.label").value("Sem prazo"));
		post_(ANA, "/paths/4/enroll", null)
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("ALREADY_ENROLLED"));
		post_(PAULA, "/paths/2/enroll", null)
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.message").value("Esta trilha não está aberta para inscrição."));
	}

	/** RN33: curso concluído = todos os módulos vistos e nota mínima no quiz. Roteiro da demo (Ana). */
	@Test
	void finishingACourseNeedsAllModulesAndAPassingQuiz() throws Exception {
		get_(ANA, "/courses/4")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("IN_PROGRESS"))
				.andExpect(jsonPath("$.modules[2].type").value("VIDEO"))
				.andExpect(jsonPath("$.modules[2].completed").value(false))
				.andExpect(jsonPath("$.quiz.available").value(false))
				.andExpect(jsonPath("$.quiz.questionCount").value(4));
		post_(ANA, "/courses/4/quiz/attempts", RIGHT)
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("MODULES_PENDING"));

		for (int i = 0; i < 2; i++) { // marcar de novo não dá erro
			post_(ANA, "/modules/13/complete", null)
					.andExpect(status().isOk())
					.andExpect(jsonPath("$.completedModules").value(3))
					.andExpect(jsonPath("$.quizAvailable").value(true))
					.andExpect(jsonPath("$.nextModuleId").value((Object) null));
		}
		assertThat(count("SELECT COUNT(*) FROM course_completions WHERE user_id = ? AND course_id = 4", ANA)).isZero();

		get_(ANA, "/courses/4/quiz")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.available").value(true))
				.andExpect(jsonPath("$.questions[0].options.length()").value(3))
				.andExpect(content().string(not(containsString("correct"))));

		post_(ANA, "/courses/4/quiz/attempts", ONE_RIGHT)
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.score").value(25))
				.andExpect(jsonPath("$.passed").value(false))
				.andExpect(jsonPath("$.courseCompleted").value(false));

		post_(ANA, "/courses/4/quiz/attempts", RIGHT)
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.score").value(100))
				.andExpect(jsonPath("$.minScore").value(70))
				.andExpect(jsonPath("$.passed").value(true))
				.andExpect(jsonPath("$.courseCompleted").value(true))
				.andExpect(jsonPath("$.pathId").value(3))
				.andExpect(jsonPath("$.pathProgressPercent").value(100))
				.andExpect(jsonPath("$.pathCompleted").value(true));

		assertThat(count("SELECT COUNT(*) FROM course_completions WHERE user_id = ? AND course_id = 4", ANA)).isOne();
		get_(ANA, "/courses/4").andExpect(jsonPath("$.status").value("COMPLETED"))
				.andExpect(jsonPath("$.quiz.bestScore").value(100));
	}

	@Test
	void quizAnswersMustCoverEveryQuestion() throws Exception {
		post_(RAFAEL, "/courses/4/quiz/attempts", "{\"answers\": [{\"questionId\": 21, \"optionIndex\": 1}]}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.answers").value("Responda todas as perguntas"));
		post_(RAFAEL, "/courses/4/quiz/attempts", RIGHT.replace("\"optionIndex\": 0", "\"optionIndex\": 7"))
				.andExpect(status().isUnprocessableContent());
	}

	@Test
	void courseOutsideYourPathsIsForbidden() throws Exception {
		get_(ANA, "/courses/3")
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.message").value("Este curso não está disponível para você."));
		post_(ANA, "/modules/6/complete", null).andExpect(status().isForbidden());
		get_(ANA, "/courses/99").andExpect(status().isNotFound());
	}

	/** RF39, RN18: o gestor vê a equipe direta, com progresso e sem as notas. */
	@Test
	void managerSeesDirectReportsProgressWithoutScores() throws Exception {
		get_(BRUNO, "/team/progress")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.teamName").value("Produto"))
				.andExpect(jsonPath("$.members[*].name").value(contains("Ana Souza", "Diego Rocha", "Rafael Costa")))
				.andExpect(jsonPath("$.members[1].paths[0].status").value("OVERDUE"))
				.andExpect(jsonPath("$.members[1].paths[0].label").value("Atrasado 3 dias"))
				.andExpect(jsonPath("$.members[1].paths[0].progressPercent").value(33))
				.andExpect(jsonPath("$.members[2].paths[0].status").value("COMPLETED"))
				.andExpect(jsonPath("$.members[2].paths[0].label").value("Concluído"))
				.andExpect(content().string(not(containsString("score"))));

		get_(ANA, "/team/progress")
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.message").value("Você não tem uma equipe para acompanhar."));
	}

	/** RF40, RN20: o RH vê só o status, atrasadas primeiro. */
	@Test
	void completionReportForRh() throws Exception {
		get_(CARLA, "/reports/completion?teamId=1")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.rows[0].name").value("Diego Rocha"))
				.andExpect(jsonPath("$.rows[0].status").value("OVERDUE"))
				.andExpect(jsonPath("$.summary.overdueCount").value(1))
				.andExpect(jsonPath("$.rows[0].progressPercent").doesNotExist())
				.andExpect(content().string(not(containsString("score"))));
		get_(CARLA, "/reports/completion?teamId=99").andExpect(status().isNotFound());
		get_(BRUNO, "/reports/completion").andExpect(status().isForbidden());
	}

	/** RF32: obrigatória, com prazo; quem já tem a trilha é ignorado. */
	@Test
	void assignToATeamSkipsWhoAlreadyHasThePath() throws Exception {
		post_(CARLA, "/assignments", "{\"pathId\": 2, \"userId\": null, \"teamId\": 1, \"dueDate\": \"2026-12-20\"}")
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.assigned").value(3))
				.andExpect(jsonPath("$.skipped").value(1));
		assertThat(count("SELECT COUNT(*) FROM assignments WHERE path_id = 2 AND origin = 'RH' AND mandatory"))
				.isEqualTo(4);

		post_(CARLA, "/assignments", "{\"pathId\": 2, \"userId\": 1, \"teamId\": 1, \"dueDate\": \"2026-12-01\"}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.userId").value("Escolha uma pessoa ou um time"))
				.andExpect(jsonPath("$.fields.dueDate").value("O prazo não pode estar no passado"));
		post_(ANA, "/assignments", "{\"pathId\": 2, \"userId\": 7, \"teamId\": null, \"dueDate\": \"2026-12-20\"}")
				.andExpect(status().isForbidden());
	}
}
