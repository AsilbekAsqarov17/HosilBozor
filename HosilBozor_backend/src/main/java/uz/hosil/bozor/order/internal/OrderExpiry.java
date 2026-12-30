package uz.hosil.bozor.order.internal;

import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Ends orders the farm did not answer in time. Safe to run on several servers, because each order is locked. */
@Component
class OrderExpiry {

    private static final Logger log = LoggerFactory.getLogger(OrderExpiry.class);

    private final OrderService orders;

    OrderExpiry(OrderService orders) {
        this.orders = orders;
    }

    @Scheduled(fixedDelayString = "${hosil.orders.expiry-check-every}")
    void expireOverdue() {
        for (UUID id : orders.overdue()) {
            try {
                orders.expire(id);
            } catch (RuntimeException problem) {
                log.error("Could not expire order {}", id, problem); // Others still expire. This one is tried again.
            }
        }
    }
}
