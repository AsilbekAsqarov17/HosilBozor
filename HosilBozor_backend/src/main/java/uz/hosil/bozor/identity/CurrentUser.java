package uz.hosil.bozor.identity;

import java.util.UUID;
import org.springframework.security.core.Authentication;

/** Reads who is signed in from the access token. */
public final class CurrentUser {

    private CurrentUser() {
    }

    public static UUID id(Authentication authentication) {
        return UUID.fromString(authentication.getName());
    }

    /** Null when nobody is signed in. */
    public static UUID idOrNull(Authentication authentication) {
        return authentication == null ? null : id(authentication);
    }

    public static boolean isStaff(Authentication authentication) {
        return authentication != null && authentication.getAuthorities().stream()
                .anyMatch(authority -> "ROLE_STAFF".equals(authority.getAuthority()));
    }
}
