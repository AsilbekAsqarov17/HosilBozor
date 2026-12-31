package uz.hosil.bozor.catalog.internal;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.PageOf;
import uz.hosil.bozor.shared.Region;

/** Reads listings together with their category and farm. */
@Component
class ListingReader {

    enum Sort {
        NEWEST("l.created_at DESC, l.id"),
        CHEAPEST("l.price_per_kg, l.id"),
        MOST_EXPENSIVE("l.price_per_kg DESC, l.id");

        private final String sql;

        Sort(String sql) {
            this.sql = sql;
        }
    }

    record Search(String text, String category, Region region, UUID farmId, BigDecimal minPrice, BigDecimal maxPrice,
                  Sort sort, int page, int size) {
    }

    private static final String FROM = """
            FROM listing l
            JOIN category c ON c.id = l.category_id
            JOIN farm_summary f ON f.id = l.farm_id
            """;
    private static final String SELECT = """
            SELECT l.*, c.name_uz, c.name_ru, f.name AS farm_name, f.region, f.district,
                   ARRAY(SELECT p.id FROM listing_photo p WHERE p.listing_id = l.id ORDER BY p.position) AS photos
            """ + FROM;
    /** On the market: active, from a verified farm, and with enough stock for one order. */
    private static final String ON_MARKET = "l.status = 'ACTIVE' AND f.verified AND l.available_kg >= l.minimum_kg";

    private final JdbcClient db;

    ListingReader(JdbcClient db) {
        this.db = db;
    }

    PageOf<ListingView> search(Search search) {
        if (search.minPrice() != null && search.maxPrice() != null
                && search.minPrice().compareTo(search.maxPrice()) > 0) {
            throw ApiException.invalid("invalid_price_range");
        }
        StringBuilder where = new StringBuilder(" WHERE ").append(ON_MARKET);
        Map<String, Object> values = new HashMap<>();
        if (search.text() != null) {
            where.append("""
                     AND (l.title ILIKE :text OR c.name_uz ILIKE :text OR c.name_ru ILIKE :text
                          OR f.name ILIKE :text OR f.district ILIKE :text)
                    """);
            values.put("text", "%" + search.text().replaceAll("([\\\\%_])", "\\\\$1") + "%");
        }
        if (search.category() != null) {
            where.append(" AND (c.id = :category OR c.parent_id = :category)");
            values.put("category", search.category());
        }
        if (search.region() != null) {
            where.append(" AND f.region = :region");
            values.put("region", search.region().name());
        }
        if (search.farmId() != null) {
            where.append(" AND l.farm_id = :farm");
            values.put("farm", search.farmId());
        }
        if (search.minPrice() != null) {
            where.append(" AND l.price_per_kg >= :minPrice");
            values.put("minPrice", search.minPrice());
        }
        if (search.maxPrice() != null) {
            where.append(" AND l.price_per_kg <= :maxPrice");
            values.put("maxPrice", search.maxPrice());
        }

        long total = db.sql("SELECT count(*) " + FROM + where).params(values).query(Long.class).single();
        List<ListingView> items = db.sql(SELECT + where + " ORDER BY " + search.sort().sql + " LIMIT :size OFFSET :skip")
                .params(values)
                .param("size", search.size())
                .param("skip", (long) search.page() * search.size())
                .query(ListingReader::read).list();
        return new PageOf<>(items, search.page(), search.size(), total);
    }

    Optional<ListingView> onMarket(UUID id) {
        return db.sql(SELECT + " WHERE l.id = :id AND " + ON_MARKET).param("id", id)
                .query(ListingReader::read).optional();
    }

    Optional<ListingView> any(UUID id) {
        return db.sql(SELECT + " WHERE l.id = :id").param("id", id).query(ListingReader::read).optional();
    }

    List<ListingView> ofFarm(UUID farmId) {
        return db.sql(SELECT + " WHERE l.farm_id = :farm ORDER BY " + Sort.NEWEST.sql).param("farm", farmId)
                .query(ListingReader::read).list();
    }

    private static ListingView read(ResultSet row, int index) throws SQLException {
        return new ListingView(
                row.getObject("id", UUID.class), row.getString("title"), row.getString("description"),
                row.getString("category_id"), row.getString("name_uz"), row.getString("name_ru"),
                row.getBigDecimal("price_per_kg"), row.getBigDecimal("available_kg"), row.getBigDecimal("minimum_kg"),
                row.getBigDecimal("step_kg"), row.getObject("harvest_date", LocalDate.class),
                Listing.Status.valueOf(row.getString("status")), row.getString("hidden_reason"),
                row.getTimestamp("created_at").toInstant(), row.getLong("version"),
                List.of((UUID[]) row.getArray("photos").getArray()),
                new ListingView.FarmPart(row.getObject("farm_id", UUID.class), row.getString("farm_name"),
                        Region.valueOf(row.getString("region")), row.getString("district")));
    }
}
