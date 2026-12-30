package uz.hosil.bozor.farm.internal;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Version;
import java.time.Instant;
import java.util.UUID;
import uz.hosil.bozor.shared.Region;

@Entity
class Farm {

    enum Status { PENDING, VERIFIED, REJECTED }

    @Id
    private UUID id;
    private String name;
    @Enumerated(EnumType.STRING)
    private Region region;
    private String district;
    private String pickupPoint;
    @Enumerated(EnumType.STRING)
    private Status status;
    private String rejectionReason;
    private UUID reviewedBy;
    private Instant reviewedAt;
    private Instant createdAt;
    @Version
    private Long version;

    protected Farm() {
    }

    Farm(String name, Region region, String district, String pickupPoint, Instant now) {
        this.id = UUID.randomUUID();
        this.name = name;
        this.region = region;
        this.district = district;
        this.pickupPoint = pickupPoint;
        this.status = Status.PENDING;
        this.createdAt = now;
    }

    /** Null values stay as they are. Changing a rejected farm sends it back to staff. */
    void change(String name, Region region, String district, String pickupPoint) {
        if (name != null) {
            this.name = name;
        }
        if (region != null) {
            this.region = region;
        }
        if (district != null) {
            this.district = district;
        }
        if (pickupPoint != null) {
            this.pickupPoint = pickupPoint;
        }
        if (status == Status.REJECTED) {
            status = Status.PENDING;
            rejectionReason = null;
        }
    }

    void verify(UUID staffId, Instant now) {
        review(Status.VERIFIED, null, staffId, now);
    }

    void reject(String reason, UUID staffId, Instant now) {
        review(Status.REJECTED, reason, staffId, now);
    }

    private void review(Status result, String reason, UUID staffId, Instant now) {
        this.status = result;
        this.rejectionReason = reason;
        this.reviewedBy = staffId;
        this.reviewedAt = now;
    }

    UUID id() {
        return id;
    }

    String name() {
        return name;
    }

    Region region() {
        return region;
    }

    String district() {
        return district;
    }

    String pickupPoint() {
        return pickupPoint;
    }

    Status status() {
        return status;
    }

    String rejectionReason() {
        return rejectionReason;
    }
}
