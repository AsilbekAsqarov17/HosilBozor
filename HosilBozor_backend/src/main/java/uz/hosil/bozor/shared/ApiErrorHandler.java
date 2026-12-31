package uz.hosil.bozor.shared;

import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.OptimisticLockingFailureException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpStatusCode;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.servlet.mvc.method.annotation.ResponseEntityExceptionHandler;

@RestControllerAdvice
class ApiErrorHandler extends ResponseEntityExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(ApiErrorHandler.class);

    private final ApiErrors errors;

    ApiErrorHandler(ApiErrors errors) {
        this.errors = errors;
    }

    @ExceptionHandler
    ResponseEntity<ApiError> expected(ApiException problem, Locale locale) {
        return respond(problem.status(), problem.code(), locale, problem.details());
    }

    @ExceptionHandler
    ResponseEntity<ApiError> changedMeanwhile(OptimisticLockingFailureException problem, Locale locale) {
        return respond(HttpStatus.CONFLICT, "conflict", locale);
    }

    @ExceptionHandler
    ResponseEntity<ApiError> unexpected(Exception problem, Locale locale) throws Exception {
        if (problem instanceof AccessDeniedException) {
            throw problem; // Spring Security answers this one.
        }
        log.error("Unexpected error", problem);
        return respond(HttpStatus.INTERNAL_SERVER_ERROR, "internal_error", locale);
    }

    @Override
    protected ResponseEntity<Object> handleMethodArgumentNotValid(
            MethodArgumentNotValidException problem, HttpHeaders headers, HttpStatusCode status, WebRequest request) {
        Locale locale = request.getLocale();
        Map<String, String> fields = new TreeMap<>();
        problem.getFieldErrors().forEach(error ->
                fields.putIfAbsent(error.getField(), errors.message(fieldMessage(error.getCode()), locale)));
        return ResponseEntity.unprocessableContent().body(errors.create("validation_failed", fields, locale));
    }

    @Override
    protected ResponseEntity<Object> handleExceptionInternal(
            Exception problem, Object body, HttpHeaders headers, HttpStatusCode status, WebRequest request) {
        String code = switch (status.value()) {
            case 404 -> "not_found";
            case 413 -> "photo_too_large"; // Photos are the only files people send.
            default -> status.is4xxClientError() ? "bad_request" : "internal_error";
        };
        if (status.is5xxServerError()) {
            log.error("Unexpected error", problem);
        }
        return ResponseEntity.status(status).headers(headers)
                .body(errors.create(code, Map.of(), request.getLocale()));
    }

    private ResponseEntity<ApiError> respond(HttpStatus status, String code, Locale locale, Object... details) {
        return ResponseEntity.status(status).body(errors.create(code, Map.of(), locale, details));
    }

    private static String fieldMessage(String constraint) {
        return switch (constraint == null ? "" : constraint) {
            case "NotNull", "NotBlank" -> "field.required";
            case "Size" -> "field.size";
            case "Positive", "PositiveOrZero", "Digits", "DecimalMin", "DecimalMax" -> "field.number";
            default -> "field.invalid";
        };
    }
}
