package com.xgh.nexus.comms;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.matchesPattern;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;

import com.jayway.jsonpath.JsonPath;
import com.xgh.nexus.ApiTest;

/** docs/api/comunicacao.md com os dados de exemplo da V2 e hoje = 10/12/2026 (quinta-feira). */
class CommsApiTest extends ApiTest {

	/** RN30: um humor por pessoa por dia. */
	@Test
	void oneMoodPerDay() throws Exception {
		post_(PAULA, "/moods", "{\"value\": 4}")
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.day").value("2026-12-10"))
				.andExpect(jsonPath("$.value").value(4));
		post_(PAULA, "/moods", "{\"value\": 2}")
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("MOOD_ALREADY_REGISTERED"));
		post_(MARCOS, "/moods", "{\"value\": 6}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.value").value("Escolha um valor de 1 a 5"));
	}

	/** RN28: média da equipe direta nos últimos 7 dias, sem o valor de cada pessoa. */
	@Test
	void teamMoodAverage() throws Exception {
		get_(BRUNO, "/team/mood")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.periodDays").value(7))
				.andExpect(jsonPath("$.from").value("2026-12-04"))
				.andExpect(jsonPath("$.to").value("2026-12-10"))
				.andExpect(jsonPath("$.answers").value(8))
				.andExpect(jsonPath("$.enoughAnswers").value(true))
				.andExpect(jsonPath("$.average").value(4.1));
		get_(ANA, "/team/mood").andExpect(status().isForbidden());
	}

	@Test
	void teamMoodNeedsThreeAnswers() throws Exception {
		jdbc.update("DELETE FROM moods WHERE user_id IN (1, 4)");
		get_(BRUNO, "/team/mood")
				.andExpect(jsonPath("$.answers").value(2))
				.andExpect(jsonPath("$.enoughAnswers").value(false))
				.andExpect(jsonPath("$.average").value((Object) null));
	}

	@Test
	void culture() throws Exception {
		get_(ANA, "/culture")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.values[*].title").value(contains("Cliente no centro", "Transparência", "Aprender sempre")))
				.andExpect(jsonPath("$.policies[*].id").value(contains(2, 5)))
				.andExpect(jsonPath("$.policies[0].createdAt").value("2026-12-08T10:00:00-03:00"));
	}

	/** RF21: empresa toda e os times da pessoa; o rótulo da data vem pronto. */
	@Test
	void newsVisibilityAndLabels() throws Exception {
		get_(ANA, "/news")
				.andExpect(jsonPath("$[*].id").value(contains(3, 2, 4, 1)))
				.andExpect(jsonPath("$[0].label").value("Ontem"))
				.andExpect(jsonPath("$[0].publishedAt").value("2026-12-09T09:00:00-03:00"))
				.andExpect(jsonPath("$[1].label").value("Ter"))
				.andExpect(jsonPath("$[2].teamName").value("Produto"))
				.andExpect(jsonPath("$[2].label").value("Seg"))
				.andExpect(jsonPath("$[0].authorName").value("Carla Mendes"));
		get_(PAULA, "/news").andExpect(jsonPath("$[*].id").value(contains(3, 2, 1)));
	}

	@Test
	void onlyRhPublishesNews() throws Exception {
		post_(CARLA, "/news", "{\"title\": \"Confraternização de fim de ano\", \"body\": \"Dia 18/12, às 18h.\", \"teamId\": null}")
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.label").value("Hoje"))
				.andExpect(jsonPath("$.teamId").value((Object) null))
				.andExpect(jsonPath("$.authorName").value("Carla Mendes"));
		get_(PAULA, "/news").andExpect(jsonPath("$[0].title").value("Confraternização de fim de ano"));

		post_(CARLA, "/news", "{\"title\": \"\", \"body\": \"x\", \"teamId\": 99}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.title").value("Digite o título"));
		post_(CARLA, "/news", "{\"title\": \"Aviso\", \"body\": \"x\", \"teamId\": 99}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.teamId").value("Time não encontrado"));
		post_(ANA, "/news", "{\"title\": \"Aviso\", \"body\": \"x\", \"teamId\": null}")
				.andExpect(status().isForbidden());
	}

	/** RN31, RNF18: sugestão anônima não grava o autor, nem no banco. */
	@Test
	void anonymousSuggestionStoresNoAuthor() throws Exception {
		String body = post_(ANA, "/suggestions", "{\"text\": \"Poderíamos ter uma sala silenciosa.\", \"anonymous\": true}")
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.protocol").value(matchesPattern("NX-[A-HJ-NP-Z2-9]{6}")))
				.andExpect(jsonPath("$.status").value("OPEN"))
				.andReturn().getResponse().getContentAsString();
		long id = ((Number) JsonPath.read(body, "$.id")).longValue();
		String protocol = JsonPath.read(body, "$.protocol");
		assertThat(count("SELECT COUNT(*) FROM suggestions WHERE id = ? AND author_id IS NULL", id)).isOne();

		get_(PAULA, "/suggestions/protocol/" + protocol.toLowerCase())
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.protocol").value(protocol))
				.andExpect(jsonPath("$.reply").value((Object) null))
				.andExpect(jsonPath("$.authorName").doesNotExist());

		get_(CARLA, "/suggestions?status=OPEN")
				.andExpect(jsonPath("$[0].id").value(id))
				.andExpect(jsonPath("$[0].anonymous").value(true))
				.andExpect(jsonPath("$[0].authorName").value((Object) null));
	}

	@Test
	void identifiedSuggestionKeepsTheAuthor() throws Exception {
		String body = post_(DIEGO, "/suggestions", "{\"text\": \"Slides do workshop depois do evento.\", \"anonymous\": false}")
				.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		long id = ((Number) JsonPath.read(body, "$.id")).longValue();
		assertThat(count("SELECT author_id FROM suggestions WHERE id = ?", id)).isEqualTo(DIEGO);

		post_(DIEGO, "/suggestions", "{\"text\": \"curta\", \"anonymous\": false}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.text").value("Escreva pelo menos 10 caracteres"));
	}

	@Test
	void rhRepliesAndTheProtocolShowsTheAnswer() throws Exception {
		get_(ANA, "/suggestions").andExpect(status().isForbidden());
		post_(CARLA, "/suggestions/12/reply", "{\"reply\": \"A sala 3 vira sala de foco.\"}")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.status").value("ANSWERED"))
				.andExpect(jsonPath("$.repliedAt").value("2026-12-10T15:00:00-03:00"));
		get_(ANA, "/suggestions/protocol/NX-7K2P9Q")
				.andExpect(jsonPath("$.status").value("ANSWERED"))
				.andExpect(jsonPath("$.reply").value("A sala 3 vira sala de foco."));
		post_(CARLA, "/suggestions/999/reply", "{\"reply\": \"Oi\"}").andExpect(status().isNotFound());
		get_(ANA, "/suggestions/protocol/NX-AAAAAA")
				.andExpect(status().isNotFound())
				.andExpect(jsonPath("$.message").value("Nenhuma sugestão com este protocolo."));
	}
}
