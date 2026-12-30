package uz.hosil.bozor.catalog.internal;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.PageOf;
import uz.hosil.bozor.shared.Region;
import uz.hosil.bozor.shared.Text;

@RestController
@RequestMapping("/api/v1")
class ListingController {

    record NewListing(
            @NotNull UUID farmId,
            @NotBlank @Size(max = 30) String categoryId,
            @NotBlank @Size(max = 120) String title,
            @Size(max = 1000) String description,
            @NotNull @Positive @Digits(integer = 12, fraction = 2) BigDecimal pricePerKg,
            @NotNull @Positive @Digits(integer = 10, fraction = 2) BigDecimal availableKg,
            @NotNull @Positive @Digits(integer = 10, fraction = 2) BigDecimal minimumKg,
            @NotNull @Positive @Digits(integer = 10, fraction = 2) BigDecimal stepKg,
            @NotNull LocalDate harvestDate) {
    }

    /**
     * Fields left out stay as they are. An empty description removes it. Changing availableKg needs the version
     * the farmer saw, because orders may have reserved stock since.
     */
    record ListingChange(
            @Pattern(regexp = "(?s).*\\S.*") @Size(max = 120) String title,
            @Size(max = 1000) String description,
            @Positive @Digits(integer = 12, fraction = 2) BigDecimal pricePerKg,
            @PositiveOrZero @Digits(integer = 10, fraction = 2) BigDecimal availableKg,
            @Positive @Digits(integer = 10, fraction = 2) BigDecimal minimumKg,
            @Positive @Digits(integer = 10, fraction = 2) BigDecimal stepKg,
            LocalDate harvestDate,
            Boolean paused,
            Long version) {
    }

    record HideRequest(@NotBlank @Size(max = 300) String reason) {
    }

    private final ListingService listings;
    private final ListingReader reader;
    private final Categories categories;

    ListingController(ListingService listings, ListingReader reader, Categories categories) {
        this.listings = listings;
        this.reader = reader;
        this.categories = categories;
    }

    @GetMapping("/categories")
    List<Categories.Category> categories() {
        return categories.all();
    }

    @GetMapping("/listings")
    PageOf<ListingView> search(
            @RequestParam(required = false) @Size(max = 100) String q,
            @RequestParam(required = false) String category,
            @RequestParam(required = false) Region region,
            @RequestParam(required = false) UUID farmId,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(defaultValue = "NEWEST") ListingReader.Sort sort,
            @RequestParam(defaultValue = "0") @Min(0) @Max(1000) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(50) int size) {
        return reader.search(new ListingReader.Search(Text.clean(q), Text.clean(category), region, farmId,
                minPrice, maxPrice, sort, page, size));
    }

    @GetMapping("/listings/{id}")
    ListingView show(@PathVariable UUID id, Authentication authentication) {
        return listings.show(id, CurrentUser.idOrNull(authentication), CurrentUser.isStaff(authentication));
    }

    @GetMapping("/farms/{farmId}/listings")
    List<ListingView> ofFarm(@PathVariable UUID farmId, Authentication authentication) {
        return listings.ofFarm(farmId, CurrentUser.id(authentication));
    }

    @PostMapping("/listings")
    @ResponseStatus(HttpStatus.CREATED)
    ListingView create(@Valid @RequestBody NewListing listing, Authentication authentication) {
        return listings.create(listing, CurrentUser.id(authentication));
    }

    @PatchMapping("/listings/{id}")
    ListingView change(@PathVariable UUID id, @Valid @RequestBody ListingChange change,
                       Authentication authentication) {
        return listings.change(id, change, CurrentUser.id(authentication));
    }

    @PostMapping("/staff/listings/{id}/hide")
    ListingView hide(@PathVariable UUID id, @Valid @RequestBody HideRequest request) {
        return listings.hide(id, request.reason().strip());
    }

    @PostMapping("/staff/listings/{id}/unhide")
    ListingView unhide(@PathVariable UUID id) {
        return listings.unhide(id);
    }
}
