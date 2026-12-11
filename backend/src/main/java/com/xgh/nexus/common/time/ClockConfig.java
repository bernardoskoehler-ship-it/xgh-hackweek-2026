package com.xgh.nexus.common.time;

import java.time.Clock;
import java.time.OffsetDateTime;
import java.time.ZoneId;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.util.StringUtils;

import com.xgh.nexus.NexusApplication;

/**
 * "Hoje" da aplicação, sempre no fuso de Brasília. Os services pedem o {@link Clock} em vez de chamar
 * {@code LocalDate.now()}, para os testes poderem fixar a data (nexus.clock.fixed).
 */
@Configuration
public class ClockConfig {

	public static final ZoneId ZONE = ZoneId.of(NexusApplication.TIME_ZONE);

	@Bean
	Clock clock(@Value("${nexus.clock.fixed:}") String fixed) {
		if (StringUtils.hasText(fixed)) {
			return Clock.fixed(OffsetDateTime.parse(fixed).toInstant(), ZONE);
		}
		return Clock.system(ZONE);
	}
}
