package uz.hosil.bozor.shared;

import java.util.Locale;
import java.util.Map;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Component;

/** Builds errors in Russian when the app asks for it, and in Uzbek otherwise. */
@Component
public class ApiErrors {

    private static final Locale UZBEK = Locale.of("uz");
    private static final Locale RUSSIAN = Locale.of("ru");

    private final MessageSource messages;

    ApiErrors(MessageSource messages) {
        this.messages = messages;
    }

    public ApiError create(String code, Map<String, String> fields, Locale requested) {
        return new ApiError(code, message(code, requested), fields);
    }

    String message(String key, Locale requested) {
        boolean russian = requested != null && "ru".equals(requested.getLanguage());
        return messages.getMessage(key, null, russian ? RUSSIAN : UZBEK);
    }
}
