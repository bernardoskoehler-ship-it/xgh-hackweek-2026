package com.xgh.nexus;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.transaction.annotation.Transactional;

import com.jayway.jsonpath.JsonPath;

/**
 * Base dos testes de rota: MySQL de verdade (Testcontainers), dados de exemplo da V2 e "hoje" fixo em
 * 10/12/2026. Cada teste roda numa transação desfeita no fim, então o que um teste grava não vaza para outro.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@Transactional
public abstract class ApiTest {

	protected static final long ANA = 1, BRUNO = 2, CARLA = 3, DIEGO = 4, RAFAEL = 5, MARCOS = 6, PAULA = 7,
			LUCAS = 8;

	private static final Map<Long, String> EMAILS = Map.of(ANA, "ana.souza", BRUNO, "bruno.lima", CARLA,
			"carla.mendes", DIEGO, "diego.rocha", RAFAEL, "rafael.costa", MARCOS, "marcos.prado", PAULA,
			"paula.reis");
	private static final Map<Long, String> TOKENS = new ConcurrentHashMap<>();

	@Autowired protected MockMvc mvc;
	@Autowired protected JdbcTemplate jdbc;

	/** Token de uma pessoa dos dados de exemplo (senha Senha@123). Guardado entre os testes. */
	protected String token(long userId) throws Exception {
		String cached = TOKENS.get(userId);
		if (cached != null) {
			return cached;
		}
		String body = mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
				.content("{\"email\": \"%s@empresa.com\", \"password\": \"Senha@123\"}".formatted(EMAILS.get(userId))))
				.andReturn().getResponse().getContentAsString();
		String token = JsonPath.read(body, "$.accessToken");
		TOKENS.put(userId, token);
		return token;
	}

	protected ResultActions get_(long as, String path) throws Exception {
		return send(as, get("/api/v1" + path), null);
	}

	protected ResultActions post_(long as, String path, String json) throws Exception {
		return send(as, post("/api/v1" + path), json);
	}

	protected ResultActions put_(long as, String path, String json) throws Exception {
		return send(as, put("/api/v1" + path), json);
	}

	protected ResultActions patch_(long as, String path, String json) throws Exception {
		return send(as, patch("/api/v1" + path), json);
	}

	private ResultActions send(long as, MockHttpServletRequestBuilder request, String json) throws Exception {
		request.header("Authorization", "Bearer " + token(as));
		if (json != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json);
		}
		return mvc.perform(request);
	}

	protected long count(String sql, Object... args) {
		return jdbc.queryForObject(sql, Long.class, args);
	}
}
