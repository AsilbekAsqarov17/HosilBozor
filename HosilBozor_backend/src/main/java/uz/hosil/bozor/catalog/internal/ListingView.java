package uz.hosil.bozor.catalog.internal;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import uz.hosil.bozor.shared.Region;

/** hiddenReason is empty for everyone except the farm and staff, because others cannot open a hidden listing. */
record ListingView(
        UUID id, String title, String description, String categoryId, String categoryNameUz, String categoryNameRu,
        BigDecimal pricePerKg, BigDecimal availableKg, BigDecimal minimumKg, BigDecimal stepKg,
        LocalDate harvestDate, Listing.Status status, String hiddenReason, Instant createdAt, long version,
        List<UUID> photos, FarmPart farm) {

    record FarmPart(UUID id, String name, Region region, String district) {
    }
}
