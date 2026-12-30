package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.HashMap;
import java.util.Map;
import java.util.stream.StreamSupport;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class ListingTest extends ApiTest {

    private String owner;
    private String staff;
    private String farm;

    @BeforeEach
    void verifiedFarm() {
        clearMarket();
        owner = newUser();
        staff = newStaff();
        farm = newFarm(owner, "Zarafshon", "SAMARKAND");
        post("/staff/farms/" + farm + "/verify", staff, null);
    }

    private Map<String, Object> potatoes() {
        return new HashMap<>(Map.of("farmId", farm, "categoryId", "potato", "title", "Kartoshka 100%",
                "pricePerKg", 5500, "availableKg", 12000, "minimumKg", 500, "stepKg", 100,
                "harvestDate", "2026-10-15"));
    }

    private String add(String field, Object value) {
        Map<String, Object> listing = potatoes();
        listing.put(field, value);
        return post("/listings", owner, listing).text("id");
    }

    private int found(String query) {
        return get("/listings?" + query, null).body().path("total").asInt();
    }

    @Test
    void anyoneCanSeeAListingFromAVerifiedFarm() {
        Answer created = post("/listings", owner, potatoes());
        assertThat(created.status()).isEqualTo(201);
        Answer seen = get("/listings/" + created.text("id"), null);
        assertThat(seen.body().path("pricePerKg").decimalValue()).isEqualByComparingTo("5500");
        assertThat(seen.text("categoryNameRu")).isEqualTo("Картофель");
        assertThat(seen.body().path("farm").path("region").asString()).isEqualTo("SAMARKAND");
        assertThat(found("")).isEqualTo(1);
    }

    @Test
    void listingFromAnUnverifiedFarmIsSeenOnlyByTheFarm() {
        Map<String, Object> listing = potatoes();
        listing.put("farmId", newFarm(owner, "Yangi", "JIZZAKH"));
        String id = post("/listings", owner, listing).text("id");
        assertThat(found("")).isZero();
        assertThat(get("/listings/" + id, null).status()).isEqualTo(404);
        assertThat(get("/listings/" + id, owner).status()).isEqualTo(200);
    }

    @Test
    void onlyTheFarmCanAddOrChange() {
        String stranger = newUser();
        assertThat(post("/listings", stranger, potatoes()).status()).isEqualTo(404);
        assertThat(post("/listings", null, potatoes()).status()).isEqualTo(401);
        String id = post("/listings", owner, potatoes()).text("id");
        assertThat(patch("/listings/" + id, stranger, Map.of("pricePerKg", 1)).status()).isEqualTo(404);
        assertThat(get("/farms/" + farm + "/listings", stranger).status()).isEqualTo(404);
        assertThat(get("/farms/" + farm + "/listings", owner).body()).hasSize(1);
    }

    @Test
    void badValuesAreRefused() {
        for (Map.Entry<String, Object> bad : Map.<String, Object>of("pricePerKg", 0, "availableKg", -1,
                "stepKg", 0.001, "title", " ").entrySet()) {
            Map<String, Object> listing = potatoes();
            listing.put(bad.getKey(), bad.getValue());
            Answer answer = post("/listings", owner, listing);
            assertThat(answer.status()).as(bad.getKey()).isEqualTo(422);
            assertThat(answer.body().path("fields").has(bad.getKey())).as(bad.getKey()).isTrue();
        }
        Map<String, Object> group = potatoes();
        group.put("categoryId", "vegetables");
        assertThat(post("/listings", owner, group).code()).isEqualTo("unknown_category");
        Map<String, Object> minimum = potatoes();
        minimum.put("minimumKg", 12001);
        assertThat(post("/listings", owner, minimum).code()).isEqualTo("minimum_above_available");
    }

    @Test
    void searchFiltersAndSorts() {
        add("title", "Oq kartoshka");
        add("pricePerKg", 9000);
        assertThat(found("category=potato")).isEqualTo(2);
        assertThat(found("category=vegetables")).isEqualTo(2);
        assertThat(found("category=apple")).isZero();
        assertThat(found("region=SAMARKAND")).isEqualTo(2);
        assertThat(found("region=JIZZAKH")).isZero();
        assertThat(found("minPrice=6000")).isEqualTo(1);
        assertThat(found("maxPrice=6000")).isEqualTo(1);
        assertThat(found("q=oq")).isEqualTo(1);
        assertThat(found("q=%D0%BA%D0%B0%D1%80%D1%82%D0%BE%D1%84")).as("Russian name").isEqualTo(2);
        assertThat(found("q=100%25")).as("% is plain text").isEqualTo(1);
        assertThat(found("q=1%25%25%250")).isZero();
        assertThat(get("/listings?minPrice=9&maxPrice=1", null).code()).isEqualTo("invalid_price_range");

        Answer cheapest = get("/listings?sort=CHEAPEST&size=1", null);
        assertThat(cheapest.body().path("total").asInt()).isEqualTo(2);
        assertThat(cheapest.body().path("items")).hasSize(1);
        assertThat(cheapest.body().path("items").path(0).path("pricePerKg").asInt()).isEqualTo(5500);
        assertThat(get("/listings?size=1000", null).status()).isEqualTo(400);
    }

    @Test
    void pausedOrSoldOutListingLeavesTheMarket() {
        String id = post("/listings", owner, potatoes()).text("id");
        patch("/listings/" + id, owner, Map.of("paused", true));
        assertThat(found("")).isZero();
        patch("/listings/" + id, owner, Map.of("paused", false));
        assertThat(found("")).isEqualTo(1);
        long version = get("/listings/" + id, owner).body().path("version").asLong();
        assertThat(patch("/listings/" + id, owner, Map.of("availableKg", 100, "version", version)).status())
                .isEqualTo(200);
        assertThat(found("")).isZero();
    }

    @Test
    void changingStockNeedsTheNewestVersion() {
        String id = post("/listings", owner, potatoes()).text("id");
        long version = get("/listings/" + id, owner).body().path("version").asLong();
        assertThat(patch("/listings/" + id, owner, Map.of("availableKg", 900)).code()).isEqualTo("version_required");
        assertThat(patch("/listings/" + id, owner, Map.of("pricePerKg", 6000)).status()).isEqualTo(200);
        Answer late = patch("/listings/" + id, owner, Map.of("availableKg", 900, "version", version));
        assertThat(late.status()).isEqualTo(409);
        assertThat(late.code()).isEqualTo("conflict");
        assertThat(get("/listings/" + id, owner).body().path("availableKg").asInt()).isEqualTo(12000);
    }

    @Test
    void farmCannotShowAListingThatStaffHid() {
        String id = post("/listings", owner, potatoes()).text("id");
        assertThat(post("/staff/listings/" + id + "/hide", owner, Map.of("reason", "x")).status()).isEqualTo(403);
        post("/staff/listings/" + id + "/hide", staff, Map.of("reason", "Rasm mos emas"));
        assertThat(found("")).isZero();
        assertThat(patch("/listings/" + id, owner, Map.of("paused", false)).code()).isEqualTo("listing_hidden");
        assertThat(get("/listings/" + id, owner).text("hiddenReason")).isEqualTo("Rasm mos emas");
        assertThat(post("/staff/listings/" + id + "/unhide", staff, null).text("status")).isEqualTo("PAUSED");
    }

    @Test
    void categoriesComeGroupedInBothLanguages() {
        var categories = get("/categories", null).body();
        assertThat(StreamSupport.stream(categories.spliterator(), false)
                .filter(category -> category.path("id").asString().equals("tomato")).findFirst())
                .hasValueSatisfying(tomato -> {
                    assertThat(tomato.path("nameUz").asString()).isEqualTo("Pomidor");
                    assertThat(tomato.path("parentId").asString()).isEqualTo("vegetables");
                });
    }
}
