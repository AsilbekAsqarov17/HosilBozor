package uz.hosil.bozor.identity.internal;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.util.HexFormat;
import javax.crypto.Mac;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.stereotype.Component;

/** Keyed hashes, so a copied database does not reveal codes or tokens. Each purpose has its own key. */
@Component
class Hashes {

    private static final String ALGORITHM = "HmacSHA256";

    private final byte[] secret;

    Hashes(AuthProperties properties) {
        this.secret = properties.secret().getBytes(StandardCharsets.UTF_8);
    }

    SecretKey accessTokenKey() {
        return keyFor("access-token");
    }

    String signInCode(String phone, String code) {
        return HexFormat.of().formatHex(hmac(keyFor("sign-in-code"), phone + ":" + code));
    }

    String refreshToken(String token) {
        return HexFormat.of().formatHex(hmac(keyFor("refresh-token"), token));
    }

    private SecretKey keyFor(String purpose) {
        return new SecretKeySpec(hmac(new SecretKeySpec(secret, ALGORITHM), purpose), ALGORITHM);
    }

    private static byte[] hmac(SecretKey key, String value) {
        try {
            Mac mac = Mac.getInstance(ALGORITHM);
            mac.init(key);
            return mac.doFinal(value.getBytes(StandardCharsets.UTF_8));
        } catch (GeneralSecurityException impossible) {
            throw new IllegalStateException(impossible);
        }
    }
}
