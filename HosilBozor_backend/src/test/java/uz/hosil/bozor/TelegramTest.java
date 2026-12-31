package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicLong;
import java.util.function.BooleanSupplier;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Uses a small local server in place of Telegram, so no message is sent to anyone. */
class TelegramTest extends ApiTest {

    record Sent(long chat, String text) {
    }

    private static final List<Sent> SENT = new CopyOnWriteArrayList<>();
    private static final List<Map<String, Object>> WRITTEN = new CopyOnWriteArrayList<>();
    private static final AtomicLong CHATS = new AtomicLong(100);
    private static final AtomicLong UPDATES = new AtomicLong(1);
    /** What Telegram answers to messages instead of taking them. */
    private static volatile String refusal;

    @DynamicPropertySource
    static void telegram(DynamicPropertyRegistry properties) throws IOException {
        HttpServer server = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        server.setExecutor(Executors.newCachedThreadPool(task -> {
            Thread thread = new Thread(task, "fake-telegram");
            thread.setDaemon(true);
            return thread;
        }));
        server.createContext("/bottest-token/", TelegramTest::answer);
        server.start();
        properties.add("hosil.bot.url",
                () -> "http://" + server.getAddress().getHostString() + ":" + server.getAddress().getPort());
        properties.add("hosil.bot.token", () -> "test-token");
    }

    private static void answer(HttpExchange call) throws IOException {
        JsonNode asked = JsonMapper.shared().readTree(call.getRequestBody().readAllBytes());
        String method = call.getRequestURI().getPath().replaceFirst(".*/", "");
        int status = 200;
        String reply = "{\"ok\":true,\"result\":{}}";
        if (method.equals("getMe")) {
            reply = "{\"ok\":true,\"result\":{\"username\":\"hosil_test_bot\"}}";
        } else if (method.equals("sendMessage")) {
            if (refusal == null) {
                SENT.add(new Sent(asked.path("chat_id").asLong(), asked.path("text").asString()));
            } else {
                status = Integer.parseInt(refusal.substring(0, 3));
                reply = refusal.substring(4);
            }
        } else {
            long from = asked.path("offset").asLong();
            for (int i = 0; i < 10 && written(from).isEmpty(); i++) {
                pause();
            }
            reply = JsonMapper.shared().writeValueAsString(Map.of("ok", true, "result", written(from)));
        }
        byte[] bytes = reply.getBytes(StandardCharsets.UTF_8);
        call.getResponseHeaders().add("Content-Type", "application/json");
        call.sendResponseHeaders(status, bytes.length);
        call.getResponseBody().write(bytes);
        call.close();
    }

    private static List<Map<String, Object>> written(long from) {
        return WRITTEN.stream().filter(update -> (long) update.get("update_id") >= from).toList();
    }

    private static void pause() {
        try {
            Thread.sleep(20);
        } catch (InterruptedException stopped) {
            Thread.currentThread().interrupt();
        }
    }

    private static void waitFor(String what, BooleanSupplier done) {
        for (int i = 0; i < 500 && !done.getAsBoolean(); i++) {
            pause();
        }
        assertThat(done.getAsBoolean()).as(what).isTrue();
    }

    private static void write(long chat, String type, String text) {
        WRITTEN.add(Map.of("update_id", UPDATES.getAndIncrement(), "message", Map.of("text", text,
                "chat", Map.of("id", chat, "type", type), "from", Map.of("language_code", "ru"))));
    }

    private static List<String> sentTo(long chat) {
        return SENT.stream().filter(sent -> sent.chat() == chat).map(Sent::text).toList();
    }

    /** Writes to the bot and returns its answer. */
    private static String say(long chat, String text) {
        int before = sentTo(chat).size();
        write(chat, "private", text);
        waitFor("an answer to " + text, () -> sentTo(chat).size() > before);
        return sentTo(chat).get(before);
    }

    private String invite(String token) {
        String url = post("/me/telegram/invite", token, null).text("url");
        assertThat(url).startsWith("https://t.me/hosil_test_bot?start=");
        return "/start " + url.substring(url.indexOf('=') + 1);
    }

    private long connect(String token) {
        long chat = CHATS.getAndIncrement();
        say(chat, invite(token));
        assertThat(connected(token)).isTrue();
        return chat;
    }

