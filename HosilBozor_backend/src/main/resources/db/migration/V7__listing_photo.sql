-- The files themselves are in photo storage, named after the id. The photo with the lowest position is shown first.
CREATE TABLE listing_photo (
    id         uuid PRIMARY KEY,
    listing_id uuid        NOT NULL REFERENCES listing (id),
    repeat_key uuid        NOT NULL,
    position   integer     NOT NULL,
    created_at timestamptz NOT NULL,
    UNIQUE (listing_id, repeat_key),
    UNIQUE (listing_id, position)
);
