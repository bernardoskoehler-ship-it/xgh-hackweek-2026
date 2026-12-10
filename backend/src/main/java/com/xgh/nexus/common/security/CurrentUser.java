package com.xgh.nexus.common.security;

import com.xgh.nexus.people.Role;

/**
 * Quem está chamando a API. Nos controllers:
 * <pre>
 * public HomeResponse home(@AuthenticationPrincipal CurrentUser me) { ... me.id() ... }
 * </pre>
 * O perfil vem do banco a cada requisição, não do token: mudou o perfil, vale na hora.
 */
public record CurrentUser(Long id, Role role) {

	public boolean is(Role other) {
		return role == other;
	}
}
