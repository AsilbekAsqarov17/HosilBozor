package uz.hosil.bozor.identity.internal;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import uz.hosil.bozor.identity.CodeSender;
import uz.hosil.bozor.shared.ApiException;

/**
 * Sends codes through Telegram Gateway (https://core.telegram.org/gateway/api). Used whenever a token is set, also
 * on a developer's computer. Logs never include the phone number or the code.
 */
@Component
@Primary
@ConditionalOnProperty("hosil.telegram.token")
class TelegramCodeSender implements CodeSender {

    private record Reply(boolean ok, String error) {
    }

    private static final Logger log = LoggerFactory.getLogger(TelegramCodeSender.class);

    private final RestClient gateway;
    private final long codeSeconds;

    TelegramCodeSender(TelegramProperties telegram, AuthProperties auth) {
        if (telegram.token().isBlank()) {
            throw new IllegalArgumentException("HOSIL_TELEGRAM_TOKEN is empty");
        }
        JdkClientHttpRequestFactory http = new JdkClientHttpRequestFactory(
                HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build());
        http.setReadTimeout(Duration.ofSeconds(10));
        this.gateway = RestClient.builder().requestFactory(http).baseUrl(telegram.gatewayUrl())
                .defaultHeader("Authorization", "Bearer " + telegram.token()).build();
        this.codeSeconds = auth.codeTtl().toSeconds();
    }

    @Override
    public void send(String phone, String code) {
        Reply reply;
        try {
            // Telegram refunds the fee if the message is not delivered before the code expires.
            reply = gateway.post().uri("/sendVerificationMessage").contentType(MediaType.APPLICATION_JSON)
                    .body(Map.of("phone_number", phone, "code", code, "ttl", codeSeconds))
                    .exchange((request, response) -> response.bodyTo(Reply.class));
        } catch (RestClientException problem) {
            log.error("Telegram Gateway did not answer properly", problem);
            throw notSent();
        }
        if (reply != null && reply.ok()) {
            return;
        }
        String error = reply == null ? null : reply.error();
        // Telegram does not list its error names. Those about the number start with PHONE_NUMBER.
        if (error != null && error.startsWith("PHONE_NUMBER")) {
            log.info("Telegram Gateway cannot reach a number: {}", error);
            throw ApiException.invalid("telegram_not_found");
        }
        log.error("Telegram Gateway refused to send a code: {}", error);
        throw notSent();
    }

    private static ApiException notSent() {
        return new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "code_not_sent");
    }
}
