package uz.hosil.bozor.notification.internal;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Clock;
import java.time.Duration;
import java.time.ZoneOffset;
import java.util.Base64;
import java.util.HexFormat;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.identity.People;

/** Knows which Telegram chat belongs to whom. */
@Service
@Transactional
class TelegramLinks {

    private static final Duration INVITE_WORKS_FOR = Duration.ofMinutes(15);

    private final JdbcClient db;
    private final People people;
    private final Wording wording;
    private final Clock clock;
    private final SecureRandom random = new SecureRandom();

    TelegramLinks(JdbcClient db, People people, Wording wording, Clock clock) {
        this.db = db;
        this.people = people;
        this.wording = wording;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public boolean isConnected(UUID userId) {
        return db.sql("SELECT count(*) FROM telegram_link WHERE user_id = :user").param("user", userId)
                .query(Integer.class).single() > 0;
    }

    /** A code for the bot's address. A new one replaces the one before. */
    public String invite(UUID userId) {
        byte[] bytes = new byte[24];
        random.nextBytes(bytes);
        String code = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        db.sql("""
                INSERT INTO telegram_invite (user_id, code_hash, expires_at) VALUES (:user, :hash, :until)
                ON CONFLICT (user_id) DO UPDATE SET code_hash = excluded.code_hash, expires_at = excluded.expires_at
                """).param("user", userId).param("hash", hash(code))
                .param("until", clock.instant().plus(INVITE_WORKS_FOR).atOffset(ZoneOffset.UTC)).update();
        return code;
    }

    /** Also forgets messages that were not sent yet. */
    public void disconnect(UUID userId) {
        db.sql("DELETE FROM telegram_message WHERE user_id = :user").param("user", userId).update();
        db.sql("DELETE FROM telegram_invite WHERE user_id = :user").param("user", userId).update();
        db.sql("DELETE FROM telegram_link WHERE user_id = :user").param("user", userId).update();
    }

    /** What the bot answers to something a person wrote. */
    public String answer(TelegramBot.Heard heard) {
        String[] words = heard.text().strip().split("\\s+", 2);
        List<UUID> owners = db.sql("SELECT user_id FROM telegram_link WHERE chat_id = :chat ORDER BY linked_at DESC")
                .param("chat", heard.chatId()).query(UUID.class).list();
        String language = owners.isEmpty() ? heard.language() : people.language(owners.getFirst());
        if (words[0].equals("/stop")) {
            owners.forEach(this::disconnect);
            return wording.in(language, "bot.stopped");
        }
        if (words[0].equals("/start") && words.length == 2) {
            UUID userId = db.sql("""
                    DELETE FROM telegram_invite WHERE code_hash = :hash AND expires_at > :now RETURNING user_id
                    """).param("hash", hash(words[1])).param("now", clock.instant().atOffset(ZoneOffset.UTC))
                    .query(UUID.class).optional().orElse(null);
            if (userId != null) {
                db.sql("""
                        INSERT INTO telegram_link (user_id, chat_id, linked_at) VALUES (:user, :chat, :now)
                        ON CONFLICT (user_id) DO UPDATE SET chat_id = excluded.chat_id, linked_at = excluded.linked_at
                        """).param("user", userId).param("chat", heard.chatId())
                        .param("now", clock.instant().atOffset(ZoneOffset.UTC)).update();
                return wording.in(people.language(userId), "bot.connected");
            }
            // People often press Start twice.
            return wording.in(language, owners.isEmpty() ? "bot.link_expired" : "bot.already_connected");
        }
        return wording.in(language, owners.isEmpty() ? "bot.how_to_connect" : "bot.already_connected");
    }

    /** The code is long and random, so a plain hash is enough. */
    private static String hash(String code) {
        try {
            return HexFormat.of().formatHex(
                    MessageDigest.getInstance("SHA-256").digest(code.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException impossible) {
            throw new IllegalStateException(impossible);
        }
    }
}
