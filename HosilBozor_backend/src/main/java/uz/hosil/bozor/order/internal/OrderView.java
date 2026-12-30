package uz.hosil.bozor.order.internal;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import uz.hosil.bozor.delivery.DeliveryMethod;
import uz.hosil.bozor.identity.People;

/**
 * side is the reader's own side. contact is the other side's name and phone, and is empty once an order is
 * declined, cancelled or expired. Lists leave contact and history out.
 */
record OrderView(
        UUID id, Side side, PurchaseOrder.State state, UUID listingId, String productName, BigDecimal quantityKg,
        BigDecimal pricePerKg, BigDecimal total, Instant createdAt, Instant answerBy, BusinessPart business,
        FarmPart farm, DeliveryPart delivery, People.Contact contact, List<OrderEvents.Event> history) {

    record BusinessPart(UUID id, String name, String type) {
    }

    record FarmPart(UUID id, String name) {
    }

    record DeliveryPart(DeliveryMethod method, String state, String pickupPlace, String destination) {
    }

    OrderView with(People.Contact contact, List<OrderEvents.Event> history) {
        return new OrderView(id, side, state, listingId, productName, quantityKg, pricePerKg, total, createdAt,
                answerBy, business, farm, delivery, contact, history);
    }
}
