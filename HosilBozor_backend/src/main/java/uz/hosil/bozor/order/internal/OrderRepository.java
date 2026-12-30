package uz.hosil.bozor.order.internal;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

interface OrderRepository extends JpaRepository<PurchaseOrder, UUID> {

    /** Lets one change happen at a time, so an accept and a cancel cannot both succeed. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM PurchaseOrder o WHERE o.id = :id")
    Optional<PurchaseOrder> lock(UUID id);

    Optional<PurchaseOrder> findByPlacedByAndRepeatKey(UUID placedBy, UUID repeatKey);

    @Query("SELECT count(o) FROM PurchaseOrder o WHERE o.placedBy = :userId AND o.state = PLACED")
    long countUnanswered(UUID userId);

    @Query("SELECT o.id FROM PurchaseOrder o WHERE o.state = PLACED AND o.answerBy <= :now ORDER BY o.answerBy")
    List<UUID> findOverdue(Instant now);
}
