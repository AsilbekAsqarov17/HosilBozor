package uz.hosil.bozor.farm;

import java.util.List;
import java.util.UUID;

/** What other modules may ask about farms. To read names and regions, use the farm_summary view. */
public interface FarmAccess {

    boolean isMember(UUID farmId, UUID userId);

    /** Answers "not found" to people outside the farm, so they cannot learn that it exists. */
    void requireMember(UUID farmId, UUID userId);

    List<UUID> farmsOf(UUID userId);

    String pickupPoint(UUID farmId);

    /** The person buyers call about this farm. */
    UUID ownerOf(UUID farmId);
}
