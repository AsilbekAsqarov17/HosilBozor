package uz.hosil.bozor.delivery.internal;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.ZoneOffset;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.delivery.Deliveries;
import uz.hosil.bozor.delivery.DeliveryMethod;
import uz.hosil.bozor.shared.ApiException;

@Service
@Transactional(propagation = Propagation.MANDATORY)
class DeliveryService implements Deliveries {

    private final JdbcClient db;
    private final Clock clock;

    DeliveryService(JdbcClient db, Clock clock) {
        this.db = db;
        this.clock = clock;
    }

    @Override
    public void plan(UUID orderId, DeliveryMethod method, String pickupPlace, String destination,
                     BigDecimal weightKg) {
        db.sql("""
                INSERT INTO delivery (id, order_id, method, pickup_place, destination, weight_kg, state, created_at)
                VALUES (:id, :order, :method, :pickup, :destination, :weight, 'PENDING', :now)
                """)
                .param("id", UUID.randomUUID()).param("order", orderId).param("method", method.name())
                .param("pickup", pickupPlace).param("destination", destination).param("weight", weightKg)
                .param("now", clock.instant().atOffset(ZoneOffset.UTC)).update();
    }

    @Override
    public void readyForPickup(UUID orderId) {
        start(orderId, DeliveryMethod.PICKUP, "READY_FOR_PICKUP");
    }

    @Override
    public void onTheWay(UUID orderId) {
        start(orderId, DeliveryMethod.FARMER_DELIVERY, "ON_THE_WAY");
    }

    @Override
    public void handedOver(UUID orderId) {
        db.sql("UPDATE delivery SET state = 'HANDED_OVER' WHERE order_id = :order").param("order", orderId).update();
    }

    private void start(UUID orderId, DeliveryMethod method, String state) {
        int changed = db.sql("""
                UPDATE delivery SET state = :state
                WHERE order_id = :order AND method = :method AND state = 'PENDING'
                """).param("state", state).param("order", orderId).param("method", method.name()).update();
        if (changed == 0) {
            throw new ApiException(HttpStatus.CONFLICT, "order_step_not_allowed");
        }
    }
}
