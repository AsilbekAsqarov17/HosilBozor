package uz.hosil.bozor.identity.internal;

import java.security.SecureRandom;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Base64;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.shared.ApiException;

/**
 * A short access token plus a refresh token that is replaced each time it is used.
 * If an old refresh token appears again later, it may be stolen, so the whole session ends.
 */
@Component
class Sessions {

    record Tokens(String accessToken, long expiresInSeconds, String refreshToken) {
    }

    private final JdbcClient db;
    private final AppUserRepository users;
    private final Hashes hashes;
    private final JwtEncoder jwtEncoder;
    private final AuthProperties properties;
    private final Clock clock;
    private final SecureRandom random = new SecureRandom();

    Sessions(JdbcClient db, AppUserRepository users, Hashes hashes, JwtEncoder jwtEncoder,
             AuthProperties properties, Clock clock) {
        this.db = db;
        this.users = users;
        this.hashes = hashes;
        this.jwtEncoder = jwtEncoder;
        this.properties = properties;
        this.clock = clock;
    }

    Tokens start(AppUser user) {
        return issue(user, UUID.randomUUID());
    }

    @Transactional(noRollbackFor = ApiException.class)
    Tokens refresh(String token) {
        Instant now = clock.instant();
        RefreshToken stored = find(token);
        if (stored == null || stored.revokedAt() != null || !stored.expiresAt().isAfter(now)) {
            throw expired();
        }
        // On a weak connection the app may never see the new tokens and ask again, so a quick repeat is allowed.
        if (stored.usedAt() != null && stored.usedAt().plus(properties.refreshRetryWindow()).isBefore(now)) {
            end(stored.sessionId());
            throw expired();
        }
        AppUser user = users.findById(stored.userId()).filter(AppUser::active).orElseThrow(Sessions::expired);
        db.sql("UPDATE refresh_token SET used_at = coalesce(used_at, :now) WHERE id = :id")
                .param("now", now.atOffset(ZoneOffset.UTC)).param("id", stored.id()).update();
        return issue(user, stored.sessionId());
    }

    @Transactional
    void end(String token) {
        RefreshToken stored = find(token);
        if (stored != null) {
            end(stored.sessionId());
        }
    }

    private void end(UUID sessionId) {
        db.sql("UPDATE refresh_token SET revoked_at = :now WHERE session_id = :session AND revoked_at IS NULL")
                .param("now", clock.instant().atOffset(ZoneOffset.UTC)).param("session", sessionId).update();
    }

    /** Locks the session's rows, so refreshing and signing out cannot overlap. */
    private RefreshToken find(String token) {
        String hash = hashes.refreshToken(token);
        db.sql("""
                SELECT id FROM refresh_token
                WHERE session_id = (SELECT session_id FROM refresh_token WHERE token_hash = :hash)
                ORDER BY id FOR UPDATE
                """).param("hash", hash).query(UUID.class).list();
        return db.sql("SELECT * FROM refresh_token WHERE token_hash = :hash")
                .param("hash", hash).query(Sessions::read).optional().orElse(null);
    }

    private Tokens issue(AppUser user, UUID sessionId) {
        Instant now = clock.instant();
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        String refreshToken = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        db.sql("""
                INSERT INTO refresh_token (id, user_id, session_id, token_hash, created_at, expires_at)
                VALUES (:id, :user, :session, :hash, :now, :expires)
                """)
                .param("id", UUID.randomUUID())
                .param("user", user.getId())
                .param("session", sessionId)
                .param("hash", hashes.refreshToken(refreshToken))
                .param("now", now.atOffset(ZoneOffset.UTC))
                .param("expires", now.plus(properties.refreshTokenTtl()).atOffset(ZoneOffset.UTC))
                .update();

        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer(SecurityConfig.ISSUER)
                .subject(user.getId().toString())
                .issuedAt(now)
                .expiresAt(now.plus(properties.accessTokenTtl()))
                .claim("role", user.role().name())
                .build();
        String accessToken = jwtEncoder.encode(JwtEncoderParameters.from(
                JwsHeader.with(MacAlgorithm.HS256).build(), claims)).getTokenValue();
        return new Tokens(accessToken, properties.accessTokenTtl().toSeconds(), refreshToken);
    }

    private static RefreshToken read(ResultSet row, int index) throws SQLException {
        return new RefreshToken(row.getObject("id", UUID.class), row.getObject("user_id", UUID.class),
                row.getObject("session_id", UUID.class), row.getTimestamp("expires_at").toInstant(),
                instant(row.getTimestamp("used_at")), instant(row.getTimestamp("revoked_at")));
    }

    private static Instant instant(Timestamp value) {
        return value == null ? null : value.toInstant();
    }

    private static ApiException expired() {
        return new ApiException(HttpStatus.UNAUTHORIZED, "session_expired");
    }
}
