package uz.hosil.bozor.delivery;

import java.math.BigDecimal;
import java.util.UUID;

/**
 * How produce gets to the buyer. The caller checks the order and the person, and calls this inside its transaction.
 * To read deliveries, use the delivery_summary view.
 */
public interface Deliveries {

    /** The destination is empty for pickup. */
    void plan(UUID orderId, DeliveryMethod method, String pickupPlace, String destination, BigDecimal weightKg);

    /** Only for pickup. */
    void readyForPickup(UUID orderId);

    /** Only for delivery by the farmer. */
    void onTheWay(UUID orderId);

    void handedOver(UUID orderId);
}
