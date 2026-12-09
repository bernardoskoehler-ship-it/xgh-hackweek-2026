package com.xgh.nexus.common.error;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.xgh.nexus.TestcontainersConfiguration;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

/**
 * Todo erro sai no formato {code, message, fields} de docs/api/README.md,
 * e todo @RestController fica embaixo de /api/v1.
 */
@SpringBootTest
@AutoConfigureMockMvc
@Import({ TestcontainersConfiguration.class, ApiErrorFormatTest.ProbeController.class })
class ApiErrorFormatTest {

	@Autowired
	MockMvc mvc;

	@Test
	void protectedRouteWithoutTokenIs401() throws Exception {
		mvc.perform(get("/api/v1/home"))
				.andExpect(status().isUnauthorized())
				.andExpect(jsonPath("$.code").value("UNAUTHORIZED"))
				.andExpect(jsonPath("$.message").value("Sessão expirada. Entre novamente."))
				.andExpect(jsonPath("$.fields").doesNotExist());
	}

	@Test
	void apiExceptionKeepsCodeAndStatus() throws Exception {
		mvc.perform(get("/api/v1/_probe/conflict").with(user("ana")))
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("EMAIL_ALREADY_EXISTS"))
				.andExpect(jsonPath("$.message").value("Já existe uma pessoa com este e-mail."));
	}

	@Test
	void invalidBodyIs422WithFieldMessages() throws Exception {
		mvc.perform(post("/api/v1/_probe/validate").with(user("ana"))
						.contentType(MediaType.APPLICATION_JSON)
						.content("{\"email\": \"nao-e-email\", \"name\": \"\"}"))
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.code").value("VALIDATION_ERROR"))
				.andExpect(jsonPath("$.fields.email").value("Digite um e-mail válido"))
				.andExpect(jsonPath("$.fields.name").value("Digite o nome completo"));
	}

	@Test
	void malformedJsonIs422() throws Exception {
		mvc.perform(post("/api/v1/_probe/validate").with(user("ana"))
						.contentType(MediaType.APPLICATION_JSON)
						.content("{nope"))
				.andExpect(status().isUnprocessableContent())
				.andExpect(jsonPath("$.code").value("VALIDATION_ERROR"));
	}

	@Test
	void wrongRoleIs403() throws Exception {
		mvc.perform(get("/api/v1/_probe/rh-only").with(user("ana").roles("COLABORADOR")))
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.code").value("FORBIDDEN"));

		mvc.perform(get("/api/v1/_probe/rh-only").with(user("carla").roles("RH")))
				.andExpect(status().isOk());
	}

	@Test
	void unknownRouteIs404() throws Exception {
		mvc.perform(get("/api/v1/nao-existe").with(user("ana")))
				.andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("NOT_FOUND"));
	}

	@Test
	void swaggerIsOpen() throws Exception {
		mvc.perform(get("/v3/api-docs")).andExpect(status().isOk());
	}

	/** Controller só de teste, para exercitar o handler de erros sem depender de módulos reais. */
	@RestController
	static class ProbeController {

		record ProbeRequest(
				@NotBlank(message = "Digite o nome completo") String name,
				@Email(message = "Digite um e-mail válido") String email) {
		}

		@GetMapping("/_probe/conflict")
		void conflict() {
			throw new ApiException(ErrorCode.EMAIL_ALREADY_EXISTS);
		}

		@PostMapping("/_probe/validate")
		void validate(@Valid @RequestBody ProbeRequest body) {
		}

		@PreAuthorize("hasRole('RH')")
		@GetMapping("/_probe/rh-only")
		String rhOnly() {
			return "ok";
		}
	}
}
