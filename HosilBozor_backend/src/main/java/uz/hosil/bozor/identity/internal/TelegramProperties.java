package uz.hosil.bozor.identity.internal;

import org.springframework.boot.context.properties.ConfigurationProperties;

/** The token comes from gateway.telegram.org and is a secret. */
@ConfigurationProperties("hosil.telegram")
record TelegramProperties(String gatewayUrl, String token) {
}
