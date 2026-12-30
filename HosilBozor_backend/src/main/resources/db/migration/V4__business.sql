CREATE TABLE business (
    id         uuid PRIMARY KEY,
    owner_id   uuid         NOT NULL REFERENCES app_user (id),
    name       varchar(120) NOT NULL,
    type       varchar(12)  NOT NULL CHECK (type IN ('SHOP', 'RESTAURANT', 'WHOLESALER', 'OTHER')),
    region     varchar(20)  NOT NULL,
    address    varchar(200) NOT NULL,
    created_at timestamptz  NOT NULL,
    version    bigint       NOT NULL
);
CREATE INDEX business_owner_idx ON business (owner_id, created_at);

-- What other modules may read about businesses. Keep its columns stable.
CREATE VIEW business_summary AS
SELECT id, owner_id, name, type
FROM business;
