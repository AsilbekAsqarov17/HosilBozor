package uz.hosil.bozor.catalog.internal;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Version;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import uz.hosil.bozor.shared.ApiException;

@Entity
class Listing {

    enum Status { ACTIVE, PAUSED, HIDDEN }

    @Id
    private UUID id;
    private UUID farmId;
    private String categoryId;
    private String title;
    private String description;
    private BigDecimal pricePerKg;
    private BigDecimal availableKg;
    private BigDecimal minimumKg;
    private BigDecimal stepKg;
    private LocalDate harvestDate;
    @Enumerated(EnumType.STRING)
    private Status status;
    private String hiddenReason;
    private Instant createdAt;
    @Version
    private Long version;

    protected Listing() {
    }

    Listing(UUID farmId, String categoryId, String title, String description, BigDecimal pricePerKg,
            BigDecimal availableKg, BigDecimal minimumKg, BigDecimal stepKg, LocalDate harvestDate, Instant now) {
        this.id = UUID.randomUUID();
        this.farmId = farmId;
        this.categoryId = categoryId;
        this.title = title;
        this.description = description;
        this.pricePerKg = pricePerKg;
        this.availableKg = availableKg;
        this.minimumKg = minimumKg;
        this.stepKg = stepKg;
        this.harvestDate = harvestDate;
        this.status = Status.ACTIVE;
        this.createdAt = now;
        checkMinimum();
    }

    /** Null values stay as they are. */
    void change(String title, String description, BigDecimal pricePerKg, BigDecimal availableKg,
                BigDecimal minimumKg, BigDecimal stepKg, LocalDate harvestDate, Boolean paused) {
        if (title != null) {
            this.title = title;
        }
        if (description != null) {
            this.description = description.isEmpty() ? null : description;
        }
        if (pricePerKg != null) {
            this.pricePerKg = pricePerKg;
        }
        if (availableKg != null) {
            this.availableKg = availableKg;
        }
        if (minimumKg != null) {
            this.minimumKg = minimumKg;
        }
        if (stepKg != null) {
            this.stepKg = stepKg;
        }
        if (harvestDate != null) {
            this.harvestDate = harvestDate;
        }
        if (paused != null) {
            if (status == Status.HIDDEN) {
                throw ApiException.invalid("listing_hidden");
            }
            status = paused ? Status.PAUSED : Status.ACTIVE;
        }
        if (minimumKg != null) {
            checkMinimum();
        }
    }

    /** Refuses a change made from an older copy, such as one from before an order reserved stock. */
    void requireVersion(Long seen) {
        if (!version.equals(seen)) {
            throw new ApiException(HttpStatus.CONFLICT, "conflict");
        }
    }

    void hide(String reason) {
        status = Status.HIDDEN;
        hiddenReason = reason;
    }

    /** Leaves the listing paused, so the farmer decides when to sell again. */
    void unhide() {
        if (status == Status.HIDDEN) {
            status = Status.PAUSED;
            hiddenReason = null;
        }
    }

    /** Sold stock may later fall below the minimum. That is fine, and only ends new orders. */
    private void checkMinimum() {
        if (minimumKg.compareTo(availableKg) > 0) {
            throw ApiException.invalid("minimum_above_available");
        }
    }

    UUID id() {
        return id;
    }

    UUID farmId() {
        return farmId;
    }
}
