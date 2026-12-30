package uz.hosil.bozor.business.internal;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Version;
import java.time.Instant;
import java.util.UUID;
import uz.hosil.bozor.shared.Region;

@Entity
class Business {

    enum Type { SHOP, RESTAURANT, WHOLESALER, OTHER }

    @Id
    private UUID id;
    private UUID ownerId;
    private String name;
    @Enumerated(EnumType.STRING)
    private Type type;
    @Enumerated(EnumType.STRING)
    private Region region;
    private String address;
    private Instant createdAt;
    @Version
    private Long version;

    protected Business() {
    }

    Business(UUID ownerId, String name, Type type, Region region, String address, Instant now) {
        this.id = UUID.randomUUID();
        this.ownerId = ownerId;
        this.name = name;
        this.type = type;
        this.region = region;
        this.address = address;
        this.createdAt = now;
    }

    /** Null values stay as they are. */
    void change(String name, Type type, Region region, String address) {
        if (name != null) {
            this.name = name;
        }
        if (type != null) {
            this.type = type;
        }
        if (region != null) {
            this.region = region;
        }
        if (address != null) {
            this.address = address;
        }
    }

    UUID id() {
        return id;
    }

    UUID ownerId() {
        return ownerId;
    }

    String name() {
        return name;
    }

    Type type() {
        return type;
    }

    Region region() {
        return region;
    }

    String address() {
        return address;
    }
}
