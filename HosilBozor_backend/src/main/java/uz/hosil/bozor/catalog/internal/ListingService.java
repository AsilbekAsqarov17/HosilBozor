package uz.hosil.bozor.catalog.internal;

import java.time.Clock;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.catalog.internal.ListingController.ListingChange;
import uz.hosil.bozor.catalog.internal.ListingController.NewListing;
import uz.hosil.bozor.farm.FarmAccess;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.Text;

@Service
@Transactional
class ListingService {

    private final ListingRepository listings;
    private final ListingReader reader;
    private final Categories categories;
    private final FarmAccess farms;
    private final Clock clock;

    ListingService(ListingRepository listings, ListingReader reader, Categories categories,
                   FarmAccess farms, Clock clock) {
        this.listings = listings;
        this.reader = reader;
        this.categories = categories;
        this.farms = farms;
        this.clock = clock;
    }

    public ListingView create(NewListing input, UUID userId) {
        farms.requireMember(input.farmId(), userId);
        if (!categories.isProduct(input.categoryId())) {
            throw ApiException.invalid("unknown_category");
        }
        Listing listing = new Listing(input.farmId(), input.categoryId(), input.title().strip(),
                Text.clean(input.description()), input.pricePerKg(), input.availableKg(), input.minimumKg(),
                input.stepKg(), input.harvestDate(), clock.instant());
        listings.saveAndFlush(listing);
        return view(listing.id());
    }

    public ListingView change(UUID id, ListingChange input, UUID userId) {
        Listing listing = find(id);
        farms.requireMember(listing.farmId(), userId);
        if (input.availableKg() != null && input.version() == null) {
            throw ApiException.invalid("version_required");
        }
        if (input.version() != null) {
            listing.requireVersion(input.version());
        }
        listing.change(input.title() == null ? null : input.title().strip(),
                input.description() == null ? null : input.description().strip(),
                input.pricePerKg(), input.availableKg(), input.minimumKg(), input.stepKg(), input.harvestDate(),
                input.paused());
        listings.saveAndFlush(listing);
        return view(id);
    }

    public ListingView hide(UUID id, String reason) {
        Listing listing = find(id);
        listing.hide(reason);
        listings.saveAndFlush(listing);
        return view(id);
    }

    public ListingView unhide(UUID id) {
        Listing listing = find(id);
        listing.unhide();
        listings.saveAndFlush(listing);
        return view(id);
    }

    /** The market shows only listings that can be ordered. The farm and staff can always open theirs. */
    @Transactional(readOnly = true)
    public ListingView show(UUID id, UUID userId, boolean staff) {
        ListingView listing = reader.any(id).orElseThrow(ApiException::notFound);
        if (staff || (userId != null && farms.isMember(listing.farm().id(), userId))) {
            return listing;
        }
        return reader.onMarket(id).orElseThrow(ApiException::notFound);
    }

    @Transactional(readOnly = true)
    public List<ListingView> ofFarm(UUID farmId, UUID userId) {
        farms.requireMember(farmId, userId);
        return reader.ofFarm(farmId);
    }

    private Listing find(UUID id) {
        return listings.findById(id).orElseThrow(ApiException::notFound);
    }

    private ListingView view(UUID id) {
        return reader.any(id).orElseThrow(ApiException::notFound);
    }
}
