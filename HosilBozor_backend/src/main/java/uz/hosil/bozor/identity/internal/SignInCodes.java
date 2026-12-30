package uz.hosil.bozor.identity.internal;

import java.security.SecureRandom;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.identity.SmsSender;
import uz.hosil.bozor.shared.ApiException;

/** Creates and checks the six-digit codes sent by SMS. Only the newest code for a phone works. */
@Component
class SignInCodes {

    private record StoredCode(UUID id, String codeHash, int attempts, Instant expiresAt) {
    }

    private final JdbcClient db;
    private final Hashes hashes;
    private final SmsSender sms;
    private final AuthProperties properties;
    private final Clock clock;
    private final SecureRandom random = new SecureRandom();

    SignInCodes(JdbcClient db, Hashes hashes, SmsSender sms, AuthProperties properties, Clock clock) {
        this.db = db;
        this.hashes = hashes;
        this.sms = sms;
        this.properties = properties;
        this.clock = clock;
    }

    @Transactional
    void send(String phone, String address) {
        // One request at a time per address and per phone, so parallel requests cannot pass the limits.
        lock("address:" + address);
        lock("phone:" + phone);
        Instant now = clock.instant();
        if (countSince("phone", phone, now.minus(properties.codeResendAfter())) > 0) {
            throw tooMany("code_requested_too_soon");
        }
        Instant hourAgo = now.minus(Duration.ofHours(1));
        if (countSince("phone", phone, hourAgo) >= properties.codesPerPhonePerHour()
                || countSince("request_address", address, hourAgo) >= properties.codesPerAddressPerHour()) {
            throw tooMany("too_many_codes");
        }

        String code = "%06d".formatted(random.nextInt(1_000_000));
        db.sql("""
                INSERT INTO sign_in_code (id, phone, code_hash, request_address, created_at, expires_at)
                VALUES (:id, :phone, :hash, :address, :now, :expires)
                """)
                .param("id", UUID.randomUUID())
                .param("phone", phone)
                .param("hash", hashes.signInCode(phone, code))
                .param("address", address)
                .param("now", now.atOffset(ZoneOffset.UTC))
                .param("expires", now.plus(properties.codeTtl()).atOffset(ZoneOffset.UTC))
                .update();
        sms.send(phone, "Hosil Bozor: " + code);
    }

    /** Must run in a transaction that keeps its changes when this throws, so wrong attempts are counted. */
    void use(String phone, String code) {
        Instant now = clock.instant();
        StoredCode stored = newest(phone)
                .filter(found -> found.expiresAt().isAfter(now))
                .orElseThrow(() -> ApiException.invalid("invalid_code"));
        if (stored.attempts() >= properties.codeMaxAttempts()) {
            throw tooMany("too_many_attempts");
        }
        if (!stored.codeHash().equals(hashes.signInCode(phone, code))) {
            db.sql("UPDATE sign_in_code SET attempts = attempts + 1 WHERE id = :id")
                    .param("id", stored.id()).update();
            throw ApiException.invalid("invalid_code");
        }
        db.sql("UPDATE sign_in_code SET used_at = :now WHERE id = :id")
                .param("now", now.atOffset(ZoneOffset.UTC)).param("id", stored.id()).update();
    }

    private Optional<StoredCode> newest(String phone) {
        lock("phone:" + phone);
        return db.sql("""
                SELECT id, code_hash, attempts, expires_at, used_at IS NOT NULL AS used
                FROM sign_in_code WHERE phone = :phone ORDER BY created_at DESC LIMIT 1
                """)
                .param("phone", phone)
                .query((row, index) -> row.getBoolean("used") ? Optional.<StoredCode>empty()
                        : Optional.of(new StoredCode(row.getObject("id", UUID.class), row.getString("code_hash"),
                                row.getInt("attempts"), row.getTimestamp("expires_at").toInstant())))
                .optional().flatMap(found -> found);
    }

    private long countSince(String column, String value, Instant since) {
        return db.sql("SELECT count(*) FROM sign_in_code WHERE " + column + " = :value AND created_at > :since")
                .param("value", value).param("since", since.atOffset(ZoneOffset.UTC))
                .query(Long.class).single();
    }

    private void lock(String name) {
        db.sql("SELECT pg_advisory_xact_lock(hashtextextended(:name, 0))").param("name", name)
                .query((row, index) -> true).list();
    }

    private static ApiException tooMany(String code) {
        return new ApiException(HttpStatus.TOO_MANY_REQUESTS, code);
    }
}
