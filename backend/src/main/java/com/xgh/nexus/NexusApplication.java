package com.xgh.nexus;

import java.util.TimeZone;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class NexusApplication {

	/** Fuso da aplicação (docs/api/README.md): datas e "hoje" sempre no horário de Brasília. */
	public static final String TIME_ZONE = "America/Sao_Paulo";

	static {
		TimeZone.setDefault(TimeZone.getTimeZone(TIME_ZONE));
	}

	public static void main(String[] args) {
		SpringApplication.run(NexusApplication.class, args);
	}

}
