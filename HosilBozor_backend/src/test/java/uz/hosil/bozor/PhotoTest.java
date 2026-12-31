package uz.hosil.bozor;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;

import java.awt.Color;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

class PhotoTest extends ApiTest {

    private static final String SECRET = "41.311 69.279";

    private String owner;
    private String listing;

    @BeforeEach
    void listing() {
        clearMarket();
        owner = newUser();
        String farm = newFarm(owner, "Zarafshon", "SAMARKAND");
        post("/staff/farms/" + farm + "/verify", newStaff(), null);
        listing = post("/listings", owner, Map.of("farmId", farm, "categoryId", "potato", "title", "Kartoshka",
                "pricePerKg", 5500, "availableKg", 12000, "minimumKg", 500, "stepKg", 100,
                "harvestDate", "2026-10-15")).text("id");
    }

    /** Red on the left and blue on the right. */
    private static byte[] picture(String format, int width, int height) throws Exception {
        BufferedImage picture = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        for (int x = 0; x < width; x++) {
            for (int y = 0; y < height; y++) {
                picture.setRGB(x, y, (x < width / 2 ? Color.RED : Color.BLUE).getRGB());
            }
        }
        ByteArrayOutputStream file = new ByteArrayOutputStream();
        ImageIO.write(picture, format, file);
        return file.toByteArray();
    }

    /** Adds the notes a phone writes: the picture must be turned to the right, and where it was taken. */
    private static byte[] withPhoneNotes(byte[] jpeg) throws Exception {
        ByteArrayOutputStream notes = new ByteArrayOutputStream();
        notes.write("Exif\0\0MM\0*".getBytes(StandardCharsets.ISO_8859_1));
        notes.write(new byte[] {0, 0, 0, 8, 0, 1, 1, 0x12, 0, 3, 0, 0, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0});
        notes.write(SECRET.getBytes(StandardCharsets.ISO_8859_1));
        ByteArrayOutputStream file = new ByteArrayOutputStream();
        file.write(jpeg, 0, 2);
        file.write(new byte[] {(byte) 0xFF, (byte) 0xE1, 0, (byte) (notes.size() + 2)});
        notes.writeTo(file);
        file.write(jpeg, 2, jpeg.length - 2);
        return file.toByteArray();
    }

    private Answer add(String token, UUID key, byte[] file) throws Exception {
        var request = multipart("/api/v1/listings/" + listing + "/photos")
                .file(new MockMultipartFile("photo", "photo.jpg", "image/jpeg", file));
        request.header("Idempotency-Key", key.toString());
        if (token != null) {
            request.header("Authorization", "Bearer " + token);
        }
        var response = mvc.perform(request).andReturn().getResponse();
        return new Answer(response.getStatus(), json.readTree(response.getContentAsString(StandardCharsets.UTF_8)));
    }

    private MockHttpServletResponse show(String path) throws Exception {
        return mvc.perform(MockMvcRequestBuilders.get("/api/v1/photos/" + path)).andReturn().getResponse();
    }

    private static BufferedImage open(MockHttpServletResponse response) throws Exception {
        assertThat(response.getStatus()).isEqualTo(200);
        assertThat(response.getContentType()).isEqualTo("image/jpeg");
        return ImageIO.read(new ByteArrayInputStream(response.getContentAsByteArray()));
    }

    private Answer remove(String token, String photo) {
        return call(HttpMethod.DELETE, "/listings/" + listing + "/photos/" + photo, token, null, "uz", "127.0.0.1");
    }

    private List<String> photos() {
        List<String> ids = new ArrayList<>();
        get("/listings/" + listing, null).body().path("photos").forEach(id -> ids.add(id.asString()));
        return ids;
    }

    @Test
    void aPhonePhotoIsTurnedUprightAndForgetsWhereItWasTaken() throws Exception {
        byte[] sent = withPhoneNotes(picture("jpeg", 2400, 1200));
        assertThat(new String(sent, StandardCharsets.ISO_8859_1)).contains(SECRET);
        assertThat(add(owner, UUID.randomUUID(), sent).status()).isEqualTo(201);

        var response = show(photos().getFirst());
        assertThat(response.getContentAsString(StandardCharsets.ISO_8859_1)).doesNotContain(SECRET, "Exif");
        assertThat(response.getHeader("Cache-Control")).contains("public", "immutable");
        BufferedImage large = open(response);
        assertThat(large.getHeight()).isEqualTo(1600);
        assertThat(large.getWidth()).isEqualTo(800);
        assertThat(new Color(large.getRGB(400, 100)).getRed()).as("the left side is now on top").isGreaterThan(200);
        assertThat(new Color(large.getRGB(400, 1500)).getBlue()).isGreaterThan(200);

        BufferedImage small = open(show(photos().getFirst() + "/small"));
        assertThat(small.getHeight()).isEqualTo(320);
        assertThat(small.getWidth()).isEqualTo(160);
    }

