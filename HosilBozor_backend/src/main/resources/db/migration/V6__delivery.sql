CREATE TABLE delivery (
    id           uuid PRIMARY KEY,
    order_id     uuid           NOT NULL UNIQUE REFERENCES purchase_order (id),
    method       varchar(20)    NOT NULL CHECK (method IN ('PICKUP', 'FARMER_DELIVERY')),
    pickup_place varchar(200)   NOT NULL,
    destination  varchar(200),
    weight_kg    numeric(12, 2) NOT NULL CHECK (weight_kg > 0),
    state        varchar(20)    NOT NULL
        CHECK (state IN ('PENDING', 'READY_FOR_PICKUP', 'ON_THE_WAY', 'HANDED_OVER')),
    provider     varchar(50),
    created_at   timestamptz    NOT NULL,
    CHECK ((method = 'PICKUP') = (destination IS NULL))
);

-- What other modules may read about deliveries. Keep its columns stable.
CREATE VIEW delivery_summary AS
SELECT id, order_id, method, pickup_place, destination, state
FROM delivery;
