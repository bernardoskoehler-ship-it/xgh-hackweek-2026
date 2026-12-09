package com.xgh.nexus.common.error;

import java.util.Map;

import com.fasterxml.jackson.annotation.JsonInclude;

/**
 * Formato único de erro da API (docs/api/README.md, seção "Erros").
 * {@code fields} só aparece em erros de validação.
 */
public record ErrorResponse(
		String code,
		String message,
		@JsonInclude(JsonInclude.Include.NON_EMPTY) Map<String, String> fields) {

	public static ErrorResponse of(ErrorCode code) {
		return new ErrorResponse(code.name(), code.defaultMessage(), null);
	}

	public static ErrorResponse of(ErrorCode code, String message) {
		return new ErrorResponse(code.name(), message, null);
	}
}
