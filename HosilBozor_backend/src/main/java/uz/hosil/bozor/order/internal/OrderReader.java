package uz.hosil.bozor.order.internal;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.hosil.bozor.delivery.DeliveryMethod;
import uz.hosil.bozor.shared.PageOf;

/** Reads orders together with their business, farm and delivery. */
@Component
class OrderReader {

    private static final String FROM = """
            FROM purchase_order o
            JOIN business_summary b ON b.id = o.business_id
            JOIN farm_summary f ON f.id = o.farm_id
            JOIN delivery_summary d ON d.order_id = o.id
            """;
    private static final String SELECT = """
            SELECT o.*, b.name AS business_name, b.type AS business_type, f.name AS farm_name,
                   d.method, d.state AS delivery_state, d.pickup_place, d.destination
            """ + FROM;

    private final JdbcClient db;

    OrderReader(JdbcClient db) {
        this.db = db;
    }

    Optional<OrderView> find(UUID id, Side side) {
        return db.sql(SELECT + " WHERE o.id = :id").param("id", id)
                .query((row, index) -> read(row, side)).optional();
    }

    PageOf<OrderView> boughtBy(UUID ownerId, PurchaseOrder.State state, int page, int size) {
        return list(Side.BUYER, "b.owner_id = :who", ownerId, state, page, size);
    }

    PageOf<OrderView> soldBy(List<UUID> farmIds, PurchaseOrder.State state, int page, int size) {
        if (farmIds.isEmpty()) {
            return new PageOf<>(List.of(), page, size, 0);
        }
        return list(Side.FARM, "o.farm_id IN (:who)", farmIds, state, page, size);
    }

    private PageOf<OrderView> list(Side side, String condition, Object who, PurchaseOrder.State state,
                                   int page, int size) {
        String where = " WHERE " + condition;
        Map<String, Object> values = new HashMap<>(Map.of("who", who));
        if (state != null) {
            where += " AND o.state = :state";
            values.put("state", state.name());
        }
        long total = db.sql("SELECT count(*) " + FROM + where).params(values).query(Long.class).single();
        List<OrderView> items = db.sql(SELECT + where + " ORDER BY o.created_at DESC, o.id LIMIT :size OFFSET :skip")
                .params(values).param("size", size).param("skip", (long) page * size)
                .query((row, index) -> read(row, side)).list();
        return new PageOf<>(items, page, size, total);
    }

    private static OrderView read(ResultSet row, Side side) throws SQLException {
        return new OrderView(
                row.getObject("id", UUID.class), side, PurchaseOrder.State.valueOf(row.getString("state")),
                row.getObject("listing_id", UUID.class), row.getString("product_name"),
                row.getBigDecimal("quantity_kg"), row.getBigDecimal("price_per_kg"), row.getBigDecimal("total"),
                row.getTimestamp("created_at").toInstant(), row.getTimestamp("answer_by").toInstant(),
                new OrderView.BusinessPart(row.getObject("business_id", UUID.class), row.getString("business_name"),
                        row.getString("business_type")),
                new OrderView.FarmPart(row.getObject("farm_id", UUID.class), row.getString("farm_name")),
                new OrderView.DeliveryPart(DeliveryMethod.valueOf(row.getString("method")),
                        row.getString("delivery_state"), row.getString("pickup_place"), row.getString("destination")),
                null, null);
    }
}
