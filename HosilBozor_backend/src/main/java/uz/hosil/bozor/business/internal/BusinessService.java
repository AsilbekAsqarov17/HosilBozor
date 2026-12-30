package uz.hosil.bozor.business.internal;

import java.time.Clock;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.business.BusinessAccess;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.Region;

@Service
@Transactional
class BusinessService implements BusinessAccess {

    private static final int MAX_BUSINESSES_PER_PERSON = 10;

    private final BusinessRepository businesses;
    private final Clock clock;

    BusinessService(BusinessRepository businesses, Clock clock) {
        this.businesses = businesses;
        this.clock = clock;
    }

    public Business create(UUID ownerId, String name, Business.Type type, Region region, String address) {
        if (businesses.countByOwnerId(ownerId) >= MAX_BUSINESSES_PER_PERSON) {
            throw ApiException.invalid("too_many_businesses");
        }
        return businesses.save(new Business(ownerId, name, type, region, address, clock.instant()));
    }

    public Business change(UUID id, UUID userId, String name, Business.Type type, Region region, String address) {
        Business business = find(id, userId);
        business.change(name, type, region, address);
        return business;
    }

    @Transactional(readOnly = true)
    public Business find(UUID id, UUID userId) {
        return businesses.findByIdAndOwnerId(id, userId).orElseThrow(ApiException::notFound);
    }

    @Transactional(readOnly = true)
    public List<Business> ownedBy(UUID userId) {
        return businesses.findByOwnerIdOrderByCreatedAt(userId);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isOwner(UUID businessId, UUID userId) {
        return businesses.findByIdAndOwnerId(businessId, userId).isPresent();
    }

    @Override
    @Transactional(readOnly = true)
    public UUID ownerOf(UUID businessId) {
        return businesses.findById(businessId).orElseThrow(ApiException::notFound).ownerId();
    }

    @Override
    @Transactional(readOnly = true)
    public void requireOwner(UUID businessId, UUID userId) {
        find(businessId, userId);
    }

    @Override
    @Transactional(readOnly = true)
    public String address(UUID businessId) {
        return businesses.findById(businessId).orElseThrow(ApiException::notFound).address();
    }
}
