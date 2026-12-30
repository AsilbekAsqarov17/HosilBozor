package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;

class OrderTest extends ApiTest {

    private String farmer;
    private String farmerPhone;
    private String buyer;
    private String buyerPhone;
    private String staff;
    private String farm;
    private String listing;
    private String business;

    /** 1000 kg of potatoes at 5500.55 per kg, sold from 200 kg in steps of 50 kg. */
    @BeforeEach
    void market() {
        clearMarket();
        farmerPhone = newPhone();
        farmer = signIn(farmerPhone).text("accessToken");
        buyerPhone = newPhone();
        buyer = signIn(buyerPhone).text("accessToken");
        staff = newStaff();
        farm = newFarm(farmer, "Zarafshon", "SAMARKAND");
        post("/staff/farms/" + farm + "/verify", staff, null);
        listing = newListing(farm, farmer);
        business = newBusiness(buyer);
    }

    private String newListing(String farmId, String owner) {
        return post("/listings", owner, Map.of("farmId", farmId, "categoryId", "potato", "title", "Kartoshka",
                "pricePerKg", 5500.55, "availableKg", 1000, "minimumKg", 200, "stepKg", 50,
                "harvestDate", "2026-10-15")).text("id");
    }

    private String newBusiness(String owner) {
        return post("/businesses", owner, Map.of("name", "Oqtepa", "type", "RESTAURANT", "region", "TASHKENT_CITY",
                "address", "Chilonzor 5")).text("id");
    }

    private Map<String, Object> pickup(int kg) {
        return new HashMap<>(Map.of("businessId", business, "listingId", listing, "quantityKg", kg,
                "pricePerKg", 5500.55, "deliveryMethod", "PICKUP"));
    }

    private Map<String, Object> with(Map<String, Object> order, String field, Object value) {
        order.put(field, value);
        return order;
    }

    private Answer place(String token, UUID key, Map<String, Object> order) {
        return call(HttpMethod.POST, "/orders", token, order, "uz", "127.0.0.1",
                Map.of("Idempotency-Key", key.toString()));
    }

    private Answer place(Map<String, Object> order) {
        return place(buyer, UUID.randomUUID(), order);
    }

    private String placed(int kg) {
        Answer answer = place(pickup(kg));
        assertThat(answer.status()).as(answer.body().toString()).isEqualTo(201);
        return answer.text("id");
    }

    private Answer act(String token, String order, String action) {
        return post("/orders/" + order + "/" + action, token,
                action.equals("cancel") ? Map.of("reason", "Reja o‘zgardi") : null);
    }

    private int stock() {
        return db.sql("SELECT available_kg FROM listing WHERE id = :id").param("id", UUID.fromString(listing))
                .query(Integer.class).single();
    }

    private int count(String table) {
        return db.sql("SELECT count(*) FROM " + table).query(Integer.class).single();
    }

    private String state(String order) {
        return db.sql("SELECT state FROM purchase_order WHERE id = :id").param("id", UUID.fromString(order))
                .query(String.class).single();
    }

    private void makeOverdue(String order) {
        db.sql("UPDATE purchase_order SET answer_by = now() - interval '1 minute' WHERE id = :id")
                .param("id", UUID.fromString(order)).update();
    }

    private void waitUntilExpired(String order) throws InterruptedException {
        Instant end = Instant.now().plusSeconds(10);
        while (!state(order).equals("EXPIRED") && Instant.now().isBefore(end)) {
            Thread.sleep(50);
        }
        assertThat(state(order)).isEqualTo("EXPIRED");
    }

    private List<Answer> together(List<Callable<Answer>> requests) throws Exception {
        try (var pool = Executors.newFixedThreadPool(requests.size())) {
            List<Answer> answers = new ArrayList<>();
            for (var answer : pool.invokeAll(requests)) {
                answers.add(answer.get());
            }
            return answers;
        }
    }

