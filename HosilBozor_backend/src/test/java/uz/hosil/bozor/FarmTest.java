package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;
import org.junit.jupiter.api.Test;

class FarmTest extends ApiTest {

    @Test
    void newFarmWaitsForStaffAndIsHiddenFromOthers() {
        String owner = newUser();
        String farm = newFarm(owner, "Zarafshon", "SAMARKAND");
        assertThat(get("/farms/" + farm, owner).text("status")).isEqualTo("PENDING");
        assertThat(get("/farms/" + farm, null).status()).isEqualTo(404);
        assertThat(get("/me/farms", owner).body()).hasSize(1);

        String staff = newStaff();
        assertThat(post("/staff/farms/" + farm + "/verify", staff, null).text("status")).isEqualTo("VERIFIED");
        Answer open = get("/farms/" + farm, null);
        assertThat(open.text("name")).isEqualTo("Zarafshon");
        assertThat(open.body().has("pickupPoint")).isFalse();
        assertThat(open.body().has("status")).isFalse();
    }

    @Test
    void onlyMembersCanChangeAFarm() {
        String owner = newUser();
        String farm = newFarm(owner, "Sangzor", "JIZZAKH");
        assertThat(patch("/farms/" + farm, newUser(), Map.of("name", "X")).status()).isEqualTo(404);
        assertThat(patch("/farms/" + farm, owner, Map.of("name", " ")).status()).isEqualTo(422);
        Answer changed = patch("/farms/" + farm, owner, Map.of("name", "Yangi Sangzor"));
        assertThat(changed.text("name")).isEqualTo("Yangi Sangzor");
        assertThat(changed.text("district")).isEqualTo("Urgut");
    }

    @Test
    void rejectedFarmShowsTheReasonAndCanBeSentAgain() {
        String owner = newUser();
        String farm = newFarm(owner, "Chust", "NAMANGAN");
        String staff = newStaff();
        assertThat(post("/staff/farms/" + farm + "/reject", staff, Map.of("reason", "")).status()).isEqualTo(422);
        post("/staff/farms/" + farm + "/reject", staff, Map.of("reason", "Manzil topilmadi"));
        assertThat(get("/farms/" + farm, owner).text("rejectionReason")).isEqualTo("Manzil topilmadi");
        assertThat(patch("/farms/" + farm, owner, Map.of("district", "Pop")).text("status")).isEqualTo("PENDING");
    }

    @Test
    void staffActionsNeedStaff() {
        String owner = newUser();
        String farm = newFarm(owner, "Mening", "NAVOI");
        assertThat(post("/staff/farms/" + farm + "/verify", owner, null).status()).isEqualTo(403);
        assertThat(get("/staff/farms", owner).status()).isEqualTo(403);
        assertThat(get("/staff/farms", null).status()).isEqualTo(401);
        assertThat(get("/staff/farms", newStaff()).status()).isEqualTo(200);
    }

    @Test
    void unknownRegionIsRefused() {
        assertThat(post("/farms", newUser(), Map.of("name", "A", "region", "MARS", "district", "B",
                "pickupPoint", "C")).status()).isEqualTo(400);
    }
}
