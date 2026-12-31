package uz.hosil.bozor.notification.internal;

import java.util.Locale;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Component;

/** Messages in Russian for people who use it, and in Uzbek for everyone else. */
@Component
class Wording {

    private final MessageSource messages;

    Wording(MessageSource messages) {
        this.messages = messages;
    }

    String in(String language, String message, String... details) {
        return messages.getMessage(message, details, Locale.of("ru".equals(language) ? "ru" : "uz"));
    }
}
