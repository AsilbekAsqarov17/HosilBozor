CREATE TABLE purchase_order (
    id           uuid PRIMARY KEY,
    business_id  uuid           NOT NULL REFERENCES business (id),
    farm_id      uuid           NOT NULL REFERENCES farm (id),
    listing_id   uuid           NOT NULL REFERENCES listing (id),
    placed_by    uuid           NOT NULL REFERENCES app_user (id),
    repeat_key   uuid           NOT NULL,
    product_name varchar(120)   NOT NULL,
    quantity_kg  numeric(12, 2) NOT NULL CHECK (quantity_kg > 0),
    price_per_kg numeric(14, 2) NOT NULL CHECK (price_per_kg > 0),
    total        numeric(24, 2) NOT NULL CHECK (total >= 0),
    state        varchar(10)    NOT NULL
        CHECK (state IN ('PLACED', 'ACCEPTED', 'DECLINED', 'CANCELLED', 'EXPIRED', 'COMPLETED')),
    answer_by    timestamptz    NOT NULL,
    created_at   timestamptz    NOT NULL,
    version      bigint         NOT NULL,
    UNIQUE (placed_by, repeat_key)
);
CREATE INDEX purchase_order_business_idx ON purchase_order (business_id, created_at DESC);
CREATE INDEX purchase_order_farm_idx ON purchase_order (farm_id, created_at DESC);
CREATE INDEX purchase_order_unanswered_idx ON purchase_order (answer_by) WHERE state = 'PLACED';

-- Rows are only ever added. person_id is empty when the system made the change.
CREATE TABLE order_event (
    id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   uuid        NOT NULL REFERENCES purchase_order (id),
    change     varchar(20) NOT NULL,
    side       varchar(6)  NOT NULL CHECK (side IN ('BUYER', 'FARM', 'SYSTEM')),
    person_id  uuid REFERENCES app_user (id),
    reason     varchar(300),
    created_at timestamptz NOT NULL,
    CHECK ((side = 'SYSTEM') = (person_id IS NULL))
);
CREATE INDEX order_event_order_idx ON order_event (order_id, id);

-- Belongs to the catalog. Stock is reserved just before the order is saved, so the link is checked at commit.
CREATE TABLE stock_reservation (
    order_id    uuid PRIMARY KEY REFERENCES purchase_order (id) DEFERRABLE INITIALLY DEFERRED,
    listing_id  uuid           NOT NULL REFERENCES listing (id),
    quantity_kg numeric(12, 2) NOT NULL CHECK (quantity_kg > 0),
    state       varchar(10)    NOT NULL CHECK (state IN ('HELD', 'RETURNED', 'SOLD'))
);
CREATE INDEX stock_reservation_listing_idx ON stock_reservation (listing_id);
