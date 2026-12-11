package com.xgh.nexus.home;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.xgh.nexus.common.security.CurrentUser;
import com.xgh.nexus.home.HomeDtos.Home;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;

/** docs/api/home.md. */
@Tag(name = "Página inicial")
@RestController
public class HomeController {

	private final HomeService home;

	public HomeController(HomeService home) {
		this.home = home;
	}

	@Operation(summary = "Todos os blocos da página inicial do usuário logado")
	@GetMapping("/home")
	public Home home(@AuthenticationPrincipal CurrentUser me) {
		return home.home(me);
	}
}
