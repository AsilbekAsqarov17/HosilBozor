package uz.hosil.bozor.farm.internal;

import java.util.List;
import java.util.UUID;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

interface FarmRepository extends JpaRepository<Farm, UUID> {

    @Query(value = """
            SELECT f.* FROM farm f JOIN farm_member m ON m.farm_id = f.id
            WHERE m.user_id = :userId ORDER BY f.created_at
            """, nativeQuery = true)
    List<Farm> findByMember(UUID userId);

    @Query(value = "SELECT * FROM farm WHERE status = :status ORDER BY created_at", nativeQuery = true)
    List<Farm> findByStatusName(String status, Pageable page);

    @Query(value = "SELECT EXISTS (SELECT 1 FROM farm_member WHERE farm_id = :farmId AND user_id = :userId)",
            nativeQuery = true)
    boolean isMember(UUID farmId, UUID userId);

    @Query(value = "SELECT count(*) FROM farm_member WHERE user_id = :userId AND role = 'OWNER'", nativeQuery = true)
    long countOwned(UUID userId);

    @Query(value = "SELECT farm_id FROM farm_member WHERE user_id = :userId", nativeQuery = true)
    List<UUID> findIdsByMember(UUID userId);

    @Query(value = """
            SELECT user_id FROM farm_member WHERE farm_id = :farmId AND role = 'OWNER' ORDER BY created_at LIMIT 1
            """, nativeQuery = true)
    UUID findOwner(UUID farmId);

    @Modifying
    @Query(value = """
            INSERT INTO farm_member (farm_id, user_id, role, created_at) VALUES (:farmId, :userId, 'OWNER', now())
            """, nativeQuery = true)
    void addOwner(UUID farmId, UUID userId);
}
