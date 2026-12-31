package uz.hosil.bozor.catalog.internal;

import java.sql.Timestamp;
import java.time.Clock;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;
import uz.hosil.bozor.farm.FarmAccess;
import uz.hosil.bozor.shared.ApiException;

/** Adds and removes a listing's photos. Pictures are prepared outside a transaction, because that takes a while. */
@Service
class PhotoService {

    private final JdbcClient db;
    private final TransactionTemplate transaction;
    private final ListingReader reader;
    private final FarmAccess farms;
    private final PhotoStore store;
    private final PhotoProperties photos;
    private final Clock clock;

    PhotoService(JdbcClient db, TransactionTemplate transaction, ListingReader reader, FarmAccess farms,
                 PhotoStore store, PhotoProperties photos, Clock clock) {
        this.db = db;
        this.transaction = transaction;
        this.reader = reader;
        this.farms = farms;
        this.store = store;
        this.photos = photos;
        this.clock = clock;
    }

    /** The app sends the same key again when it did not get the answer. The photo is then added only once. */
    ListingView add(UUID listingId, UUID repeatKey, byte[] file, UUID userId) {
        requireMember(listingId, userId);
        if (mayAdd(listingId, repeatKey)) {
            PhotoImages images = PhotoImages.from(file);
            UUID id = UUID.randomUUID();
            store.save(id, images);
            boolean added = false;
            try {
                added = Boolean.TRUE.equals(transaction.execute(state -> insert(id, listingId, repeatKey)));
            } finally {
                if (!added) {
                    store.delete(id);
                }
            }
        }
        return view(listingId);
    }

    /** Removing a photo that is already gone is fine, because the app may ask twice. */
    ListingView remove(UUID listingId, UUID photoId, UUID userId) {
        requireMember(listingId, userId);
        int removed = db.sql("DELETE FROM listing_photo WHERE id = :id AND listing_id = :listing")
                .param("id", photoId).param("listing", listingId).update();
        if (removed > 0) {
            store.delete(photoId);
        }
        return view(listingId);
    }

    private boolean insert(UUID id, UUID listingId, UUID repeatKey) {
        // One photo at a time per listing, so parallel uploads cannot pass the limit.
        db.sql("SELECT id FROM listing WHERE id = :id FOR UPDATE").param("id", listingId).query(UUID.class).single();
        if (!mayAdd(listingId, repeatKey)) {
            return false;
        }
        db.sql("""
                INSERT INTO listing_photo (id, listing_id, repeat_key, position, created_at)
                SELECT :id, :listing, :key, coalesce(max(position), 0) + 1, :now
                FROM listing_photo WHERE listing_id = :listing
                """).param("id", id).param("listing", listingId).param("key", repeatKey)
                .param("now", Timestamp.from(clock.instant())).update();
        return true;
    }

    /** False when this photo was added before. */
    private boolean mayAdd(UUID listingId, UUID repeatKey) {
        var keys = db.sql("SELECT repeat_key FROM listing_photo WHERE listing_id = :listing")
                .param("listing", listingId).query(UUID.class).list();
        if (keys.contains(repeatKey)) {
            return false;
        }
        if (keys.size() >= photos.maxPerListing()) {
            throw ApiException.invalid("too_many_photos", photos.maxPerListing());
        }
        return true;
    }

    private void requireMember(UUID listingId, UUID userId) {
        farms.requireMember(view(listingId).farm().id(), userId);
    }

    private ListingView view(UUID listingId) {
        return reader.any(listingId).orElseThrow(ApiException::notFound);
    }
}
