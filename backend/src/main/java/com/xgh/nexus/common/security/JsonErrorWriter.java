package com.xgh.nexus.common.security;

import java.io.IOException;

import org.springframework.http.MediaType;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.stereotype.Component;

import com.xgh.nexus.common.error.ErrorCode;
import com.xgh.nexus.common.error.ErrorResponse;

import jakarta.servlet.http.HttpServletResponse;
import tools.jackson.databind.json.JsonMapper;

/**
 * 401 e 403 barrados no filtro do Spring Security (antes de chegar a um controller),
 * escritos no mesmo formato de erro da API.
 */
@Component
public class JsonErrorWriter {

	private final JsonMapper jsonMapper;

	public JsonErrorWriter(JsonMapper jsonMapper) {
		this.jsonMapper = jsonMapper;
	}

	public AuthenticationEntryPoint unauthorized() {
		return (request, response, ex) -> write(response, ErrorCode.UNAUTHORIZED);
	}

	public AccessDeniedHandler forbidden() {
		return (request, response, ex) -> write(response, ErrorCode.FORBIDDEN);
	}

	private void write(HttpServletResponse response, ErrorCode code) throws IOException {
		response.setStatus(code.status().value());
		response.setContentType(MediaType.APPLICATION_JSON_VALUE);
		response.setCharacterEncoding("UTF-8");
		jsonMapper.writeValue(response.getOutputStream(), ErrorResponse.of(code));
	}
}
