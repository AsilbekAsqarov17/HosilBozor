package uz.hosil.bozor.catalog.internal;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Optional;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Component;

/** Keeps photos in a folder on this computer. */
@Component
class FolderPhotoStore implements PhotoStore {

    private static final Logger log = LoggerFactory.getLogger(FolderPhotoStore.class);

    private final Path folder;

    FolderPhotoStore(PhotoProperties photos) throws IOException {
        this.folder = Files.createDirectories(photos.folder().toAbsolutePath());
    }

    @Override
    public void save(UUID id, PhotoImages images) {
        try {
            Files.write(file(id, Size.LARGE), images.large());
            Files.write(file(id, Size.SMALL), images.small());
        } catch (IOException problem) {
            delete(id);
            throw new UncheckedIOException(problem);
        }
    }

    @Override
    public Optional<Resource> find(UUID id, Size size) {
        Path file = file(id, size);
        return Files.isRegularFile(file) ? Optional.of(new FileSystemResource(file)) : Optional.empty();
    }

    @Override
    public void delete(UUID id) {
        for (Size size : Size.values()) {
            try {
                Files.deleteIfExists(file(id, size));
            } catch (IOException problem) {
                // Nothing shows the photo any more, so a file left behind only takes space.
                log.warn("Could not delete photo {}", id, problem);
            }
        }
    }

    private Path file(UUID id, Size size) {
        return folder.resolve(id + (size == Size.LARGE ? ".jpg" : "-small.jpg"));
    }
}
