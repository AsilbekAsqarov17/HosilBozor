package uz.hosil.bozor.business.internal;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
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
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.Region;

/** A person sees and changes only their own businesses. */
@RestController
@RequestMapping("/api/v1/businesses")
class BusinessController {

    private static final String NOT_BLANK = "(?s).*\\S.*";

    record NewBusiness(
            @NotBlank @Size(max = 120) String name,
            @NotNull Business.Type type,
            @NotNull Region region,
            @NotBlank @Size(max = 200) String address) {
    }

    /** Fields left out stay as they are. */
    record BusinessChange(
            @Pattern(regexp = NOT_BLANK) @Size(max = 120) String name,
            Business.Type type,
            Region region,
            @Pattern(regexp = NOT_BLANK) @Size(max = 200) String address) {
    }

    record BusinessView(UUID id, String name, Business.Type type, Region region, String address) {

        static BusinessView of(Business business) {
            return new BusinessView(business.id(), business.name(), business.type(), business.region(),
                    business.address());
        }
    }

    private final BusinessService businesses;

    BusinessController(BusinessService businesses) {
        this.businesses = businesses;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    BusinessView create(@Valid @RequestBody NewBusiness business, Authentication authentication) {
        return BusinessView.of(businesses.create(CurrentUser.id(authentication), business.name().strip(),
                business.type(), business.region(), business.address().strip()));
    }

    @GetMapping
    List<BusinessView> mine(Authentication authentication) {
        return businesses.ownedBy(CurrentUser.id(authentication)).stream().map(BusinessView::of).toList();
    }

    @GetMapping("/{id}")
    BusinessView show(@PathVariable UUID id, Authentication authentication) {
        return BusinessView.of(businesses.find(id, CurrentUser.id(authentication)));
    }

    @PatchMapping("/{id}")
    BusinessView change(@PathVariable UUID id, @Valid @RequestBody BusinessChange change,
                        Authentication authentication) {
        return BusinessView.of(businesses.change(id, CurrentUser.id(authentication), strip(change.name()),
                change.type(), change.region(), strip(change.address())));
    }

    private static String strip(String value) {
        return value == null ? null : value.strip();
    }
}
