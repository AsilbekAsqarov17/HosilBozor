package uz.hosil.bozor.order.internal;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/** The history of each order. Events are added and never changed. */
@Component
class OrderEvents {

    record Event(String change, Side side, String reason, Instant at) {
    }

    private final JdbcClient db;
    private final Clock clock;

    OrderEvents(JdbcClient db, Clock clock) {
        this.db = db;
        this.clock = clock;
    }

    /** The person is empty when the system made the change. */
    void add(UUID orderId, String change, Side side, UUID personId, String reason) {
        db.sql("""
                INSERT INTO order_event (order_id, change, side, person_id, reason, created_at)
                VALUES (:order, :change, :side, :person, :reason, :now)
                """)
                .param("order", orderId).param("change", change).param("side", side.name())
                .param("person", personId).param("reason", reason)
                .param("now", clock.instant().atOffset(ZoneOffset.UTC)).update();
    }

    List<Event> of(UUID orderId) {
        return db.sql("SELECT change, side, reason, created_at FROM order_event WHERE order_id = :order ORDER BY id")
                .param("order", orderId)
                .query((row, index) -> new Event(row.getString("change"), Side.valueOf(row.getString("side")),
                        row.getString("reason"), row.getTimestamp("created_at").toInstant())).list();
    }
}
