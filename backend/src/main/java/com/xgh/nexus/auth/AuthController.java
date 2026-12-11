package com.xgh.nexus.auth;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.xgh.nexus.auth.AuthDtos.LoginRequest;
import com.xgh.nexus.auth.AuthDtos.LoginResponse;
import com.xgh.nexus.auth.AuthDtos.MeResponse;
import com.xgh.nexus.common.security.CurrentUser;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;

/** docs/api/auth.md */
@Tag(name = "Autenticação")
@RestController
@RequestMapping("/auth")
public class AuthController {

	private final AuthService authService;

	public AuthController(AuthService authService) {
		this.authService = authService;
	}

	@Operation(summary = "Login com e-mail e senha (rota aberta)")
	@SecurityRequirements // sem cadeado no Swagger: é a única rota aberta
	@PostMapping("/login")
	public LoginResponse login(@Valid @RequestBody LoginRequest request) {
		return authService.login(request);
	}

	@Operation(summary = "Dados do usuário logado")
	@GetMapping("/me")
	public MeResponse me(@AuthenticationPrincipal CurrentUser me) {
		return authService.me(me.id());
	}
}
