package com.xgh.nexus.auth;

import java.util.List;

import com.xgh.nexus.common.dto.IdName;
import com.xgh.nexus.people.Role;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Corpos e respostas de docs/api/auth.md. Os nomes dos campos são os do contrato. */
public final class AuthDtos {

	private AuthDtos() {
	}

	public record LoginRequest(
			@NotBlank(message = "Digite um e-mail válido")
			@Email(message = "Digite um e-mail válido")
			@Size(max = 150, message = "Digite um e-mail válido")
			String email,

			@NotBlank(message = "Digite sua senha")
			String password) {

		/** E-mail colado com espaço não pode virar erro de validação. */
		public LoginRequest {
			email = email == null ? null : email.trim();
		}
	}

	public record LoginResponse(String accessToken, String tokenType, long expiresIn, LoginUser user) {
	}

	public record LoginUser(Long id, String name, String email, Role role) {
	}

	/** GET /auth/me. {@code manager} é null para quem não tem gestor direto. */
	public record MeResponse(
			Long id,
			String name,
			String email,
			Role role,
			String initials,
			IdName position,
			IdName unit,
			List<IdName> teams,
			IdName manager) {
	}
}
