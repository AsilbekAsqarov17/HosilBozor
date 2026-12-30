package uz.hosil.bozor.identity.internal;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
class AuthController {

    record CodeRequest(@NotBlank @Size(max = 30) String phone) {
    }

    record SignInRequest(@NotBlank @Size(max = 30) String phone, @NotNull @Pattern(regexp = "[0-9]{6}") String code) {
    }

    record TokenRequest(@NotBlank @Size(max = 200) String refreshToken) {
    }

    private final AuthService auth;
    private final Sessions sessions;

    AuthController(AuthService auth, Sessions sessions) {
        this.auth = auth;
        this.sessions = sessions;
    }

    @PostMapping("/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    void requestCode(@Valid @RequestBody CodeRequest body, HttpServletRequest request) {
        auth.requestCode(body.phone(), request.getRemoteAddr());
    }

    @PostMapping("/otp/verify")
    Sessions.Tokens signIn(@Valid @RequestBody SignInRequest body) {
        return auth.signIn(body.phone(), body.code());
    }

    @PostMapping("/token/refresh")
    Sessions.Tokens refresh(@Valid @RequestBody TokenRequest body) {
        return sessions.refresh(body.refreshToken());
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void signOut(@Valid @RequestBody TokenRequest body) {
        sessions.end(body.refreshToken());
    }
}
