package uz.hosil.bozor.shared;

import org.springframework.http.HttpStatus;

/** An expected problem. The code is also the key of its message in messages.properties. */
public class ApiException extends RuntimeException {

    private final HttpStatus status;
    private final String code;

    public ApiException(HttpStatus status, String code) {
        super(code);
        this.status = status;
        this.code = code;
    }

    public static ApiException notFound() {
        return new ApiException(HttpStatus.NOT_FOUND, "not_found");
    }

    public static ApiException invalid(String code) {
        return new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, code);
    }

    public HttpStatus status() {
        return status;
    }

    public String code() {
        return code;
    }
}
