package com.xgh.nexus.people;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

import com.xgh.nexus.ApiTest;

/** docs/api/pessoas.md com os dados de exemplo da V2. */
class PeopleApiTest extends ApiTest {

	static final String JULIA = """
			{
			  "name": "Júlia Alves",
			  "email": "Julia.Alves@empresa.com",
			  "password": "Bemvinda@2026",
			  "role": "COLABORADOR",
			  "positionId": 5,
			  "unitId": 1,
			  "teamIds": [1],
			  "managerId": 2,
			  "buddyId": 4,
			  "admissionDate": "2026-12-09",
			  "birthDate": "2000-05-14"
			}
			""";

	/** Corpo do PUT com o gestor trocado. */
	static String person(String name, String email, String role, int positionId, int teamId, Long managerId) {
		return """
				{ "name": "%s", "email": "%s", "password": null, "role": "%s", "positionId": %d, "unitId": 1,
				  "teamIds": [%d], "managerId": %s, "buddyId": null, "admissionDate": "2023-03-01", "birthDate": null }
				""".formatted(name, email, role, positionId, teamId, managerId);
	}

	// ---------------------------------------------------------------- organograma e perfil

	@Test
	void orgChartHasOnlyActivePeopleUnderTheDirector() throws Exception {
		get_(ANA, "/org-chart")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.length()").value(1))
				.andExpect(jsonPath("$[0].name").value("Marcos Prado"))
				.andExpect(jsonPath("$[0].team").value("Diretoria"))
				.andExpect(jsonPath("$[0].children[*].name").value(
						org.hamcrest.Matchers.contains("Bruno Lima", "Carla Mendes", "Paula Reis")))
				.andExpect(jsonPath("$[0].children[0].initials").value("BL"))
				.andExpect(jsonPath("$[0].children[0].children[*].name").value(
						org.hamcrest.Matchers.contains("Ana Souza", "Diego Rocha", "Rafael Costa")))
				.andExpect(content().string(not(containsString("Lucas"))));
	}

	@Test
	void profileShowsCorporateDataAndBadgesButNoScores() throws Exception {
		get_(ANA, "/people/" + BRUNO)
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.name").value("Bruno Lima"))
				.andExpect(jsonPath("$.position.name").value("Tech Lead"))
				.andExpect(jsonPath("$.manager.name").value("Marcos Prado"))
				.andExpect(jsonPath("$.directReports.length()").value(3))
				.andExpect(jsonPath("$.responsibilities[0].description").value("Arquitetura do produto"))
				.andExpect(jsonPath("$.completedPaths[*].title").value(
						org.hamcrest.Matchers.contains("Primeiros passos", "Liderança 1")))
				.andExpect(jsonPath("$.completedPaths[0].completedAt").value("2023-03-20"))
				.andExpect(jsonPath("$.education").value("Ciência da Computação, FURB (2019)"))
				.andExpect(jsonPath("$.canEditResponsibilities").value(false))
				.andExpect(content().string(not(containsString("score"))))
				.andExpect(content().string(not(containsString("password"))));
	}

