package uz.hosil.bozor;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.testcontainers.postgresql.PostgreSQLContainer;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import uz.hosil.bozor.identity.CodeSender;
import uz.hosil.bozor.shared.ApiException;

/** Runs the whole backend against a real PostgreSQL database in Docker. */
@SpringBootTest(properties = {
        "hosil.auth.secret=test-secret-that-is-longer-than-32-bytes",
        "hosil.auth.codes-per-address-per-hour=30",
        // Wins over a real token on this computer, so that tests never write to real people.
        "hosil.telegram.token=false",
        "hosil.bot.token=",
        "hosil.bot.send-every=50ms",
        "hosil.orders.expiry-check-every=100ms",
        "hosil.photos.folder=target/test-photos"})
@AutoConfigureMockMvc
@Import(ApiTest.Setup.class)
abstract class ApiTest {

    @TestConfiguration(proxyBeanMethods = false)
    static class Setup {

        @Bean
        @ServiceConnection
        PostgreSQLContainer postgres() {
            return new PostgreSQLContainer("postgres:17-alpine");
        }

        @Bean
        @Primary
        TestClock testClock() {
            return new TestClock();
        }

        @Bean
        FakeSender sender() {
            return new FakeSender();
        }
    }

    static class FakeSender implements CodeSender {

        private final Map<String, String> codes = new ConcurrentHashMap<>();
        volatile String failFor;

        @Override
        public void send(String phone, String code) {
            codes.put(phone, code);
            if (phone.equals(failFor)) {
                throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "code_not_sent");
            }
        }

        String codeFor(String phone) {
            return codes.get(phone);
        }
    }

    static class TestClock extends Clock {

        private volatile Duration moved = Duration.ZERO;

        void forward(Duration time) {
            moved = moved.plus(time);
        }

        void reset() {
            moved = Duration.ZERO;
        }

        @Override
        public Instant instant() {
            return Instant.now().plus(moved);
        }

        @Override
        public ZoneId getZone() {
            return ZoneOffset.UTC;
        }

        @Override
        public Clock withZone(ZoneId zone) {
            return this;
        }
    }

    record Answer(int status, JsonNode body) {

        String code() {
            return body.path("code").asString();
        }

        String text(String field) {
            return body.path(field).asString();
        }
    }

    private static final AtomicInteger NEXT = new AtomicInteger(1);

    @Autowired
    MockMvc mvc;
    @Autowired
    JsonMapper json;
    @Autowired
    JdbcClient db;
    @Autowired
    FakeSender sender;
    @Autowired
    TestClock clock;

    @BeforeEach
    void resetClock() {
        clock.reset();
    }

    static String newPhone() {
        return "+99890%07d".formatted(NEXT.getAndIncrement());
    }

    Answer get(String path, String token) {
        return call(HttpMethod.GET, path, token, null, "uz", "127.0.0.1");
    }

    Answer post(String path, String token, Object body) {
        return call(HttpMethod.POST, path, token, body, "uz", "10.0.0." + NEXT.getAndIncrement() % 250);
    }

    Answer patch(String path, String token, Object body) {
        return call(HttpMethod.PATCH, path, token, body, "uz", "127.0.0.1");
    }

    Answer call(HttpMethod method, String path, String token, Object body, String language, String address) {
        return call(method, path, token, body, language, address, Map.of());
    }

    Answer call(HttpMethod method, String path, String token, Object body, String language, String address,
                Map<String, String> headers) {
        try {
            MockHttpServletRequestBuilder request = request(method, java.net.URI.create("/api/v1" + path))
                    .header("Accept-Language", language)
                    .with(raw -> {
                        raw.setRemoteAddr(address);
                        return raw;
                    });
            headers.forEach(request::header);
            if (token != null) {
                request.header("Authorization", "Bearer " + token);
            }
            if (body != null) {
                request.contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body));
            }
            var response = mvc.perform(request).andReturn().getResponse();
            String text = response.getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
            return new Answer(response.getStatus(), json.readTree(text.isEmpty() ? "{}" : text));
        } catch (Exception problem) {
            throw new AssertionError(problem);
        }
    }

    Answer signIn(String phone) {
        post("/auth/otp/request", null, Map.of("phone", phone));
        return post("/auth/otp/verify", null, Map.of("phone", phone, "code", sender.codeFor(phone)));
    }

    String newUser() {
        return signIn(newPhone()).text("accessToken");
    }

    String newStaff() {
        String phone = newPhone();
        signIn(phone);
        db.sql("UPDATE app_user SET role = 'STAFF' WHERE phone = :phone").param("phone", phone).update();
        clock.forward(Duration.ofMinutes(2));
        String token = signIn(phone).text("accessToken");
        clock.reset();
        return token;
    }

    /** Listings and everything that depends on them, such as orders. */
    void clearMarket() {
        db.sql("TRUNCATE listing CASCADE").update();
    }

    String newFarm(String owner, String name, String region) {
        return post("/farms", owner, Map.of("name", name, "region", region, "district", "Urgut",
                "pickupPoint", "Bozor yoni")).text("id");
    }
}
