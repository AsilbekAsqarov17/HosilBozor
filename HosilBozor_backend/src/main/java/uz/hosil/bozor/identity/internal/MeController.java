package uz.hosil.bozor.identity.internal;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.ApiException;
import uz.hosil.bozor.shared.Text;

@RestController
@RequestMapping("/api/v1/me")
class MeController {

    record Profile(UUID id, String phone, String name, String language, AppUser.Role role) {

        static Profile of(AppUser user) {
            return new Profile(user.getId(), user.phone(), user.name(), user.language(), user.role());
        }
    }

    /** Fields left out stay as they are. */
    record ProfileChange(@Size(max = 100) String name, @Pattern(regexp = "uz|ru") String language) {
    }

    private final AppUserRepository users;

    MeController(AppUserRepository users) {
        this.users = users;
    }

    @GetMapping
    Profile show(Authentication authentication) {
        return Profile.of(find(authentication));
    }

    @PatchMapping
    @Transactional
    Profile change(@Valid @RequestBody ProfileChange change, Authentication authentication) {
        AppUser user = find(authentication);
        if (change.name() != null) {
            user.rename(Text.clean(change.name()));
        }
        if (change.language() != null) {
            user.speak(change.language());
        }
        return Profile.of(user);
    }

    private AppUser find(Authentication authentication) {
        return users.findById(CurrentUser.id(authentication)).orElseThrow(ApiException::notFound);
    }
}
