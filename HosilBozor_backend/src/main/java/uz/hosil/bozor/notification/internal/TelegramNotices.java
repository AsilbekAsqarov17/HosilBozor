package uz.hosil.bozor.notification.internal;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import uz.hosil.bozor.identity.People;
import uz.hosil.bozor.notification.Notices;

/** Keeps messages in the database until Telegram has them, so that an outage delays them but loses nothing. */
@Service
class TelegramNotices implements Notices {

    private record Waiting(long id, UUID userId, String text, int tries, Instant createdAt, Long chatId) {
    }

    private static final Logger log = LoggerFactory.getLogger(TelegramNotices.class);
    private static final int AT_ONCE = 50;
    private static final Duration LONGEST_WAIT = Duration.ofMinutes(15);
    /** Older news about an order only confuses. */
    private static final Duration WORTH_SENDING = Duration.ofHours(24);

    private final JdbcClient db;
    private final TransactionTemplate transaction;
    private final TelegramBot bot;
    private final TelegramLinks links;
    private final People people;
    private final Wording wording;
    private final Clock clock;

    TelegramNotices(JdbcClient db, TransactionTemplate transaction, TelegramBot bot, TelegramLinks links,
                    People people, Wording wording, Clock clock) {
        this.db = db;
        this.transaction = transaction;
        this.bot = bot;
        this.links = links;
        this.people = people;
        this.wording = wording;
        this.clock = clock;
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public void tell(UUID personId, String message, String... details) {
        if (!bot.enabled() || !links.isConnected(personId)) {
            return;
        }
        db.sql("""
                INSERT INTO telegram_message (user_id, text, next_try_at, created_at) VALUES (:user, :text, :now, :now)
                """).param("user", personId).param("text", wording.in(people.language(personId), message, details))
                .param("now", clock.instant().atOffset(ZoneOffset.UTC)).update();
    }

    @Scheduled(fixedDelayString = "${hosil.bot.send-every}")
    void sendWaiting() {
        if (!bot.enabled()) {
            return;
        }
        for (int i = 0; i < AT_ONCE; i++) {
            if (!Boolean.TRUE.equals(transaction.execute(state -> sendOne()))) {
                return;
            }
        }
    }

    /** False when nothing is due. The row stays locked while it is sent, so two servers never send the same one. */
    private boolean sendOne() {
        Instant now = clock.instant();
        Waiting next = db.sql("""
                SELECT m.id, m.user_id, m.text, m.tries, m.created_at, l.chat_id
                FROM telegram_message m LEFT JOIN telegram_link l ON l.user_id = m.user_id
                WHERE m.next_try_at <= :now ORDER BY m.id LIMIT 1 FOR UPDATE OF m SKIP LOCKED
                """).param("now", now.atOffset(ZoneOffset.UTC)).query((row, index) -> new Waiting(row.getLong("id"),
                        row.getObject("user_id", UUID.class), row.getString("text"), row.getInt("tries"),
                        row.getTimestamp("created_at").toInstant(), row.getObject("chat_id", Long.class)))
                .optional().orElse(null);
        if (next == null) {
            return false;
        }
        if (next.chatId() == null || next.createdAt().plus(WORTH_SENDING).isBefore(now)) {
            delete(next);
            return true;
        }
        try {
            bot.send(next.chatId(), next.text());
            delete(next);
        } catch (BotProblem problem) {
            if (problem.chatIsClosed()) {
                links.disconnect(next.userId());
            } else {
                log.warn("Could not send a Telegram message, will try again: {}", problem.getMessage());
                tryAgain(next, problem.waitFor(), now);
            }
        }
        return true;
    }

    private void tryAgain(Waiting message, Duration asked, Instant now) {
        Duration wait = Duration.ofSeconds(5L << Math.min(message.tries(), 10));
        if (wait.compareTo(LONGEST_WAIT) > 0) {
            wait = LONGEST_WAIT;
        }
        if (asked != null && asked.compareTo(wait) > 0) {
            wait = asked;
        }
        db.sql("UPDATE telegram_message SET tries = tries + 1, next_try_at = :next WHERE id = :id")
                .param("next", now.plus(wait).atOffset(ZoneOffset.UTC)).param("id", message.id()).update();
    }

    private void delete(Waiting message) {
        db.sql("DELETE FROM telegram_message WHERE id = :id").param("id", message.id()).update();
    }
}
