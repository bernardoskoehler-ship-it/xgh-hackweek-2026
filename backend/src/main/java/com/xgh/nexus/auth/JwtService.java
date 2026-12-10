package com.xgh.nexus.auth;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;
import java.util.Optional;

import javax.crypto.SecretKey;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.xgh.nexus.people.User;

import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

/**
 * JWT HS256 (docs/api/README.md, "Autenticação"): sub = id do usuário (texto), role = perfil, iat e exp.
 * Sem refresh token: expirou, o app volta para o login.
 */
@Service
public class JwtService {

	static final int MIN_SECRET_LENGTH = 32;

	private final SecretKey key;
	private final Duration expiration;
	private final Clock clock;

	@Autowired
	public JwtService(@Value("${nexus.jwt-secret}") String secret,
			@Value("${nexus.jwt-expiration-minutes}") long expirationMinutes) {
		this(secret, Duration.ofMinutes(expirationMinutes), Clock.systemUTC());
	}

	JwtService(String secret, Duration expiration, Clock clock) {
		if (secret == null || secret.length() < MIN_SECRET_LENGTH) {
			throw new IllegalStateException(
					"JWT_SECRET precisa ter pelo menos " + MIN_SECRET_LENGTH + " caracteres.");
		}
		this.key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
		this.expiration = expiration;
		this.clock = clock;
	}

	public String issue(User user) {
		Instant now = clock.instant();
		return Jwts.builder()
				.subject(String.valueOf(user.getId()))
				.claim("role", user.getRole().name())
				.issuedAt(Date.from(now))
				.expiration(Date.from(now.plus(expiration)))
				.signWith(key, Jwts.SIG.HS256)
				.compact();
	}

	/** Em segundos, para o campo {@code expiresIn} do login. */
	public long expiresInSeconds() {
		return expiration.toSeconds();
	}

	/** Id do usuário se o token for válido e não tiver expirado; vazio em qualquer outro caso. */
	public Optional<Long> parseUserId(String token) {
		try {
			String subject = Jwts.parser()
					.verifyWith(key)
					.clock(() -> Date.from(clock.instant()))
					.build()
					.parseSignedClaims(token)
					.getPayload()
					.getSubject();
			return Optional.of(Long.valueOf(subject));
		}
		catch (JwtException | IllegalArgumentException ex) {
			return Optional.empty();
		}
	}
}