    @Test
    void pickupOrderGoesFromPlacedToCompleted() {
        Answer order = place(pickup(250));
        assertThat(order.status()).isEqualTo(201);
        assertThat(order.text("state")).isEqualTo("PLACED");
        assertThat(order.text("side")).isEqualTo("BUYER");
        assertThat(order.body().path("total").decimalValue()).isEqualByComparingTo("1375137.50");
        assertThat(order.body().path("delivery").path("pickupPlace").asString()).isEqualTo("Bozor yoni");
        assertThat(Duration.between(Instant.parse(order.text("createdAt")), Instant.parse(order.text("answerBy"))))
                .isEqualTo(Duration.ofHours(24));
        assertThat(stock()).isEqualTo(750);

        String id = order.text("id");
        assertThat(act(farmer, id, "accept").text("state")).isEqualTo("ACCEPTED");
        assertThat(act(farmer, id, "ready").body().path("delivery").path("state").asString())
                .isEqualTo("READY_FOR_PICKUP");
        Answer done = act(buyer, id, "receive");
        assertThat(done.text("state")).isEqualTo("COMPLETED");
        assertThat(done.body().path("delivery").path("state").asString()).isEqualTo("HANDED_OVER");
        assertThat(done.body().path("history").findValuesAsString("change"))
                .containsExactly("PLACED", "ACCEPTED", "READY_FOR_PICKUP", "COMPLETED");
        assertThat(stock()).as("sold stock does not come back").isEqualTo(750);
    }

    @Test
    void farmerDeliveryUsesTheGivenPlaceOrTheBusinessAddress() {
        Answer home = place(with(pickup(200), "deliveryMethod", "FARMER_DELIVERY"));
        assertThat(home.body().path("delivery").path("destination").asString()).isEqualTo("Chilonzor 5");
        Answer order = place(with(with(pickup(200), "deliveryMethod", "FARMER_DELIVERY"), "destination", " Ombor 2 "));
        assertThat(order.body().path("delivery").path("destination").asString()).isEqualTo("Ombor 2");

        String id = order.text("id");
        assertThat(act(farmer, id, "dispatch").code()).as("not accepted yet").isEqualTo("order_step_not_allowed");
        act(farmer, id, "accept");
        assertThat(act(farmer, id, "ready").code()).as("not a pickup").isEqualTo("order_step_not_allowed");
        assertThat(act(farmer, id, "dispatch").body().path("delivery").path("state").asString())
                .isEqualTo("ON_THE_WAY");
        assertThat(act(farmer, id, "dispatch").status()).isEqualTo(409);
    }

    @Test
    void buyerCanReceiveWhenTheFarmerForgotToMarkItReady() {
        String id = placed(200);
        act(farmer, id, "accept");
        assertThat(act(buyer, id, "receive").text("state")).isEqualTo("COMPLETED");
    }

    @Test
    void onlyAllowedQuantitiesCanBeOrdered() {
        for (int kg : new int[] {150, 210}) {
            Answer answer = place(pickup(kg));
            assertThat(answer.status()).as(kg + " kg").isEqualTo(422);
            assertThat(answer.code()).as(kg + " kg").isEqualTo("quantity_not_allowed");
            assertThat(answer.text("message")).contains("200 kg").contains("50 kg");
        }
        Answer tooMuch = place(pickup(1050));
        assertThat(tooMuch.status()).isEqualTo(409);
        assertThat(tooMuch.code()).isEqualTo("not_enough_stock");
        assertThat(tooMuch.text("message")).isEqualTo("Faqat 1000 kg qoldi.");
        assertThat(place(with(pickup(200), "quantityKg", 0)).body().path("fields").has("quantityKg")).isTrue();
        assertThat(stock()).isEqualTo(1000);
        assertThat(count("purchase_order")).isZero();
    }

