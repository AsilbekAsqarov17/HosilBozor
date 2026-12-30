package uz.hosil.bozor.farm.internal;

import java.time.Clock;
import java.util.List;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.farm.FarmAccess;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.Region;

@Service
@Transactional
class FarmService implements FarmAccess {

    private static final int MAX_FARMS_PER_PERSON = 10;

    private final FarmRepository farms;
    private final Clock clock;

    FarmService(FarmRepository farms, Clock clock) {
        this.farms = farms;
        this.clock = clock;
    }

    public Farm create(String name, Region region, String district, String pickupPoint, UUID ownerId) {
        if (farms.countOwned(ownerId) >= MAX_FARMS_PER_PERSON) {
            throw ApiException.invalid("too_many_farms");
        }
        Farm farm = farms.saveAndFlush(new Farm(name, region, district, pickupPoint, clock.instant()));
        farms.addOwner(farm.id(), ownerId);
        return farm;
    }

    public Farm change(UUID farmId, UUID userId, String name, Region region, String district, String pickupPoint) {
        requireMember(farmId, userId);
        Farm farm = find(farmId);
        farm.change(name, region, district, pickupPoint);
        return farm;
    }

    @Transactional(readOnly = true)
    public Farm find(UUID farmId) {
        return farms.findById(farmId).orElseThrow(ApiException::notFound);
    }

    @Transactional(readOnly = true)
    public List<Farm> ofMember(UUID userId) {
        return farms.findByMember(userId);
    }

    @Transactional(readOnly = true)
    public List<Farm> withStatus(Farm.Status status, int page, int size) {
        return farms.findByStatusName(status.name(), PageRequest.of(page, size));
    }

    public Farm verify(UUID farmId, UUID staffId) {
        Farm farm = find(farmId);
        farm.verify(staffId, clock.instant());
        return farm;
    }

    public Farm reject(UUID farmId, String reason, UUID staffId) {
        Farm farm = find(farmId);
        farm.reject(reason, staffId, clock.instant());
        return farm;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isMember(UUID farmId, UUID userId) {
        return farms.isMember(farmId, userId);
    }

    @Override
    @Transactional(readOnly = true)
    public void requireMember(UUID farmId, UUID userId) {
        if (!farms.isMember(farmId, userId)) {
            throw ApiException.notFound();
        }
    }

    @Override
    @Transactional(readOnly = true)
    public List<UUID> farmsOf(UUID userId) {
        return farms.findIdsByMember(userId);
    }

    @Override
    @Transactional(readOnly = true)
    public String pickupPoint(UUID farmId) {
        return find(farmId).pickupPoint();
    }

    @Override
    @Transactional(readOnly = true)
    public UUID ownerOf(UUID farmId) {
        return farms.findOwner(farmId);
    }
}
