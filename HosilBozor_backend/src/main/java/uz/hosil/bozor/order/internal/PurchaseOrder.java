package uz.hosil.bozor.order.internal;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Version;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import uz.hosil.bozor.shared.ApiException;

/** Keeps the product name and price from when it was placed, whatever happens to the listing later. */
@Entity
class PurchaseOrder {

    enum State {
        PLACED, ACCEPTED, DECLINED, CANCELLED, EXPIRED, COMPLETED;

        /** The buyer and farm can call each other while the order is going on, and after it is completed. */
        boolean showsPhones() {
            return this == PLACED || this == ACCEPTED || this == COMPLETED;
        }
    }

    @Id
    private UUID id;
    private UUID businessId;
    private UUID farmId;
    private UUID listingId;
    private UUID placedBy;
    private UUID repeatKey;
    private String productName;
    private BigDecimal quantityKg;
    private BigDecimal pricePerKg;
    private BigDecimal total;
    @Enumerated(EnumType.STRING)
    private State state;
    private Instant answerBy;
    private Instant createdAt;
    @Version
    private Long version;

    protected PurchaseOrder() {
    }

    PurchaseOrder(UUID id, UUID businessId, UUID farmId, UUID listingId, UUID placedBy, UUID repeatKey,
                  String productName, BigDecimal quantityKg, BigDecimal pricePerKg, Instant answerBy, Instant now) {
        this.id = id;
        this.businessId = businessId;
        this.farmId = farmId;
        this.listingId = listingId;
        this.placedBy = placedBy;
        this.repeatKey = repeatKey;
        this.productName = productName;
        this.quantityKg = quantityKg;
        this.pricePerKg = pricePerKg;
        this.total = quantityKg.multiply(pricePerKg).setScale(2, RoundingMode.HALF_UP);
        this.state = State.PLACED;
        this.answerBy = answerBy;
        this.createdAt = now;
    }

    void accept(Instant now) {
        if (state == State.EXPIRED || (state == State.PLACED && isOverdue(now))) {
            throw new ApiException(HttpStatus.CONFLICT, "order_expired");
        }
        move(State.PLACED, State.ACCEPTED);
    }

    void decline() {
        move(State.PLACED, State.DECLINED);
    }

    /** Before an answer, the buyer cancels and the farm declines instead. After it, either side can cancel. */
    void cancel(Side side) {
        move(state == State.PLACED && side == Side.BUYER ? State.PLACED : State.ACCEPTED, State.CANCELLED);
    }

    void complete() {
        move(State.ACCEPTED, State.COMPLETED);
    }

    /** False if somebody answered or cancelled first. */
    boolean expire(Instant now) {
        if (state != State.PLACED || !isOverdue(now)) {
            return false;
        }
        state = State.EXPIRED;
        return true;
    }

    void requireAccepted() {
        if (state != State.ACCEPTED) {
            throw stepNotAllowed();
        }
    }

    private boolean isOverdue(Instant now) {
        return !now.isBefore(answerBy);
    }

    private void move(State from, State to) {
        if (state != from) {
            throw stepNotAllowed();
        }
        state = to;
    }

    private static ApiException stepNotAllowed() {
        return new ApiException(HttpStatus.CONFLICT, "order_step_not_allowed");
    }

    UUID id() {
        return id;
    }

    UUID businessId() {
        return businessId;
    }

    UUID farmId() {
        return farmId;
    }

    UUID listingId() {
        return listingId;
    }

    BigDecimal quantityKg() {
        return quantityKg;
    }

    BigDecimal pricePerKg() {
        return pricePerKg;
    }
}
