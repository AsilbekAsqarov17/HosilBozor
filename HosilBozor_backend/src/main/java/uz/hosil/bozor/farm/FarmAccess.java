package uz.hosil.bozor.farm;

import java.util.UUID;

/** What other modules may ask about farms. To read names and regions, use the farm_summary view. */
public interface FarmAccess {

    boolean isMember(UUID farmId, UUID userId);

    /** Answers "not found" to people outside the farm, so they cannot learn that it exists. */
    void requireMember(UUID farmId, UUID userId);
}