    @Test
    void smallPicturesKeepTheirSize() throws Exception {
        add(owner, UUID.randomUUID(), picture("png", 200, 100));
        assertThat(open(show(photos().getFirst())).getWidth()).isEqualTo(200);
    }

    @Test
    void photosKeepTheirOrderInTheMarket() throws Exception {
        add(owner, UUID.randomUUID(), picture("jpeg", 40, 40));
        add(owner, UUID.randomUUID(), picture("jpeg", 40, 40));
        List<String> two = photos();
        assertThat(remove(owner, two.getFirst()).body().path("photos")).hasSize(1);
        add(owner, UUID.randomUUID(), picture("jpeg", 40, 40));
        assertThat(photos()).hasSize(2).first().isEqualTo(two.getLast());
        assertThat(get("/listings", null).body().path("items").path(0).path("photos").path(0).asString())
                .isEqualTo(two.getLast());
    }

    @Test
    void aRepeatedUploadAddsOnePhoto() throws Exception {
        UUID key = UUID.randomUUID();
        byte[] file = picture("jpeg", 40, 40);
        assertThat(add(owner, key, file).status()).isEqualTo(201);
        assertThat(add(owner, key, file).status()).isEqualTo(201);
        assertThat(photos()).hasSize(1);
    }

    @Test
    void parallelUploadsCannotPassTheLimit() throws Exception {
        byte[] file = picture("jpeg", 40, 40);
        List<Callable<Answer>> uploads = new ArrayList<>();
        for (int i = 0; i < 8; i++) {
            uploads.add(() -> add(owner, UUID.randomUUID(), file));
        }
        int refused = 0;
        try (var together = Executors.newFixedThreadPool(8)) {
            for (var answer : together.invokeAll(uploads)) {
                if (answer.get().status() != 201) {
                    assertThat(answer.get().code()).isEqualTo("too_many_photos");
                    refused++;
                }
            }
        }
        assertThat(refused).isEqualTo(3);
        assertThat(photos()).hasSize(5);
    }

    @Test
    void onlyRealPicturesAreAccepted() throws Exception {
        assertThat(add(owner, UUID.randomUUID(), "<svg/>".getBytes(StandardCharsets.UTF_8)).code())
                .isEqualTo("photo_not_readable");
        assertThat(add(owner, UUID.randomUUID(), new byte[0]).code()).isEqualTo("photo_not_readable");
        assertThat(add(owner, UUID.randomUUID(), picture("gif", 40, 40)).code()).isEqualTo("photo_not_readable");
        byte[] huge = picture("png", 40, 40);
        // The size a PNG claims to be is in bytes 16 to 23.
        huge[17] = huge[21] = 1;
        assertThat(add(owner, UUID.randomUUID(), huge).status()).isEqualTo(422);
        assertThat(photos()).isEmpty();
    }

    @Test
    void onlyTheFarmCanAddOrRemovePhotos() throws Exception {
        byte[] file = picture("jpeg", 40, 40);
        String stranger = newUser();
        assertThat(add(stranger, UUID.randomUUID(), file).status()).isEqualTo(404);
        assertThat(add(null, UUID.randomUUID(), file).status()).isEqualTo(401);
        add(owner, UUID.randomUUID(), file);
        String photo = photos().getFirst();
        assertThat(remove(stranger, photo).status()).isEqualTo(404);
        assertThat(show(photo).getStatus()).isEqualTo(200);
        assertThat(remove(owner, photo).status()).isEqualTo(200);
        assertThat(remove(owner, photo).status()).as("asking twice is fine").isEqualTo(200);
        assertThat(show(photo).getStatus()).isEqualTo(404);
        assertThat(show(photo + "/small").getStatus()).isEqualTo(404);
    }
}
