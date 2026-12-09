package com.xgh.nexus.common.config;

import java.util.List;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import org.springframework.web.method.HandlerTypePredicate;
import org.springframework.web.servlet.config.annotation.PathMatchConfigurer;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Todo @RestController do pacote com.xgh.nexus ganha o prefixo /api/v1: o controller mapeia só
 * "/people", "/paths" etc. O Swagger fica fora do prefixo, em /swagger-ui.html.
 */
@Configuration
public class WebConfig implements WebMvcConfigurer {

	public static final String API_PREFIX = "/api/v1";

	@Override
	public void configurePathMatch(PathMatchConfigurer configurer) {
		configurer.addPathPrefix(API_PREFIX,
				HandlerTypePredicate.forBasePackage("com.xgh.nexus").and(HandlerTypePredicate.forAnnotation(RestController.class)));
	}

	/** CORS para o app Flutter web (lido pelo Spring Security via .cors()). */
	@Bean
	CorsConfigurationSource corsConfigurationSource(@Value("${nexus.cors-origins}") List<String> origins) {
		CorsConfiguration cors = new CorsConfiguration();
		cors.setAllowedOrigins(origins);
		cors.setAllowedMethods(List.of("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
		cors.setAllowedHeaders(List.of("Authorization", "Content-Type"));
		UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
		source.registerCorsConfiguration(API_PREFIX + "/**", cors);
		return source;
	}
}
