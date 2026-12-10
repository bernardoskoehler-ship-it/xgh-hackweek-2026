package com.xgh.nexus.people;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

import com.xgh.nexus.org.Position;
import com.xgh.nexus.org.Team;
import com.xgh.nexus.org.Unit;

class UserTest {

	static User named(String name) {
		return new User(name, "x@empresa.com", "hash", Role.COLABORADOR, new Position("Dev"), new Unit("Blumenau"),
				LocalDate.of(2026, 1, 1));
	}

	static Team team(long id, String name) {
		Team team = new Team(name);
		ReflectionTestUtils.setField(team, "id", id);
		return team;
	}

	@Test
	void initialsUseFirstAndLastName() {
		assertThat(named("Ana Souza").initials()).isEqualTo("AS");
		assertThat(named("Fernando Robson Romero Rosado Viana da Costa").initials()).isEqualTo("FC");
		assertThat(named("  júlia   alves ").initials()).isEqualTo("JA");
		assertThat(named("Marcos").initials()).isEqualTo("M");
	}

	@Test
	void teamsComeOrderedById() {
		User user = named("Ana Souza");
		user.getTeams().add(team(2, "Pessoas"));
		user.getTeams().add(team(1, "Produto"));

		assertThat(user.teamsById()).extracting(Team::getName).containsExactly("Produto", "Pessoas");
	}
}
