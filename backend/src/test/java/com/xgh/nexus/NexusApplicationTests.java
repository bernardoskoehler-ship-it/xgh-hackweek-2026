package com.xgh.nexus;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import java.util.TimeZone;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

/** A aplicação sobe com o MySQL 8.4 e o Flyway aplica o esquema. */
@Import(TestcontainersConfiguration.class)
@SpringBootTest
class NexusApplicationTests {

	@Autowired
	JdbcTemplate jdbc;

	@Test
	void flywayCreatesTheWholeSchema() {
		List<String> tables = jdbc.queryForList(
				"SELECT table_name FROM information_schema.tables WHERE table_schema = DATABASE()", String.class);

		assertThat(tables).contains("flyway_schema_history", "users", "assignments", "suggestions");
		assertThat(tables).hasSize(22); // 21 tabelas do V1 + histórico do Flyway
	}

	@Test
	void runsOnBrasiliaTime() {
		assertThat(TimeZone.getDefault().getID()).isEqualTo(NexusApplication.TIME_ZONE);
	}

}
