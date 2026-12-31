package uz.hosil.bozor.identity.internal;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.sun.net.httpserver.HttpServer;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import uz.hosil.bozor.identity.CodeSender;

/** Uses a small local server in place of Telegram, so no message is sent and nothing is charged. */
class TelegramCodeSenderTest {

    private static final AuthProperties AUTH = new AuthProperties("test-secret-that-is-longer-than-32-bytes",
            null, null, null, Duration.ofMinutes(5), 5, null, 5, 100);

    private HttpServer telegram;
    private int status = 200;
    private String reply = "{\"ok\":true,\"result\":{\"request_id\":\"1\",\"request_cost\":0.01}}";
    private String path;
    private String authorization;
    private String body;

    @BeforeEach
    void start() throws Exception {
        telegram = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        telegram.createContext("/", call -> {
            path = call.getRequestMethod() + " " + call.getRequestURI();
            authorization = call.getRequestHeaders().getFirst("Authorization");
            body = new String(call.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
            byte[] answer = reply.getBytes(StandardCharsets.UTF_8);
            call.getResponseHeaders().add("Content-Type", reply.startsWith("{") ? "application/json" : "text/html");
            call.sendResponseHeaders(status, answer.length);
            call.getResponseBody().write(answer);
            call.close();
        });
        telegram.start();
    }

    @AfterEach
    void stop() {
        telegram.stop(0);
    }

    private TelegramCodeSender sender() {
        return new TelegramCodeSender(new TelegramProperties(
                "http://" + telegram.getAddress().getHostString() + ":" + telegram.getAddress().getPort(), "secret"), AUTH);
    }

    private void assertRefused(String code) {
        assertThatThrownBy(() -> sender().send("+998901234567", "012345")).hasMessage(code);
    }

    @Test
    void sendsOurCodeWithItsLifetime() {
        sender().send("+998901234567", "012345");
        assertThat(path).isEqualTo("POST /sendVerificationMessage");
        assertThat(authorization).isEqualTo("Bearer secret");
        JsonNode sent = JsonMapper.shared().readTree(body);
        assertThat(sent.path("phone_number").asString()).isEqualTo("+998901234567");
        assertThat(sent.path("code").isString()).isTrue();
        assertThat(sent.path("code").asString()).isEqualTo("012345");
        assertThat(sent.path("ttl").asInt()).isEqualTo(300);
    }

    @Test
    void tellsThePersonWhenTheNumberIsTheProblem() {
        reply = "{\"ok\":false,\"error\":\"PHONE_NUMBER_INVALID\"}";
        assertRefused("telegram_not_found");
        status = 400;
        assertRefused("telegram_not_found");
    }

    @Test
    void ourOwnProblemsAreNotBlamedOnTheNumber() {
        reply = "{\"ok\":false,\"error\":\"ACCESS_TOKEN_INVALID\"}";
        assertRefused("code_not_sent");
        reply = "{\"ok\":false}";
        assertRefused("code_not_sent");
        reply = "<html>Bad gateway</html>";
        status = 502;
        assertRefused("code_not_sent");
        telegram.stop(0);
        assertRefused("code_not_sent");
    }

    @Test
    void tokenDecidesWhichSenderIsUsed() {
        ApplicationContextRunner app = new ApplicationContextRunner()
                // Hides a real token on this computer.
                .withPropertyValues("hosil.telegram.token=false")
                .withBean(AuthProperties.class, () -> AUTH)
                .withBean(TelegramProperties.class, () -> new TelegramProperties("http://localhost", "secret"))
                .withUserConfiguration(LocalCodeSender.class, TelegramCodeSender.class);
        ApplicationContextRunner local = app.withInitializer(
                context -> context.getEnvironment().addActiveProfile("local"));
        local.run(context -> assertThat(context.getBean(CodeSender.class)).isInstanceOf(LocalCodeSender.class));
        local.withPropertyValues("hosil.telegram.token=secret").run(
                context -> assertThat(context.getBean(CodeSender.class)).isInstanceOf(TelegramCodeSender.class));
        app.run(context -> assertThat(context).doesNotHaveBean(CodeSender.class));
    }
}
