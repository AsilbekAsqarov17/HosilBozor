package uz.hosil.bozor.catalog.internal;

import java.util.Optional;
import java.util.UUID;
import org.springframework.core.io.Resource;

/** Keeps the photo files. A hosted storage service can replace the folder without other changes. */
interface PhotoStore {

    enum Size { LARGE, SMALL }

    void save(UUID id, PhotoImages images);

    Optional<Resource> find(UUID id, Size size);

    /** Does nothing if the photo is not there. */
    void delete(UUID id);
}
