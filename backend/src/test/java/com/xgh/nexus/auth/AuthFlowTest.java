package com.xgh.nexus.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.jayway.jsonpath.JsonPath;
import com.xgh.nexus.TestcontainersConfiguration;

/**
 * docs/api/auth.md de ponta a ponta, com MySQL de verdade e os dados de exemplo da V2
 * (os mesmos usuários e IDs do contrato; senha de todos: Senha@123).
 */
@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
class AuthFlowTest {

	static final String PASSWORD = "Senha@123";
	static final long ANA = 1, BRUNO = 2, RAFAEL = 5, MARCOS = 6;

	@Autowired MockMvc mvc;
	@Autowired JdbcTemplate jdbc;

	ResultActions login(String email, String password) throws Exception {
		return mvc.perform(post("/api/v1/auth/login")
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"email\": \"%s\", \"password\": \"%s\"}".formatted(email, password)));
	}

	String tokenOf(String email) throws Exception {
		String body = login(email, PASSWORD).andReturn().getResponse().getContentAsString();
		return JsonPath.read(body, "$.accessToken");
	}

	ResultActions me(String token) throws Exception {
		return mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + token));
	}

	@Test
	void loginReturnsTokenAndUser() throws Exception {
		login("ana.souza@empresa.com", PASSWORD)
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.accessToken").isString())
				.andExpect(jsonPath("$.tokenType").value("Bearer"))
				.andExpect(jsonPath("$.expiresIn").value(3600))
				.andExpect(jsonPath("$.user.id").value(ANA))
				.andExpect(jsonPath("$.user.name").value("Ana Souza"))
				.andExpect(jsonPath("$.user.email").value("ana.souza@empresa.com"))
				.andExpect(jsonPath("$.user.role").value("COLABORADOR"))
				.andExpect(content().string(not(containsString("password"))));
	}

	@Test
	void emailIsCaseInsensitiveAndTrimmed() throws Exception {
		login("  Ana.Souza@EMPRESA.com ", PASSWORD).andExpect(status().isOk());
	}

	/** RN02: senha errada, e-mail inexistente e pessoa inativa (Lucas) dão o mesmo erro. */
	@Test
	void wrongPasswordUnknownEmailAndInactiveUserLookTheSame() throws Exception {
		for (String[] attempt : new String[][] {
				{ "ana.souza@empresa.com", "senha-errada" },
				{ "ninguem@empresa.com", PASSWORD },
				{ "lucas.neri@empresa.com", PASSWORD } }) {
			login(attempt[0], attempt[1])
					.andExpect(status().isUnauthorized())
					.andExpect(jsonPath("$.code").value("INVALID_CREDENTIALS"))
					.andExpect(jsonPath("$.message").value("E-mail ou senha incorretos."));
		}
	}

	@Test
	void invalidFieldsAre422() throws Exception {
		login("nao-e-email", "")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.code").value("VALIDATION_ERROR"))
				.andExpect(jsonPath("$.fields.email").value("Digite um e-mail válido"))
				.andExpect(jsonPath("$.fields.password").value("Digite sua senha"));
	}

	/** Mesmo exemplo de resposta de docs/api/auth.md. */
	@Test
	void meMatchesTheContractExample() throws Exception {
		me(tokenOf("ana.souza@empresa.com"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(ANA))
				.andExpect(jsonPath("$.name").value("Ana Souza"))
				.andExpect(jsonPath("$.email").value("ana.souza@empresa.com"))
				.andExpect(jsonPath("$.role").value("COLABORADOR"))
				.andExpect(jsonPath("$.initials").value("AS"))
				.andExpect(jsonPath("$.position.id").value(1))
				.andExpect(jsonPath("$.position.name").value("Dev Júnior"))
				.andExpect(jsonPath("$.unit.name").value("Blumenau"))
				.andExpect(jsonPath("$.teams.length()").value(1))
				.andExpect(jsonPath("$.teams[0].name").value("Produto"))
				.andExpect(jsonPath("$.manager.id").value(BRUNO))
				.andExpect(jsonPath("$.manager.name").value("Bruno Lima"))
				.andExpect(content().string(not(containsString("password"))));
	}

	@Test
	void directorHasNullManager() throws Exception {
		me(tokenOf("marcos.prado@empresa.com"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(MARCOS))
				.andExpect(jsonPath("$.role").value("GESTOR"))
				.andExpect(jsonPath("$.manager").value((Object) null));
	}

	@Test
	void meWithoutValidTokenIs401() throws Exception {
		mvc.perform(get("/api/v1/auth/me"))
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
		me("nao-e-um-token")
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
	}

	/** RN02: inativada, a pessoa perde o acesso na hora, mesmo com um token ainda válido. */
	@Test
	void inactivatedUserLosesAccessImmediately() throws Exception {
		String token = tokenOf("rafael.costa@empresa.com");
		me(token).andExpect(status().isOk());

		jdbc.update("UPDATE users SET active = FALSE WHERE id = ?", RAFAEL);
		try {
			me(token)
					.andExpect(status().isUnauthorized())
					.andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
		}
		finally {
			jdbc.update("UPDATE users SET active = TRUE WHERE id = ?", RAFAEL);
		}
	}

	@Test
	void passwordsAreStoredAsBcrypt() {
		assertThat(jdbc.queryForList("SELECT password_hash FROM users", String.class))
				.isNotEmpty()
				.allSatisfy(hash -> assertThat(hash).startsWith("$2").doesNotContain(PASSWORD));
	}
}
