package uz.hosil.bozor.business.internal;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

interface BusinessRepository extends JpaRepository<Business, UUID> {

    List<Business> findByOwnerIdOrderByCreatedAt(UUID ownerId);

    Optional<Business> findByIdAndOwnerId(UUID id, UUID ownerId);

    long countByOwnerId(UUID ownerId);
}
