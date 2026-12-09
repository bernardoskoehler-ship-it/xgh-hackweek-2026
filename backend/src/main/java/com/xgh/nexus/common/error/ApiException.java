package com.xgh.nexus.common.error;

import java.util.Map;

/**
 * Erro de negócio lançado pelos services. O {@link GlobalExceptionHandler} transforma em
 * {@link ErrorResponse} com o status do {@link ErrorCode}.
 *
 * <pre>
 * throw new ApiException(ErrorCode.EMAIL_ALREADY_EXISTS);
 * throw ApiException.validation("managerId", "Gestor não encontrado ou inativo");
 * </pre>
 */
public class ApiException extends RuntimeException {

	private final ErrorCode code;
	private final Map<String, String> fields;

	public ApiException(ErrorCode code) {
		this(code, code.defaultMessage(), null);
	}

	public ApiException(ErrorCode code, String message) {
		this(code, message, null);
	}

	public ApiException(ErrorCode code, String message, Map<String, String> fields) {
		super(message);
		this.code = code;
		this.fields = fields;
	}

	/** 422 com a mensagem embaixo de um campo. */
	public static ApiException validation(String field, String fieldMessage) {
		return new ApiException(ErrorCode.VALIDATION_ERROR, ErrorCode.VALIDATION_ERROR.defaultMessage(),
				Map.of(field, fieldMessage));
	}

	public static ApiException notFound() {
		return new ApiException(ErrorCode.NOT_FOUND);
	}

	public static ApiException forbidden() {
		return new ApiException(ErrorCode.FORBIDDEN);
	}

	public ErrorCode code() {
		return code;
	}

	public Map<String, String> fields() {
		return fields;
	}

	public ErrorResponse toResponse() {
		return new ErrorResponse(code.name(), getMessage(), fields);
	}
}
