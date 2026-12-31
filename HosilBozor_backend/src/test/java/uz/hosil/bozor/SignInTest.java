package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;

class SignInTest extends ApiTest {

    private Answer request(String phone) {
        return post("/auth/otp/request", null, Map.of("phone", phone));
    }

    private Answer verify(String phone, String code) {
        return post("/auth/otp/verify", null, Map.of("phone", phone, "code", code));
    }

    private Answer refresh(String token) {
        return post("/auth/token/refresh", null, Map.of("refreshToken", token));
    }

    private String wrong(String code) {
        return code.equals("000000") ? "000001" : "000000";
    }

    @Test
    void firstSignInCreatesOneAccountThatIsKept() {
        String phone = newPhone();
        assertThat(request("998 " + phone.substring(4, 6) + " " + phone.substring(6)).status()).isEqualTo(202);
        Answer first = verify(phone, sender.codeFor(phone));
        assertThat(first.status()).isEqualTo(200);
        Answer me = get("/me", first.text("accessToken"));
        assertThat(me.text("phone")).isEqualTo(phone);

        clock.forward(Duration.ofMinutes(2));
        Answer again = get("/me", signIn(phone).text("accessToken"));
        assertThat(again.text("id")).isEqualTo(me.text("id"));
    }

    @Test
    void codeWorksOnceAndExpires() {
        String phone = newPhone();
        request(phone);
        String code = sender.codeFor(phone);
        assertThat(verify(phone, code).status()).isEqualTo(200);
        assertThat(verify(phone, code).code()).isEqualTo("invalid_code");

        clock.forward(Duration.ofMinutes(2));
        request(phone);
        clock.forward(Duration.ofMinutes(6));
        assertThat(verify(phone, sender.codeFor(phone)).code()).isEqualTo("invalid_code");
    }

    @Test
    void wrongAttemptsAreCountedAndThenBlocked() {
        String phone = newPhone();
        request(phone);
        String code = sender.codeFor(phone);
        for (int i = 0; i < 5; i++) {
            assertThat(verify(phone, wrong(code)).code()).isEqualTo("invalid_code");
        }
        Answer blocked = verify(phone, code);
        assertThat(blocked.status()).isEqualTo(429);
        assertThat(blocked.code()).isEqualTo("too_many_attempts");
    }

    @Test
    void codeRequestsAreLimitedPerPhone() {
        String phone = newPhone();
        assertThat(request(phone).status()).isEqualTo(202);
        assertThat(request(phone).code()).isEqualTo("code_requested_too_soon");
        for (int i = 0; i < 4; i++) {
            clock.forward(Duration.ofSeconds(61));
            assertThat(request(phone).status()).isEqualTo(202);
        }
        clock.forward(Duration.ofSeconds(61));
        assertThat(request(phone).code()).isEqualTo("too_many_codes");
    }

    @Test
    void codeRequestsAreLimitedPerAddress() {
        Answer last = null;
        for (int i = 0; i < 31; i++) {
            last = call(HttpMethod.POST, "/auth/otp/request", null, Map.of("phone", newPhone()), "uz", "192.0.2.7");
        }
        assertThat(last.code()).isEqualTo("too_many_codes");
    }

    @Test
    void parallelRequestsSendOnlyOneCode() throws Exception {
        String phone = newPhone();
        Callable<Integer> ask = () -> request(phone).status();
        try (var pool = Executors.newFixedThreadPool(4)) {
            List<Integer> results = pool.invokeAll(List.of(ask, ask, ask, ask)).stream()
                    .map(future -> future.resultNow()).toList();
            assertThat(results).containsOnlyOnce(202);
        }
    }

    @Test
    void failedSendingStillCountsTowardsTheLimits() {
        String phone = newPhone();
        sender.failFor = phone;
        Answer failed = request(phone);
        sender.failFor = null;
        assertThat(failed.status()).isEqualTo(503);
        assertThat(failed.text("message")).startsWith("Kod yuborilmadi");
        assertThat(request(phone).code()).isEqualTo("code_requested_too_soon");
        assertThat(verify(phone, sender.codeFor(phone)).status()).as("the code arrived after all").isEqualTo(200);
    }

    @Test
    void refreshReplacesTheTokenAndLateReuseEndsTheSession() {
        String first = signIn(newPhone()).text("refreshToken");
        String second = refresh(first).text("refreshToken");
        assertThat(second).isNotEmpty().isNotEqualTo(first);

        assertThat(refresh(first).status()).as("quick repeat after a lost answer").isEqualTo(200);

        clock.forward(Duration.ofMinutes(2));
        assertThat(refresh(first).code()).isEqualTo("session_expired");
        assertThat(refresh(second).code()).as("the whole session ends").isEqualTo("session_expired");
    }

    @Test
    void signingOutEndsTheSession() {
        String token = signIn(newPhone()).text("refreshToken");
        assertThat(post("/auth/logout", null, Map.of("refreshToken", token)).status()).isEqualTo(204);
        assertThat(refresh(token).status()).isEqualTo(401);
    }

    @Test
    void accessTokenExpires() {
        String token = newUser();
        clock.forward(Duration.ofMinutes(16));
        assertThat(get("/me", token).status()).isEqualTo(401);
    }

    @Test
    void blockedAccountCannotSignInOrRefresh() {
        String phone = newPhone();
        String token = signIn(phone).text("refreshToken");
        db.sql("UPDATE app_user SET active = false WHERE phone = :phone").param("phone", phone).update();
        assertThat(refresh(token).status()).isEqualTo(401);
        clock.forward(Duration.ofMinutes(2));
        assertThat(signIn(phone).status()).isEqualTo(403);
    }

    @Test
    void codesAndTokensAreNotStoredAsTheyAre() {
        String phone = newPhone();
        String token = signIn(phone).text("refreshToken");
        assertThat(db.sql("SELECT code_hash FROM sign_in_code WHERE phone = :p").param("p", phone)
                .query(String.class).single()).isNotEqualTo(sender.codeFor(phone));
        assertThat(db.sql("SELECT count(*) FROM refresh_token WHERE token_hash = :t").param("t", token)
                .query(Integer.class).single()).isZero();
    }

    @Test
    void profileCanBeChanged() {
        String token = newUser();
        patch("/me", token, Map.of("name", "  Dilnoza ", "language", "ru"));
        Answer me = get("/me", token);
        assertThat(me.text("name")).isEqualTo("Dilnoza");
        assertThat(me.text("language")).isEqualTo("ru");
        assertThat(patch("/me", token, Map.of("language", "en")).status()).isEqualTo(422);
    }

    @Test
    void errorsUseTheLanguageOfTheApp() {
        assertThat(get("/me", null).status()).isEqualTo(401);
        assertThat(get("/me", null).text("message")).isEqualTo("Davom etish uchun kiring.");
        Answer russian = call(HttpMethod.POST, "/auth/otp/request", null, Map.of("phone", "123"), "ru", "127.0.0.1");
        assertThat(russian.code()).isEqualTo("invalid_phone");
        assertThat(russian.text("message")).startsWith("Введите");
        Answer missing = post("/auth/otp/request", null, Map.of());
        assertThat(missing.status()).isEqualTo(422);
        assertThat(missing.body().path("fields").path("phone").asString()).isEqualTo("To‘ldirilishi shart.");
    }

    @Test
    void withoutABotTheAppHidesTelegramMessages() {
        String token = newUser();
        assertThat(get("/me/telegram", token).body().path("available").asBoolean(true)).isFalse();
        assertThat(post("/me/telegram/invite", token, null).code()).isEqualTo("telegram_unavailable");
    }
}