    @Test
    void orderKeepsItsPriceAndAnOldPriceIsRefused() {
        String id = placed(200);
        patch("/listings/" + listing, farmer, Map.of("pricePerKg", 6000, "title", "Yangi nom"));
        Answer kept = get("/orders/" + id, buyer);
        assertThat(kept.body().path("pricePerKg").decimalValue()).isEqualByComparingTo("5500.55");
        assertThat(kept.text("productName")).isEqualTo("Kartoshka");
        assertThat(place(pickup(200)).code()).isEqualTo("price_changed");
        assertThat(place(with(pickup(200), "pricePerKg", 6000)).status()).isEqualTo(201);
    }

    @Test
    void listingMustBeOnSale() {
        patch("/listings/" + listing, farmer, Map.of("paused", true));
        assertThat(place(pickup(200)).code()).isEqualTo("listing_unavailable");
        patch("/listings/" + listing, farmer, Map.of("paused", false));
        String existing = placed(200);
        post("/staff/listings/" + listing + "/hide", staff, Map.of("reason", "Tekshiruv"));
        assertThat(place(pickup(200)).code()).isEqualTo("listing_unavailable");
        assertThat(act(farmer, existing, "accept").status()).as("existing orders continue").isEqualTo(200);

        String unverified = newListing(newFarm(farmer, "Yangi", "JIZZAKH"), farmer);
        assertThat(place(with(pickup(200), "listingId", unverified)).code()).isEqualTo("listing_unavailable");
        assertThat(place(with(pickup(200), "listingId", UUID.randomUUID())).status()).isEqualTo(404);
    }

    @Test
    void ordersNeedAnOwnBusinessAndAnotherPersonsFarm() {
        assertThat(place(farmer, UUID.randomUUID(), pickup(200)).status()).as("not their business").isEqualTo(404);
        Map<String, Object> own = with(pickup(200), "businessId", newBusiness(farmer));
        assertThat(place(farmer, UUID.randomUUID(), own).code()).isEqualTo("own_farm");
        assertThat(place(null, UUID.randomUUID(), pickup(200)).status()).isEqualTo(401);
        assertThat(stock()).isEqualTo(1000);
    }

    @Test
    void repeatedRequestReturnsTheFirstOrder() {
        UUID key = UUID.randomUUID();
        Answer first = place(buyer, key, pickup(1000));
        assertThat(first.status()).isEqualTo(201);
        Answer again = place(buyer, key, pickup(1000));
        assertThat(again.status()).as("even though stock has run out").isEqualTo(201);
        assertThat(again.text("id")).isEqualTo(first.text("id"));
        Answer different = place(buyer, key, pickup(200));
        assertThat(different.status()).isEqualTo(409);
        assertThat(different.code()).isEqualTo("repeat_key_used");
        assertThat(post("/orders", buyer, pickup(200)).status()).as("no key").isEqualTo(400);
        assertThat(count("purchase_order")).isEqualTo(1);
    }

    @Test
    void parallelRepeatsCreateOneOrder() throws Exception {
        UUID key = UUID.randomUUID();
        Callable<Answer> send = () -> place(buyer, key, pickup(200));
        List<Answer> answers = together(List.of(send, send, send, send));
        assertThat(answers).allMatch(answer -> answer.status() == 201);
        assertThat(answers.stream().map(answer -> answer.text("id")).distinct()).hasSize(1);
        assertThat(count("purchase_order")).isEqualTo(1);
        assertThat(stock()).isEqualTo(800);
    }

    @Test
    void parallelBuyersCannotBuyTheSameStock() throws Exception {
        List<Callable<Answer>> requests = new ArrayList<>();
        for (int i = 0; i < 6; i++) {
            String token = newUser();
            Map<String, Object> order = with(pickup(300), "businessId", newBusiness(token));
            requests.add(() -> place(token, UUID.randomUUID(), order));
        }
        List<Answer> answers = together(requests);
        assertThat(answers.stream().filter(answer -> answer.status() == 201)).hasSize(3);
        assertThat(answers.stream().filter(answer -> answer.status() != 201))
                .hasSize(3).allMatch(answer -> answer.code().equals("not_enough_stock"));
        assertThat(stock()).isEqualTo(100);
    }