    private boolean connected(String token) {
        return get("/me/telegram", token).body().path("connected").asBoolean();
    }

    /** The next message to a chat that already got this many. */
    private static String message(long chat, int number) {
        waitFor("message " + number, () -> sentTo(chat).size() > number);
        return sentTo(chat).get(number);
    }

    private int waiting() {
        return db.sql("SELECT count(*) FROM telegram_message").query(Integer.class).single();
    }

    private String farmer;
    private String farmerPhone;
    private String buyer;
    private String listing;
    private String business;

    @BeforeEach
    void market() {
        refusal = null;
        clearMarket();
        farmerPhone = newPhone();
        farmer = signIn(farmerPhone).text("accessToken");
        buyer = newUser();
        String farm = newFarm(farmer, "Zarafshon", "SAMARKAND");
        post("/staff/farms/" + farm + "/verify", newStaff(), null);
        listing = post("/listings", farmer, Map.of("farmId", farm, "categoryId", "potato", "title", "Kartoshka {0}",
                "pricePerKg", 5500, "availableKg", 9000, "minimumKg", 200, "stepKg", 50,
                "harvestDate", "2026-10-15")).text("id");
        business = post("/businesses", buyer, Map.of("name", "Oqtepa", "type", "RESTAURANT", "region",
                "TASHKENT_CITY", "address", "Chilonzor 5")).text("id");
    }

    private String place(String method) {
        Answer placed = call(HttpMethod.POST, "/orders", buyer, Map.of("businessId", business, "listingId", listing,
                "quantityKg", 1250, "pricePerKg", 5500, "deliveryMethod", method), "uz", "127.0.0.1",
                Map.of("Idempotency-Key", UUID.randomUUID().toString()));
        assertThat(placed.status()).as(placed.body().toString()).isEqualTo(201);
        return placed.text("id");
    }

    private void act(String token, String order, String action, String reason) {
        Answer done = post("/orders/" + order + "/" + action, token, reason == null ? null : Map.of("reason", reason));
        assertThat(done.status()).as(action + done.body()).isEqualTo(200);
    }

    @Test
    void aLinkConnectsOnePersonOnce() {
        assertThat(get("/me/telegram", null).status()).isEqualTo(401);
        assertThat(get("/me/telegram", farmer).body().path("available").asBoolean()).isTrue();
        assertThat(connected(farmer)).isFalse();
        String old = invite(farmer);
        String start = invite(farmer);
        long chat = CHATS.getAndIncrement();
        assertThat(say(chat, "Salom")).as("a stranger, in their Telegram's language").contains("подключите Telegram");
        assertThat(say(chat, old)).as("replaced by a newer link").contains("устарела");
        assertThat(say(chat, start)).as("in the language of the app").startsWith("Tayyor!");
        assertThat(connected(farmer)).isTrue();
        assertThat(connected(buyer)).isFalse();
        assertThat(say(chat, start)).as("pressing Start twice").startsWith("Telegram ulangan");
        long other = CHATS.getAndIncrement();
        assertThat(say(other, start)).as("somebody else with the used link").contains("устарела");

        String late = invite(buyer);
        clock.forward(Duration.ofMinutes(16));
        assertThat(say(other, late)).contains("устарела");
        clock.reset();
        assertThat(connected(buyer)).isFalse();
    }