	/** RN08: só o gestor direto pode editar as responsabilidades. */
	@Test
	void onlyTheDirectManagerCanEditResponsibilities() throws Exception {
		get_(BRUNO, "/people/" + ANA).andExpect(jsonPath("$.canEditResponsibilities").value(true));

		put_(BRUNO, "/people/" + ANA + "/responsibilities",
				"{\"responsibilities\": [\"Telas do módulo de trilhas\", \"Testes do app web\"]}")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.personId").value(ANA))
				.andExpect(jsonPath("$.responsibilities[*].description").value(
						org.hamcrest.Matchers.contains("Telas do módulo de trilhas", "Testes do app web")));

		put_(CARLA, "/people/" + ANA + "/responsibilities", "{\"responsibilities\": []}")
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.message").value("Só o gestor direto pode editar as responsabilidades."));

		put_(BRUNO, "/people/" + ANA + "/responsibilities", "{\"responsibilities\": [\"x\"]}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.responsibilities")
						.value("Cada responsabilidade precisa ter entre 2 e 255 caracteres"));
	}

	/** RN13: formação só aparece se a pessoa quiser; ela mesma e o RH sempre veem. */
	@Test
	void hiddenEducationOnlyForSelfAndRh() throws Exception {
		get_(DIEGO, "/people/" + CARLA)
				.andExpect(jsonPath("$.showEducation").value(false))
				.andExpect(jsonPath("$.education").value((Object) null));
		get_(CARLA, "/people/" + CARLA).andExpect(jsonPath("$.education").value("Psicologia, UFSC (2015)"));
	}

	@Test
	void inactivePersonIsNotFoundExceptForRh() throws Exception {
		get_(ANA, "/people/" + LUCAS)
				.andExpect(status().isNotFound())
				.andExpect(jsonPath("$.message").value("Pessoa não encontrada."));
		get_(CARLA, "/people/" + LUCAS).andExpect(status().isOk()).andExpect(jsonPath("$.active").value(false));
		get_(CARLA, "/people/999").andExpect(status().isNotFound());
	}

	// ---------------------------------------------------------------- cadastro (RH)

	@Test
	void peopleListIsOnlyForRhAndIgnoresCaseAndAccents() throws Exception {
		get_(ANA, "/people").andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("FORBIDDEN"));

		get_(CARLA, "/people?q=ro&active=true")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$[*].name").value(org.hamcrest.Matchers.contains("Diego Rocha")))
				.andExpect(jsonPath("$[0].manager.name").value("Bruno Lima"));
		get_(CARLA, "/people?q=ÁNA").andExpect(jsonPath("$[*].name").value(org.hamcrest.Matchers.contains("Ana Souza")));
		get_(CARLA, "/people?active=false").andExpect(jsonPath("$[*].name").value(org.hamcrest.Matchers.contains("Lucas Neri")));
	}

	/** RF01 e RF33: a conta nasce com a trilha de onboarding, prazo de 30 dias a partir da admissão. */
	@Test
	void createdPersonGetsOnboardingAndCanLogIn() throws Exception {
		String body = post_(CARLA, "/people", JULIA)
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.name").value("Júlia Alves"))
				.andExpect(jsonPath("$.email").value("julia.alves@empresa.com"))
				.andExpect(jsonPath("$.manager.name").value("Bruno Lima"))
				.andExpect(jsonPath("$.buddy.name").value("Diego Rocha"))
				.andExpect(jsonPath("$.teams[0].name").value("Produto"))
				.andExpect(jsonPath("$.onboardingAssignment.pathId").value(1))
				.andExpect(jsonPath("$.onboardingAssignment.origin").value("AUTO"))
				.andExpect(jsonPath("$.onboardingAssignment.mandatory").value(true))
				.andExpect(jsonPath("$.onboardingAssignment.dueDate").value("2027-01-08"))
				.andExpect(content().string(not(containsString("password"))))
				.andReturn().getResponse().getContentAsString();
		long id = ((Number) com.jayway.jsonpath.JsonPath.read(body, "$.id")).longValue();

		assertThat(jdbc.queryForObject("SELECT password_hash FROM users WHERE id = ?", String.class, id))
				.startsWith("$2").doesNotContain("Bemvinda");
		mvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
				.content("{\"email\": \"julia.alves@empresa.com\", \"password\": \"Bemvinda@2026\"}"))
				.andExpect(status().isOk());
	}

	/** RN01: e-mail único, sem diferenciar maiúsculas. */
	@Test
	void duplicateEmailIs409() throws Exception {
		post_(CARLA, "/people", JULIA.replace("Julia.Alves", "ANA.SOUZA"))
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("EMAIL_ALREADY_EXISTS"))
				.andExpect(jsonPath("$.fields.email").value("Já existe uma pessoa com este e-mail"));
	}

	@Test
	void invalidPersonIs422WithFieldMessages() throws Exception {
		post_(CARLA, "/people", JULIA.replace("\"Júlia Alves\"", "\"Jo\"").replace("\"Bemvinda@2026\"", "null")
				.replace("\"managerId\": 2", "\"managerId\": 8").replace("\"positionId\": 5", "\"positionId\": 99"))
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.code").value("VALIDATION_ERROR"))
				.andExpect(jsonPath("$.fields.name").value("Digite o nome completo"));

		post_(CARLA, "/people", JULIA.replace("\"Bemvinda@2026\"", "null")
				.replace("\"managerId\": 2", "\"managerId\": 8").replace("\"positionId\": 5", "\"positionId\": 99"))
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.fields.password").value("A senha precisa ter pelo menos 8 caracteres"))
				.andExpect(jsonPath("$.fields.managerId").value("Gestor não encontrado ou inativo"))
				.andExpect(jsonPath("$.fields.positionId").value("Escolha um cargo"));

		post_(ANA, "/people", JULIA).andExpect(status().isForbidden());
	}

	/** RN04 (RNF27): a hierarquia não pode ter ciclo, nem direto, nem indireto, nem consigo mesma. */
	@Test
	void managerThatWouldCreateACycleIs409() throws Exception {
		put_(CARLA, "/people/" + BRUNO, person("Bruno Lima", "bruno.lima@empresa.com", "GESTOR", 3, 1, ANA))
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("HIERARCHY_CYCLE"))
				.andExpect(jsonPath("$.fields.managerId").value("Ana Souza já está abaixo desta pessoa na hierarquia"));

		put_(CARLA, "/people/" + MARCOS, person("Marcos Prado", "marcos.prado@empresa.com", "GESTOR", 7, 5, ANA))
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("HIERARCHY_CYCLE"));

		put_(CARLA, "/people/" + BRUNO, person("Bruno Lima", "bruno.lima@empresa.com", "GESTOR", 3, 1, BRUNO))
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("HIERARCHY_CYCLE"));

		assertThat(count("SELECT manager_id FROM users WHERE id = ?", BRUNO)).isEqualTo(MARCOS);
	}

	@Test
	void updateKeepsPasswordWhenNull() throws Exception {
		String before = jdbc.queryForObject("SELECT password_hash FROM users WHERE id = ?", String.class, DIEGO);
		put_(CARLA, "/people/" + DIEGO, person("Diego Rocha", "diego.rocha@empresa.com", "COLABORADOR", 3, 1, MARCOS))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.position.name").value("Tech Lead"))
				.andExpect(jsonPath("$.manager.name").value("Marcos Prado"))
				.andExpect(jsonPath("$.onboardingAssignment").doesNotExist());
		assertThat(jdbc.queryForObject("SELECT password_hash FROM users WHERE id = ?", String.class, DIEGO))
				.isEqualTo(before);
	}

	/** RN02: inativar, nunca excluir; com as duas travas do contrato. */
	@Test
	void statusChangeRules() throws Exception {
		patch_(CARLA, "/people/" + CARLA + "/status", "{\"active\": false}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.message").value("Você não pode inativar a própria conta."));
		patch_(CARLA, "/people/" + BRUNO + "/status", "{\"active\": false}")
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.message").value("Troque o gestor das pessoas da equipe antes de inativar."));
		patch_(ANA, "/people/" + PAULA + "/status", "{\"active\": false}").andExpect(status().isForbidden());

		patch_(CARLA, "/people/" + PAULA + "/status", "{\"active\": false}")
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(PAULA))
				.andExpect(jsonPath("$.active").value(false));
		assertThat(count("SELECT COUNT(*) FROM users WHERE id = ? AND NOT active", PAULA)).isEqualTo(1);
	}

	// ---------------------------------------------------------------- estrutura

	@Test
	void structureLists() throws Exception {
		get_(ANA, "/units").andExpect(jsonPath("$[0].name").value("Blumenau"));
		get_(ANA, "/positions")
				.andExpect(jsonPath("$[0].name").value("Dev Júnior"))
				.andExpect(jsonPath("$[0].nextPosition.name").value("Dev Pleno"))
				.andExpect(jsonPath("$[2].nextPosition").value((Object) null));
		get_(ANA, "/teams")
				.andExpect(jsonPath("$[0].name").value("Produto"))
				.andExpect(jsonPath("$[0].memberCount").value(4))
				.andExpect(jsonPath("$[3].name").value("Comercial"))
				.andExpect(jsonPath("$[3].memberCount").value(0));
	}
}