    @Test
    void answersSentTogetherHaveOneWinner() throws Exception {
        for (int round = 0; round < 5; round++) {
            String id = placed(200);
            List<Answer> answers = together(List.of(() -> act(farmer, id, "decline"), () -> act(buyer, id, "cancel"),
                    () -> act(farmer, id, "decline"), () -> act(buyer, id, "cancel")));
            assertThat(answers.stream().filter(answer -> answer.status() == 200)).hasSize(1);
            assertThat(answers.stream().filter(answer -> answer.status() == 409)).hasSize(3);
            assertThat(stock()).as("returned once").isEqualTo(1000);

            String other = placed(200);
            List<Answer> mixed = together(List.of(() -> act(farmer, other, "accept"),
                    () -> act(farmer, other, "decline")));
            assertThat(mixed.stream().filter(answer -> answer.status() == 200)).hasSize(1);
            assertThat(stock()).isEqualTo(state(other).equals("ACCEPTED") ? 800 : 1000);
            if (state(other).equals("ACCEPTED")) {
                act(farmer, other, "cancel");
            }
        }
    }

    @Test
    void declineAndCancelReturnStockOnce() {
        String declined = placed(200);
        assertThat(post("/orders/" + declined + "/decline", farmer, Map.of("reason", "Tugadi")).text("state"))
                .isEqualTo("DECLINED");
        assertThat(act(farmer, declined, "decline").status()).isEqualTo(409);
        assertThat(stock()).isEqualTo(1000);

        String early = placed(200);
        assertThat(act(farmer, early, "cancel").code()).as("the farm declines instead")
                .isEqualTo("order_step_not_allowed");
        assertThat(act(buyer, early, "cancel").text("state")).isEqualTo("CANCELLED");
        assertThat(act(buyer, early, "cancel").status()).isEqualTo(409);

        for (String side : List.of(buyer, farmer)) {
            String accepted = placed(200);
            act(farmer, accepted, "accept");
            assertThat(post("/orders/" + accepted + "/cancel", side, Map.of("reason", " ")).status()).isEqualTo(422);
            Answer cancelled = act(side, accepted, "cancel");
            assertThat(cancelled.body().path("history").path(2).path("reason").asString()).isEqualTo("Reja o‘zgardi");
        }
        assertThat(stock()).isEqualTo(1000);
    }

    @Test
    void finishedOrdersCannotChange() {
        String completed = placed(200);
        assertThat(act(buyer, completed, "receive").status()).as("not accepted yet").isEqualTo(409);
        act(farmer, completed, "accept");
        act(buyer, completed, "receive");
        String cancelled = placed(200);
        act(buyer, cancelled, "cancel");
        String declined = placed(200);
        act(farmer, declined, "decline");
        for (String id : List.of(completed, cancelled, declined)) {
            String before = state(id);
            for (String action : List.of("accept", "decline", "ready", "dispatch")) {
                assertThat(act(farmer, id, action).status()).as(before + " " + action).isEqualTo(409);
            }
            for (String action : List.of("cancel", "receive")) {
                assertThat(act(buyer, id, action).status()).as(before + " " + action).isEqualTo(409);
            }
            assertThat(state(id)).isEqualTo(before);
        }
        assertThat(stock()).isEqualTo(800);
    }

    @Test
    void unansweredOrderExpiresAndReturnsStockOnce() throws Exception {
        String accepted = placed(200);
        act(farmer, accepted, "accept");
        makeOverdue(accepted);
        String unanswered = placed(300);
        assertThat(stock()).isEqualTo(500);
        makeOverdue(unanswered);
        assertThat(act(farmer, unanswered, "accept").code()).as("late accept").isEqualTo("order_expired");
        waitUntilExpired(unanswered);
        Thread.sleep(300); // Lets the check run again.
        assertThat(stock()).isEqualTo(800);
        assertThat(state(accepted)).as("accepted orders have no deadline").isEqualTo("ACCEPTED");
        assertThat(act(farmer, unanswered, "accept").code()).isEqualTo("order_expired");
        Answer seen = get("/orders/" + unanswered, buyer);
        assertThat(seen.body().path("history").path(1).path("side").asString()).isEqualTo("SYSTEM");
        assertThat(seen.body().path("history")).hasSize(2);
    }

