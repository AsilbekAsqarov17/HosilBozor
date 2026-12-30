package uz.hosil.bozor.shared;

import org.springframework.http.HttpStatus;

/** An expected problem. The code is also the key of its message in messages.properties. */
public class ApiException extends RuntimeException {

    private final HttpStatus status;
    private final String code;
    private final transient Object[] details;

    /** Details fill the {0}, {1} places in the message. */
    public ApiException(HttpStatus status, String code, Object... details) {
        super(code);
        this.status = status;
        this.code = code;
        this.details = details;
    }

    public static ApiException notFound() {
        return new ApiException(HttpStatus.NOT_FOUND, "not_found");
    }

    public static ApiException invalid(String code, Object... details) {
        return new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, code, details);
    }

    public HttpStatus status() {
        return status;
    }

    public String code() {
        return code;
    }

    Object[] details() {
        return details;
    }
}
