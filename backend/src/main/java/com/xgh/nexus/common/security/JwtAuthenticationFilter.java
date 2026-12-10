package com.xgh.nexus.common.security;

import java.io.IOException;
import java.util.List;

import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import com.xgh.nexus.auth.JwtService;
import com.xgh.nexus.people.UserRepository;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Lê o "Authorization: Bearer ..." e autentica a requisição.
 * Token inválido, expirado ou de pessoa inativa (RN02): a requisição segue sem autenticação,
 * e o Spring Security responde 401 UNAUTHORIZED nas rotas protegidas.
 */
@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

	private static final String BEARER = "Bearer ";

	private final JwtService jwtService;
	private final UserRepository users;

	public JwtAuthenticationFilter(JwtService jwtService, UserRepository users) {
		this.jwtService = jwtService;
		this.users = users;
	}

	@Override
	protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
			throws ServletException, IOException {
		String header = request.getHeader(HttpHeaders.AUTHORIZATION);
		if (header != null && header.startsWith(BEARER)) {
			jwtService.parseUserId(header.substring(BEARER.length()).trim())
					.flatMap(users::findById)
					.filter(user -> user.isActive())
					.ifPresent(user -> {
						CurrentUser principal = new CurrentUser(user.getId(), user.getRole());
						var authorities = List.of(new SimpleGrantedAuthority("ROLE_" + user.getRole().name()));
						var authentication = new UsernamePasswordAuthenticationToken(principal, null, authorities);
						SecurityContextHolder.getContext().setAuthentication(authentication);
					});
		}
		chain.doFilter(request, response);
	}
}
