package uz.hosil.bozor.notification;

import java.util.UUID;

/** Tells people what happened while they were away. */
public interface Notices {

    /**
     * Saves a message in the person's language, to be sent soon after. Call it inside the transaction that makes the
     * change, so that both happen or neither does. Does nothing for a person who has not connected Telegram.
     *
     * @param message a key in messages.properties
     * @param details fill the {0}, {1} places in the message
     */
    void tell(UUID personId, String message, String... details);
}
