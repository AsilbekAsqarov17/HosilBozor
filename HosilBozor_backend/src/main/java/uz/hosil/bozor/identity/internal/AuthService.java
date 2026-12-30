package uz.hosil.bozor.identity.internal;

import java.time.Clock;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.hosil.bozor.identity.CodeSender;
import uz.hosil.bozor.shared.ApiException;

@Service
class AuthService {

    private final SignInCodes codes;
    private final CodeSender sender;
    private final Sessions sessions;
    private final AppUserRepository users;
    private final Clock clock;

    AuthService(SignInCodes codes, CodeSender sender, Sessions sessions, AppUserRepository users, Clock clock) {
        this.codes = codes;
        this.sender = sender;
        this.sessions = sessions;
        this.users = users;
        this.clock = clock;
    }

    /** Sends only after the code is saved, so a slow provider never holds up the database. */
    void requestCode(String rawPhone, String address) {
        String phone = PhoneNumber.normalize(rawPhone);
        sender.send(phone, codes.create(phone, address));
    }

    /** Signs in, and creates the account on the first visit. */
    @Transactional(noRollbackFor = ApiException.class)
    Sessions.Tokens signIn(String rawPhone, String code) {
        String phone = PhoneNumber.normalize(rawPhone);
        codes.use(phone, code);
        AppUser user = users.findByPhone(phone)
                .orElseGet(() -> users.saveAndFlush(new AppUser(phone, clock.instant())));
        if (!user.active()) {
            throw new ApiException(HttpStatus.FORBIDDEN, "forbidden");
        }
        return sessions.start(user);
    }
}
