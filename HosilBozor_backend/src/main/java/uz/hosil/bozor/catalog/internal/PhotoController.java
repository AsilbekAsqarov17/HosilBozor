package uz.hosil.bozor.catalog.internal;

import java.io.IOException;
import java.time.Duration;
import java.util.UUID;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import uz.hosil.bozor.identity.CurrentUser;
import uz.hosil.bozor.shared.ApiException;

@RestController
@RequestMapping("/api/v1")
class PhotoController {

    private final PhotoService photos;
    private final PhotoStore store;

    PhotoController(PhotoService photos, PhotoStore store) {
        this.photos = photos;
        this.store = store;
    }

    @PostMapping("/listings/{id}/photos")
    @ResponseStatus(HttpStatus.CREATED)
    ListingView add(@PathVariable UUID id, @RequestHeader("Idempotency-Key") UUID repeatKey,
                    @RequestPart("photo") MultipartFile photo, Authentication authentication) throws IOException {
        return photos.add(id, repeatKey, photo.getBytes(), CurrentUser.id(authentication));
    }

    @DeleteMapping("/listings/{id}/photos/{photoId}")
    ListingView remove(@PathVariable UUID id, @PathVariable UUID photoId, Authentication authentication) {
        return photos.remove(id, photoId, CurrentUser.id(authentication));
    }

    /** Open to everyone, like the market. The ids are random, so nobody can guess the photo of a hidden listing. */
    @GetMapping("/photos/{id}")
    ResponseEntity<Resource> large(@PathVariable UUID id) {
        return show(id, PhotoStore.Size.LARGE);
    }

    @GetMapping("/photos/{id}/small")
    ResponseEntity<Resource> small(@PathVariable UUID id) {
        return show(id, PhotoStore.Size.SMALL);
    }

    /** A photo never changes, so phones can keep it and save mobile data. */
    private ResponseEntity<Resource> show(UUID id, PhotoStore.Size size) {
        Resource photo = store.find(id, size).orElseThrow(ApiException::notFound);
        return ResponseEntity.ok().contentType(MediaType.IMAGE_JPEG)
                .cacheControl(CacheControl.maxAge(Duration.ofDays(30)).cachePublic().immutable()).body(photo);
    }
}
