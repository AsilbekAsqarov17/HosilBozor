package uz.hosil.bozor.farm.internal;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.Region;

@RestController
@RequestMapping("/api/v1")
class FarmController {

    private static final String NOT_BLANK = "(?s).*\\S.*";

    record NewFarm(
            @NotBlank @Size(max = 120) String name,
            @NotNull Region region,
            @NotBlank @Size(max = 80) String district,
            @NotBlank @Size(max = 200) String pickupPoint) {
    }

    /** Fields left out stay as they are. */
    record FarmChange(
            @Pattern(regexp = NOT_BLANK) @Size(max = 120) String name,
            Region region,
            @Pattern(regexp = NOT_BLANK) @Size(max = 80) String district,
            @Pattern(regexp = NOT_BLANK) @Size(max = 200) String pickupPoint) {
    }

    record Rejection(@NotBlank @Size(max = 300) String reason) {
    }

    record PublicFarm(UUID id, String name, Region region, String district) {
    }

    record FullFarm(UUID id, String name, Region region, String district, String pickupPoint,
                    Farm.Status status, String rejectionReason) {

        static FullFarm of(Farm farm) {
            return new FullFarm(farm.id(), farm.name(), farm.region(), farm.district(), farm.pickupPoint(),
                    farm.status(), farm.rejectionReason());
        }
    }

    private final FarmService farms;

    FarmController(FarmService farms) {
        this.farms = farms;
    }

    @PostMapping("/farms")
    @ResponseStatus(HttpStatus.CREATED)
    FullFarm create(@Valid @RequestBody NewFarm farm, Authentication authentication) {
        return FullFarm.of(farms.create(farm.name().strip(), farm.region(), farm.district().strip(),
                farm.pickupPoint().strip(), CurrentUser.id(authentication)));
    }

    @GetMapping("/me/farms")
    List<FullFarm> mine(Authentication authentication) {
        return farms.ofMember(CurrentUser.id(authentication)).stream().map(FullFarm::of).toList();
    }

    /** Members and staff see everything. Everyone else sees only the public part of a verified farm. */
    @GetMapping("/farms/{id}")
    Record show(@PathVariable UUID id, Authentication authentication) {
        Farm farm = farms.find(id);
        UUID userId = CurrentUser.idOrNull(authentication);
        if (CurrentUser.isStaff(authentication) || (userId != null && farms.isMember(id, userId))) {
            return FullFarm.of(farm);
        }
        if (farm.status() != Farm.Status.VERIFIED) {
            throw ApiException.notFound();
        }
        return new PublicFarm(farm.id(), farm.name(), farm.region(), farm.district());
    }

    @PatchMapping("/farms/{id}")
    FullFarm change(@PathVariable UUID id, @Valid @RequestBody FarmChange change, Authentication authentication) {
        return FullFarm.of(farms.change(id, CurrentUser.id(authentication), strip(change.name()), change.region(),
                strip(change.district()), strip(change.pickupPoint())));
    }

    @GetMapping("/staff/farms")
    List<FullFarm> forReview(@RequestParam(defaultValue = "PENDING") Farm.Status status,
                             @RequestParam(defaultValue = "0") @Min(0) @Max(1000) int page,
                             @RequestParam(defaultValue = "50") @Min(1) @Max(100) int size) {
        return farms.withStatus(status, page, size).stream().map(FullFarm::of).toList();
    }

    @PostMapping("/staff/farms/{id}/verify")
    FullFarm verify(@PathVariable UUID id, Authentication authentication) {
        return FullFarm.of(farms.verify(id, CurrentUser.id(authentication)));
    }

    @PostMapping("/staff/farms/{id}/reject")
    FullFarm reject(@PathVariable UUID id, @Valid @RequestBody Rejection rejection, Authentication authentication) {
        return FullFarm.of(farms.reject(id, rejection.reason().strip(), CurrentUser.id(authentication)));
    }

    private static String strip(String value) {
        return value == null ? null : value.strip();
    }
}
