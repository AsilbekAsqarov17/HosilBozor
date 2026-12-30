package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;
import org.junit.jupiter.api.Test;

class BusinessTest extends ApiTest {

    private static final Map<String, Object> CAFE =
            Map.of("name", " Oqtepa oshxonasi ", "type", "RESTAURANT", "region", "TASHKENT_CITY", "address", "Chilonzor 5");

    @Test
    void ownerCanAddSeeAndChangeABusiness() {
        String owner = newUser();
        Answer created = post("/businesses", owner, CAFE);
        assertThat(created.status()).isEqualTo(201);
        assertThat(created.text("name")).isEqualTo("Oqtepa oshxonasi");
        String path = "/businesses/" + created.text("id");

        Answer changed = patch(path, owner, Map.of("type", "WHOLESALER"));
        assertThat(changed.text("type")).isEqualTo("WHOLESALER");
        assertThat(changed.text("address")).isEqualTo("Chilonzor 5");
        assertThat(get(path, owner).text("type")).isEqualTo("WHOLESALER");
        assertThat(get("/businesses", owner).body()).hasSize(1);
    }

    @Test
    void othersCannotSeeOrChangeIt() {
        String path = "/businesses/" + post("/businesses", newUser(), CAFE).text("id");
        String stranger = newUser();
        assertThat(get(path, stranger).status()).isEqualTo(404);
        assertThat(patch(path, stranger, Map.of("name", "X")).status()).isEqualTo(404);
        assertThat(get("/businesses", stranger).body()).isEmpty();
        assertThat(get(path, null).status()).isEqualTo(401);
        assertThat(post("/businesses", null, CAFE).status()).isEqualTo(401);
    }

    @Test
    void badValuesAreRefused() {
        String owner = newUser();
        Answer empty = post("/businesses", owner, Map.of("name", " "));
        assertThat(empty.status()).isEqualTo(422);
        assertThat(empty.body().path("fields").propertyNames())
                .containsExactlyInAnyOrder("name", "type", "region", "address");
        String path = "/businesses/" + post("/businesses", owner, CAFE).text("id");
        assertThat(patch(path, owner, Map.of("address", " ")).status()).isEqualTo(422);
    }

    @Test
    void onePersonCanHaveTenBusinesses() {
        String owner = newUser();
        for (int i = 0; i < 10; i++) {
            assertThat(post("/businesses", owner, CAFE).status()).isEqualTo(201);
        }
        assertThat(post("/businesses", owner, CAFE).code()).isEqualTo("too_many_businesses");
    }
}
