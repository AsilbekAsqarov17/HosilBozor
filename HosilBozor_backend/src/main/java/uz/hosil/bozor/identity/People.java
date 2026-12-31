package uz.hosil.bozor.identity;

import java.util.UUID;

/** What other modules may ask about people. */
public interface People {

    /** The name is empty until the person adds one. */
    record Contact(String name, String phone) {
    }

    /** Show this only to someone who may see the person's phone number. */
    Contact contact(UUID userId);

    /** The language to write to the person in, "uz" or "ru". */
    String language(UUID userId);
}
