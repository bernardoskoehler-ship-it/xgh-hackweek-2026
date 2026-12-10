package com.xgh.nexus.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Base64;

import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import com.xgh.nexus.org.Position;
import com.xgh.nexus.org.Unit;
import com.xgh.nexus.people.Role;
import com.xgh.nexus.people.User;

class JwtServiceTest {

	static final String SECRET = "chave-de-teste-com-mais-de-32-caracteres-123";
	static final Instant NOW = Instant.parse("2026-12-09T23:00:00Z");

	static User ana() {
		User ana = new User("Ana Souza", "ana@empresa.com", "hash", Role.COLABORADOR, new Position("Dev"),
				new Unit("Blumenau"), LocalDate.of(2026, 12, 1));
		ReflectionTestUtils.setField(ana, "id", 1L);
		return ana;
	}

	static JwtService at(Instant instant) {
		return new JwtService(SECRET, Duration.ofHours(1), Clock.fixed(instant, ZoneOffset.UTC));
	}

	@Test
	void tokenCarriesUserIdAndRole() {
		String token = at(NOW).issue(ana());

		assertThat(at(NOW).parseUserId(token)).contains(1L);
		String payload = new String(Base64.getUrlDecoder().decode(token.split("\\.")[1]), StandardCharsets.UTF_8);
		assertThat(payload).contains("\"sub\":\"1\"", "\"role\":\"COLABORADOR\"", "\"iat\"", "\"exp\"");
		assertThat(at(NOW).expiresInSeconds()).isEqualTo(3600);
	}

	@Test
	void expiredTokenIsRejected() {
		String token = at(NOW).issue(ana());

		assertThat(at(NOW.plus(Duration.ofMinutes(59))).parseUserId(token)).contains(1L);
		assertThat(at(NOW.plus(Duration.ofMinutes(61))).parseUserId(token)).isEmpty();
	}

	@Test
	void tamperedOrForeignTokenIsRejected() {
		String token = at(NOW).issue(ana());
		String otherKey = new JwtService("outra-chave-com-mais-de-32-caracteres-xyz", Duration.ofHours(1),
				Clock.fixed(NOW, ZoneOffset.UTC)).issue(ana());

		assertThat(at(NOW).parseUserId(token + "x")).isEmpty();
		assertThat(at(NOW).parseUserId(otherKey)).isEmpty();
		assertThat(at(NOW).parseUserId("nao-e-um-token")).isEmpty();
	}

	@Test
	void refusesShortSecret() {
		assertThatThrownBy(() -> new JwtService("curta", Duration.ofHours(1), Clock.systemUTC()))
				.isInstanceOf(IllegalStateException.class)
				.hasMessageContaining("JWT_SECRET");
	}
}