    @Test
    void outsidersCannotSeeOrChangeAnOrderAndSidesKeepToTheirActions() {
        String id = placed(200);
        String stranger = newUser();
        assertThat(get("/orders/" + id, stranger).status()).isEqualTo(404);
        assertThat(get("/orders/" + id, null).status()).isEqualTo(401);
        for (String action : List.of("accept", "decline", "cancel", "ready", "dispatch", "receive")) {
            assertThat(act(stranger, id, action).status()).as(action).isEqualTo(404);
        }
        assertThat(act(buyer, id, "accept").status()).isEqualTo(403);
        assertThat(act(farmer, id, "receive").status()).isEqualTo(403);
        assertThat(state(id)).isEqualTo("PLACED");
    }

    @Test
    void phonesAreShownOnlyWhileTheOrderLinksBothSides() {
        assertThat(get("/listings/" + listing, buyer).body().toString()).doesNotContain(farmerPhone);
        String id = placed(200);
        assertThat(get("/orders/" + id, buyer).body().path("contact").path("phone").asString()).isEqualTo(farmerPhone);
        assertThat(get("/orders/" + id, farmer).body().path("contact").path("phone").asString()).isEqualTo(buyerPhone);
        act(farmer, id, "accept");
        assertThat(act(buyer, id, "receive").body().path("contact").path("phone").asString()).isEqualTo(farmerPhone);

        String cancelled = placed(200);
        assertThat(act(buyer, cancelled, "cancel").body().toString()).doesNotContain(farmerPhone);
        assertThat(get("/orders/" + cancelled, farmer).body().toString()).doesNotContain(buyerPhone);
    }

    @Test
    void eachSideListsItsOwnOrders() {
        String first = placed(200);
        String second = placed(250);
        act(farmer, first, "accept");

        Answer bought = get("/orders", buyer);
        assertThat(bought.body().path("total").asInt()).isEqualTo(2);
        assertThat(bought.body().path("items").path(0).path("id").asString()).as("newest first").isEqualTo(second);
        Answer waiting = get("/orders?as=FARM&state=PLACED", farmer);
        assertThat(waiting.body().path("total").asInt()).isEqualTo(1);
        assertThat(waiting.body().path("items").path(0).path("business").path("name").asString()).isEqualTo("Oqtepa");
        assertThat(waiting.body().toString()).doesNotContain(buyerPhone);
        assertThat(get("/orders?as=FARM", buyer).body().path("total").asInt()).isZero();
        assertThat(get("/orders", farmer).body().path("total").asInt()).isZero();
        assertThat(get("/orders?size=1&page=1", buyer).body().path("items")).hasSize(1);
    }

    @Test
    void onePersonCanHaveTenUnansweredOrders() {
        db.sql("UPDATE listing SET available_kg = 5000").update();
        String first = placed(200);
        for (int i = 1; i < 10; i++) {
            placed(200);
        }
        assertThat(place(pickup(200)).code()).isEqualTo("too_many_unanswered_orders");
        act(farmer, first, "accept");
        assertThat(place(pickup(200)).status()).isEqualTo(201);
    }

    @Test
    void farmersOldScreenCannotOverwriteReservedStock() {
        long seen = get("/listings/" + listing, farmer).body().path("version").asLong();
        placed(300);
        Answer late = patch("/listings/" + listing, farmer, Map.of("availableKg", 1000, "version", seen));
        assertThat(late.status()).isEqualTo(409);
        assertThat(stock()).isEqualTo(700);
    }
}
