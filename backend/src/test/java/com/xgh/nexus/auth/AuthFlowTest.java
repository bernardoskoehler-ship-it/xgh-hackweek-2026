package com.xgh.nexus.auth;

import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.LocalDate;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.jayway.jsonpath.JsonPath;
import com.xgh.nexus.TestcontainersConfiguration;
import com.xgh.nexus.org.Position;
import com.xgh.nexus.org.Team;
import com.xgh.nexus.org.Unit;
import com.xgh.nexus.people.Role;
import com.xgh.nexus.people.User;

import jakarta.persistence.EntityManager;
import org.springframework.transaction.support.TransactionTemplate;

/** docs/api/auth.md, de ponta a ponta, com MySQL de verdade. Pessoas como as dos dados de exemplo do contrato. */
@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
class AuthFlowTest {

	static final String PASSWORD = "Senha@123";

	@Autowired MockMvc mvc;
	@Autowired JdbcTemplate jdbc;
	@Autowired EntityManager em;
	@Autowired TransactionTemplate tx;
	@Autowired PasswordEncoder passwordEncoder;

	Long anaId;
	Long marcosId;

	@BeforeEach
	void seed() {
		jdbc.update("DELETE FROM team_members");
		jdbc.update("UPDATE users SET manager_id = NULL, buddy_id = NULL");
		jdbc.update("DELETE FROM users");
		jdbc.update("DELETE FROM teams");
		jdbc.update("DELETE FROM positions");
		jdbc.update("DELETE FROM units");

		tx.executeWithoutResult(status -> {
			String hash = passwordEncoder.encode(PASSWORD);
			Unit blumenau = persist(new Unit("Blumenau"));
			Team produto = persist(new Team("Produto"));
			Team pessoas = persist(new Team("Pessoas"));
			LocalDate admission = LocalDate.of(2026, 1, 5);

			User marcos = persist(new User("Marcos Prado", "marcos.prado@empresa.com", hash, Role.GESTOR,
					persist(new Position("Diretor")), blumenau, admission));
			User bruno = persist(new User("Bruno Lima", "bruno.lima@empresa.com", hash, Role.GESTOR,
					persist(new Position("Tech Lead")), blumenau, admission));
			bruno.setManager(marcos);
			User ana = persist(new User("Ana Souza", "ana.souza@empresa.com", hash, Role.COLABORADOR,
					persist(new Position("Dev Júnior")), blumenau, admission));
			ana.setManager(bruno);
			ana.getTeams().add(pessoas);   // fora de ordem de propósito: a resposta ordena por id
			ana.getTeams().add(produto);
			User lucas = persist(new User("Lucas Neri", "lucas.neri@empresa.com", hash, Role.COLABORADOR,
					persist(new Position("Vendedor")), blumenau, admission));
			lucas.setActive(false);

			anaId = ana.getId();
			marcosId = marcos.getId();
		});
	}

	<T> T persist(T entity) {
		em.persist(entity);
		return entity;
	}

	ResultActions login(String email, String password) throws Exception {
		return mvc.perform(post("/api/v1/auth/login")
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"email\": \"%s\", \"password\": \"%s\"}".formatted(email, password)));
	}

	String tokenOf(String email) throws Exception {
		String body = login(email, PASSWORD).andReturn().getResponse().getContentAsString();
		return JsonPath.read(body, "$.accessToken");
	}

	@Test
	void loginReturnsTokenAndUser() throws Exception {
		login("ana.souza@empresa.com", PASSWORD)
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.accessToken").isString())
				.andExpect(jsonPath("$.tokenType").value("Bearer"))
				.andExpect(jsonPath("$.expiresIn").value(3600))
				.andExpect(jsonPath("$.user.id").value(anaId))
				.andExpect(jsonPath("$.user.name").value("Ana Souza"))
				.andExpect(jsonPath("$.user.email").value("ana.souza@empresa.com"))
				.andExpect(jsonPath("$.user.role").value("COLABORADOR"))
				.andExpect(content().string(not(containsString("password"))));
	}

	@Test
	void emailIsCaseInsensitive() throws Exception {
		login("  Ana.Souza@EMPRESA.com ", PASSWORD).andExpect(status().isOk());
	}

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

	@Test
	void meReturnsTheLoggedUser() throws Exception {
		mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + tokenOf("ana.souza@empresa.com")))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(anaId))
				.andExpect(jsonPath("$.name").value("Ana Souza"))
				.andExpect(jsonPath("$.role").value("COLABORADOR"))
				.andExpect(jsonPath("$.initials").value("AS"))
				.andExpect(jsonPath("$.position.name").value("Dev Júnior"))
				.andExpect(jsonPath("$.unit.name").value("Blumenau"))
				.andExpect(jsonPath("$.teams[0].name").value("Produto"))
				.andExpect(jsonPath("$.teams[1].name").value("Pessoas"))
				.andExpect(jsonPath("$.manager.name").value("Bruno Lima"))
				.andExpect(content().string(not(containsString("password"))));
	}

	@Test
	void meWithoutManagerHasNullManager() throws Exception {
		mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + tokenOf("marcos.prado@empresa.com")))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(marcosId))
				.andExpect(jsonPath("$.manager").value((Object) null))
				.andExpect(jsonPath("$.teams").isEmpty());
	}

	@Test
	void meWithoutValidTokenIs401() throws Exception {
		mvc.perform(get("/api/v1/auth/me"))
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
		mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer nao-e-um-token"))
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
	}

	/** RN02: inativada, a pessoa perde o acesso na hora, mesmo com um token ainda válido. */
	@Test
	void inactivatedUserLosesAccessImmediately() throws Exception {
		String token = tokenOf("ana.souza@empresa.com");
		jdbc.update("UPDATE users SET active = FALSE WHERE id = ?", anaId);

		mvc.perform(get("/api/v1/auth/me").header("Authorization", "Bearer " + token))
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
	}

	@Test
	void passwordIsStoredAsBcrypt() {
		String hash = jdbc.queryForObject("SELECT password_hash FROM users WHERE id = ?", String.class, anaId);
		org.assertj.core.api.Assertions.assertThat(hash).startsWith("$2").doesNotContain(PASSWORD);
	}
}
