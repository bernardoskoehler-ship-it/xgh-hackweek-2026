package com.xgh.nexus.common.error;

import org.springframework.http.HttpStatus;

/** Códigos de erro do contrato (docs/api/README.md), com o status HTTP e a mensagem padrão. */
public enum ErrorCode {

	VALIDATION_ERROR(HttpStatus.UNPROCESSABLE_CONTENT, "Verifique os campos informados."),
	INVALID_CREDENTIALS(HttpStatus.UNAUTHORIZED, "E-mail ou senha incorretos."),
	UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "Sessão expirada. Entre novamente."),
	FORBIDDEN(HttpStatus.FORBIDDEN, "Você não tem permissão para esta ação."),
	NOT_FOUND(HttpStatus.NOT_FOUND, "Não encontrado."),
	EMAIL_ALREADY_EXISTS(HttpStatus.CONFLICT, "Já existe uma pessoa com este e-mail."),
	HIERARCHY_CYCLE(HttpStatus.CONFLICT, "Esse gestor criaria um ciclo na hierarquia."),
	MOOD_ALREADY_REGISTERED(HttpStatus.CONFLICT, "Você já registrou seu humor hoje."),
	ALREADY_ENROLLED(HttpStatus.CONFLICT, "Você já está nesta trilha."),
	MODULES_PENDING(HttpStatus.CONFLICT, "Conclua todos os módulos antes do quiz."),
	/** Fora do contrato: erro não previsto. Nunca expõe detalhes internos. */
	INTERNAL_ERROR(HttpStatus.INTERNAL_SERVER_ERROR, "Erro inesperado. Tente novamente.");

	private final HttpStatus status;
	private final String defaultMessage;

	ErrorCode(HttpStatus status, String defaultMessage) {
		this.status = status;
		this.defaultMessage = defaultMessage;
	}

	public HttpStatus status() {
		return status;
	}

	public String defaultMessage() {
		return defaultMessage;
	}
}
