package uz.hosil.bozor.identity.internal;

import java.nio.charset.StandardCharsets;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("hosil.auth")
record AuthProperties(
        String secret,
        Duration accessTokenTtl,
        Duration refreshTokenTtl,
        Duration refreshRetryWindow,
        Duration codeTtl,
        int codeMaxAttempts,
        Duration codeResendAfter,
        int codesPerPhonePerHour,
        int codesPerAddressPerHour) {

    AuthProperties {
        if (secret == null || secret.getBytes(StandardCharsets.UTF_8).length < 32) {
            throw new IllegalArgumentException("HOSIL_AUTH_SECRET must be at least 32 bytes long");
        }
    }
}
