package uz.hosil.bozor.notification.internal;

import java.net.http.HttpClient;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import tools.jackson.databind.JsonNode;

/** Talks to the Hosil bot's API (https://core.telegram.org/bots/api). */
@Component
class TelegramBot {

    /** Something a person wrote to the bot. The language is the one their Telegram uses, and may be empty. */
    record Heard(long updateId, long chatId, boolean privateChat, String text, String language) {
    }

    private static final Duration LISTEN = Duration.ofSeconds(25);

    private final BotProperties bot;
    private final RestClient quick;
    private final RestClient patient;
    private volatile String name;

    TelegramBot(BotProperties bot) {
        this.bot = bot;
        this.quick = client(bot, Duration.ofSeconds(10));
        this.patient = client(bot, LISTEN.plusSeconds(10));
    }

    private static RestClient client(BotProperties bot, Duration wait) {
        var http = new JdkClientHttpRequestFactory(HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build());
        http.setReadTimeout(wait);
        return RestClient.builder().requestFactory(http).baseUrl(bot.url()).build();
    }

    boolean enabled() {
        return bot.enabled();
    }

    /** The name in the bot's address, t.me/name. */
    String name() {
        if (name == null) {
            name = ask(quick, "getMe", Map.of()).path("username").asString();
        }
        return name;
    }

    void send(long chatId, String text) {
        ask(quick, "sendMessage", Map.of("chat_id", chatId, "text", text));
    }

    /** Waits until somebody writes, or for a while. Telegram then forgets everything before the update asked for. */
    List<Heard> listen(long fromUpdate) {
        JsonNode updates = ask(patient, "getUpdates", Map.of("offset", fromUpdate, "timeout", LISTEN.toSeconds(),
                "allowed_updates", List.of("message")));
        List<Heard> heard = new ArrayList<>();
        for (JsonNode update : updates) {
            JsonNode message = update.path("message");
            heard.add(new Heard(update.path("update_id").asLong(), message.path("chat").path("id").asLong(),
                    "private".equals(message.path("chat").path("type").asString("")),
                    message.path("text").asString(""), message.path("from").path("language_code").asString("")));
        }
        return heard;
    }

    private JsonNode ask(RestClient client, String method, Map<String, Object> values) {
        JsonNode answer;
        int status;
        try {
            record Raw(int status, JsonNode body) {
            }
            Raw raw = client.post().uri("/bot{token}/{method}", bot.token(), method)
                    .contentType(MediaType.APPLICATION_JSON).body(values)
                    .exchange((request, response) ->
                            new Raw(response.getStatusCode().value(), response.bodyTo(JsonNode.class)));
            answer = raw.body();
            status = raw.status();
        } catch (RestClientException problem) {
            Throwable cause = problem.getMostSpecificCause();
            throw new BotProblem(method + ": " + cause.getClass().getSimpleName(), 0, null);
        }
        if (answer != null && answer.path("ok").asBoolean(false)) {
            return answer.path("result");
        }
        String why = answer == null ? "" : answer.path("description").asString("");
        long seconds = answer == null ? 0 : answer.path("parameters").path("retry_after").asLong(0);
        throw new BotProblem(method + ": " + status + " " + why, status,
                seconds > 0 ? Duration.ofSeconds(seconds) : null);
    }
}
