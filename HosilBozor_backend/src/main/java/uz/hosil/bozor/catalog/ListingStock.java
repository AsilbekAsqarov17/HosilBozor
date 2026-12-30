package uz.hosil.bozor.catalog;

import java.math.BigDecimal;
import java.util.UUID;

/** The only way for other modules to change stock. Call it inside the transaction that changes the order. */
public interface ListingStock {

    /** What the listing said at the moment its stock was reserved. */
    record Reserved(UUID farmId, String title, BigDecimal pricePerKg) {
    }

    /** Locks the listing, checks the quantity and the price the buyer saw, then takes the stock off the market. */
    Reserved reserve(UUID orderId, UUID listingId, BigDecimal quantityKg, BigDecimal seenPricePerKg);

    /** Puts an order's stock back on the market. Does nothing if it was already returned or sold. */
    void giveBack(UUID orderId);

    void markSold(UUID orderId);
}
