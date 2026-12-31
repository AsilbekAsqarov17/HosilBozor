package uz.hosil.bozor.notification.internal;

import org.springframework.boot.context.properties.ConfigurationProperties;

/** The token comes from @BotFather in Telegram and is a secret. It is not the token that sends sign-in codes. */
@ConfigurationProperties("hosil.bot")
record BotProperties(String url, String token) {

    boolean enabled() {
        return token != null && !token.isBlank();
    }
}
