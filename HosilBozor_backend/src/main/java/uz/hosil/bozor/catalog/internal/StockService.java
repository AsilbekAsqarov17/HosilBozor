package uz.hosil.bozor.catalog.internal;

import java.math.BigDecimal;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.catalog.ListingStock;
import uz.hosil.bozor.shared.ApiException;

/** Every stock change also raises the listing's version, so a farmer's older screen cannot overwrite it. */
@Service
@Transactional(propagation = Propagation.MANDATORY)
class StockService implements ListingStock {

    private record Stock(UUID farmId, String title, BigDecimal pricePerKg, BigDecimal availableKg,
                         BigDecimal minimumKg, BigDecimal stepKg, boolean onSale) {
    }

    private record Held(UUID listingId, BigDecimal quantityKg) {
    }

    private final JdbcClient db;

    StockService(JdbcClient db) {
        this.db = db;
    }

    @Override
    public Reserved reserve(UUID orderId, UUID listingId, BigDecimal quantityKg, BigDecimal seenPricePerKg) {
        Stock stock = db.sql("""
                SELECT l.farm_id, l.title, l.price_per_kg, l.available_kg, l.minimum_kg, l.step_kg,
                       l.status = 'ACTIVE' AND f.verified AS on_sale
                FROM listing l JOIN farm_summary f ON f.id = l.farm_id
                WHERE l.id = :id FOR UPDATE OF l
                """).param("id", listingId).query(Stock.class).optional().orElseThrow(ApiException::notFound);
        if (!stock.onSale()) {
            throw new ApiException(HttpStatus.CONFLICT, "listing_unavailable");
        }
        if (stock.pricePerKg().compareTo(seenPricePerKg) != 0) {
            throw new ApiException(HttpStatus.CONFLICT, "price_changed");
        }
        if (quantityKg.compareTo(stock.minimumKg()) < 0
                || quantityKg.subtract(stock.minimumKg()).remainder(stock.stepKg()).signum() != 0) {
            throw ApiException.invalid("quantity_not_allowed", plain(stock.minimumKg()), plain(stock.stepKg()));
        }
        if (quantityKg.compareTo(stock.availableKg()) > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "not_enough_stock", plain(stock.availableKg()));
        }
        addStock(listingId, quantityKg.negate());
        db.sql("""
                INSERT INTO stock_reservation (order_id, listing_id, quantity_kg, state)
                VALUES (:order, :listing, :quantity, 'HELD')
                """).param("order", orderId).param("listing", listingId).param("quantity", quantityKg).update();
        return new Reserved(stock.farmId(), stock.title(), stock.pricePerKg());
    }

    @Override
    public void giveBack(UUID orderId) {
        db.sql("""
                UPDATE stock_reservation SET state = 'RETURNED' WHERE order_id = :order AND state = 'HELD'
                RETURNING listing_id, quantity_kg
                """).param("order", orderId).query(Held.class).optional()
                .ifPresent(held -> addStock(held.listingId(), held.quantityKg()));
    }

    @Override
    public void markSold(UUID orderId) {
        db.sql("UPDATE stock_reservation SET state = 'SOLD' WHERE order_id = :order AND state = 'HELD'")
                .param("order", orderId).update();
    }

    private void addStock(UUID listingId, BigDecimal quantityKg) {
        db.sql("UPDATE listing SET available_kg = available_kg + :quantity, version = version + 1 WHERE id = :id")
                .param("quantity", quantityKg).param("id", listingId).update();
    }

    private static String plain(BigDecimal kg) {
        return kg.stripTrailingZeros().toPlainString();
    }
}
