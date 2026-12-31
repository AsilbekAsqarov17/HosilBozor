package uz.hosil.bozor.identity.internal;

import java.util.UUID;
import org.springframework.stereotype.Service;
import uz.hosil.bozor.identity.People;
import uz.hosil.bozor.shared.ApiException;

@Service
class PeopleService implements People {

    private final AppUserRepository users;

    PeopleService(AppUserRepository users) {
        this.users = users;
    }

    @Override
    public Contact contact(UUID userId) {
        AppUser user = users.findById(userId).orElseThrow(ApiException::notFound);
        return new Contact(user.name(), user.phone());
    }

    @Override
    public String language(UUID userId) {
        return users.findById(userId).orElseThrow(ApiException::notFound).language();
    }
}
