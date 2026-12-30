package uz.hosil.bozor.business;

import java.util.UUID;

/** What other modules may ask about buyer businesses. To read names and owners, use the business_summary view. */
public interface BusinessAccess {

    boolean isOwner(UUID businessId, UUID userId);

    /** Answers "not found" to anyone but the owner. */
    void requireOwner(UUID businessId, UUID userId);

    UUID ownerOf(UUID businessId);

    String address(UUID businessId);
}
