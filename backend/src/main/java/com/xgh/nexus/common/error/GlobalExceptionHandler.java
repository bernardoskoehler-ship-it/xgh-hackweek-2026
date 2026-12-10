package com.xgh.nexus.common.error;

import java.util.LinkedHashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

/** Converte qualquer erro no formato {code, message, fields} do contrato. */
@RestControllerAdvice
public class GlobalExceptionHandler {

	private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

	@ExceptionHandler(ApiException.class)
	ResponseEntity<ErrorResponse> handleApi(ApiException ex) {
		return ResponseEntity.status(ex.code().status()).body(ex.toResponse());
	}

	/** {@code @Valid} no corpo: 422 com a mensagem de cada campo. */
	@ExceptionHandler(MethodArgumentNotValidException.class)
	ResponseEntity<ErrorResponse> handleInvalidBody(MethodArgumentNotValidException ex) {
		// Um campo pode quebrar mais de uma regra (título vazio: @NotBlank e @Size). O validador não garante a
		// ordem, então "obrigatório" vence, para a mensagem ser sempre a mesma.
		Map<String, String> fields = new LinkedHashMap<>();
		for (FieldError error : ex.getBindingResult().getFieldErrors()) {
			if (isRequiredRule(error)) {
				fields.put(error.getField(), error.getDefaultMessage());
			}
		}
		for (FieldError error : ex.getBindingResult().getFieldErrors()) {
			fields.putIfAbsent(error.getField(), error.getDefaultMessage());
		}
		ErrorCode code = ErrorCode.VALIDATION_ERROR;
		return ResponseEntity.status(code.status())
				.body(new ErrorResponse(code.name(), code.defaultMessage(), fields));
	}

	private static boolean isRequiredRule(FieldError error) {
		return "NotBlank".equals(error.getCode()) || "NotNull".equals(error.getCode());
	}

	/** JSON malformado ou tipo errado (ex.: texto onde vai número). */
	@ExceptionHandler({ HttpMessageNotReadableException.class, MethodArgumentTypeMismatchException.class })
	ResponseEntity<ErrorResponse> handleUnreadable(Exception ex) {
		return respond(ErrorCode.VALIDATION_ERROR);
	}

	/** {@code @PreAuthorize} negado dentro do controller. */
	@ExceptionHandler(AccessDeniedException.class)
	ResponseEntity<ErrorResponse> handleDenied(AccessDeniedException ex) {
		return respond(ErrorCode.FORBIDDEN);
	}

	@ExceptionHandler(Exception.class)
	ResponseEntity<ErrorResponse> handleOther(Exception ex) {
		// Erros do próprio Spring MVC (rota inexistente, método ou content-type errado) mantêm o status.
		if (ex instanceof org.springframework.web.ErrorResponse springError) {
			int status = springError.getStatusCode().value();
			ErrorCode code = switch (status) {
				case 404 -> ErrorCode.NOT_FOUND;
				case 401 -> ErrorCode.UNAUTHORIZED;
				case 403 -> ErrorCode.FORBIDDEN;
				default -> status < 500 ? ErrorCode.VALIDATION_ERROR : ErrorCode.INTERNAL_ERROR;
			};
			return ResponseEntity.status(status).body(ErrorResponse.of(code));
		}
		log.error("Erro não tratado", ex);
		return respond(ErrorCode.INTERNAL_ERROR);
	}

	private static ResponseEntity<ErrorResponse> respond(ErrorCode code) {
		return ResponseEntity.status(code.status()).body(ErrorResponse.of(code));
	}
}