    @Test
    void bothSidesHearAboutEachChangeInTheirLanguage() {
        patch("/me", buyer, Map.of("language", "ru"));
        long farm = connect(farmer);
        long shop = connect(buyer);

        String order = place("PICKUP");
        assertThat(message(farm, 1)).contains("Yangi buyurtma: Kartoshka {0}, 1\u00A0250 kg, 6\u00A0875\u00A0000 so‘m.",
                "Xaridor: Oqtepa.").doesNotContain("+998");
        act(farmer, order, "accept", null);
        assertThat(message(shop, 1)).contains("Zarafshon: ваш заказ принят", "1\u00A0250 кг").doesNotContain("+998");
        act(farmer, order, "ready", null);
        assertThat(message(shop, 2)).contains("можно забирать");
        act(buyer, order, "receive", null);
        assertThat(message(farm, 2)).contains("Xaridor mahsulotni oldi");

        order = place("FARMER_DELIVERY");
        message(farm, 3);
        act(farmer, order, "accept", null);
        message(shop, 3);
        act(farmer, order, "dispatch", null);
        assertThat(message(shop, 4)).contains("в пути");
        act(farmer, order, "cancel", "Yomg‘ir {1}");
        assertThat(message(shop, 5)).contains("хозяйство отменило заказ", "Причина: Yomg‘ir {1}");

        order = place("PICKUP");
        message(farm, 4);
        act(farmer, order, "decline", null);
        assertThat(message(shop, 6)).contains("отклонён").doesNotContain("Причина");
        order = place("PICKUP");
        message(farm, 5);
        act(farmer, order, "decline", "Tugadi");
        assertThat(message(shop, 7)).contains("отклонён", "Причина: Tugadi");
        order = place("PICKUP");
        message(farm, 6);
        act(buyer, order, "cancel", "Reja");
        assertThat(message(farm, 7)).contains("Xaridor buyurtmani bekor qildi", "Sabab: Reja");

        order = place("PICKUP");
        message(farm, 8);
        db.sql("UPDATE purchase_order SET answer_by = now() - interval '1 minute' WHERE id = :id")
                .param("id", UUID.fromString(order)).update();
        assertThat(message(farm, 9)).contains("Javob berish muddati tugadi");
        assertThat(message(shop, 8)).contains("не ответило вовремя");
        assertThat(sentTo(farm)).as("nobody hears about their own actions").hasSize(10);
        assertThat(sentTo(shop)).hasSize(9);
    }

    @Test
    void nothingIsSavedForPeopleWithoutTelegram() {
        int before = SENT.size();
        place("PICKUP");
        assertThat(waiting()).isZero();
        assertThat(SENT).hasSize(before);
    }

    @Test
    void anOutageDelaysMessagesButLosesNothing() {
        long farm = connect(farmer);
        refusal = "502 {\"ok\":false,\"error_code\":502,\"description\":\"Bad Gateway\"}";
        place("PICKUP");
        waitFor("a failed try", () -> db.sql("SELECT coalesce(max(tries), 0) FROM telegram_message")
                .query(Integer.class).single() > 0);
        assertThat(connected(farmer)).isTrue();
        refusal = null;
        assertThat(sentTo(farm)).hasSize(1);
        clock.forward(Duration.ofMinutes(1));
        assertThat(message(farm, 1)).contains("Yangi buyurtma");
        waitFor("nothing left", () -> waiting() == 0);
        assertThat(sentTo(farm)).hasSize(2);
    }

    @Test
    void waitsAsLongAsTelegramAsks() {
        connect(farmer);
        refusal = "429 {\"ok\":false,\"error_code\":429,\"description\":\"Too Many Requests\","
                + "\"parameters\":{\"retry_after\":600}}";
        place("PICKUP");
        waitFor("a failed try", () -> db.sql("SELECT coalesce(max(tries), 0) FROM telegram_message")
                .query(Integer.class).single() > 0);
        assertThat(db.sql("SELECT next_try_at > now() + interval '9 minutes' FROM telegram_message")
                .query(Boolean.class).single()).isTrue();
        db.sql("DELETE FROM telegram_message").update();
    }

    @Test
    void messagesStopForSomeoneWhoWantsNoMore() {
        long chat = connect(farmer);
        String order = place("PICKUP");
        message(chat, 1);
        assertThat(say(chat, "/stop")).startsWith("Xabarlar to‘xtatildi");
        assertThat(connected(farmer)).isFalse();

        connect(farmer);
        Answer off = call(HttpMethod.DELETE, "/me/telegram", farmer, null, "uz", "127.0.0.1");
        assertThat(off.body().path("connected").asBoolean(true)).isFalse();

        connect(buyer);
        refusal = "403 {\"ok\":false,\"error_code\":403,\"description\":\"Forbidden: bot was blocked by the user\"}";
        act(farmer, order, "accept", null);
        waitFor("a blocked bot disconnects", () -> !connected(buyer));
        waitFor("nothing left", () -> waiting() == 0);
    }

    @Test
    void groupsCannotBeConnected() {
        long group = CHATS.getAndIncrement();
        String start = invite(farmer);
        write(group, "group", start);
        say(CHATS.getAndIncrement(), "Salom"); // Answered after the group's message was read.
        assertThat(sentTo(group)).isEmpty();
        assertThat(connected(farmer)).isFalse();
    }
}
