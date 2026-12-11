package com.xgh.nexus.people;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {

	/** A coluna usa collation sem diferenciar maiúsculas, mas o e-mail já chega em minúsculas. */
	Optional<User> findByEmail(String email);
}
