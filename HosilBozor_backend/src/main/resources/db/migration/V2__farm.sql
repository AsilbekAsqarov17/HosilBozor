CREATE TABLE farm (
    id               uuid PRIMARY KEY,
    name             varchar(120) NOT NULL,
    region           varchar(20)  NOT NULL,
    district         varchar(80)  NOT NULL,
    pickup_point     varchar(200) NOT NULL,
    status           varchar(10)  NOT NULL CHECK (status IN ('PENDING', 'VERIFIED', 'REJECTED')),
    rejection_reason varchar(300),
    reviewed_by      uuid REFERENCES app_user (id),
    reviewed_at      timestamptz,
    created_at       timestamptz  NOT NULL,
    version          bigint       NOT NULL,
    CHECK (status <> 'REJECTED' OR rejection_reason IS NOT NULL)
);
CREATE INDEX farm_status_idx ON farm (status, created_at);

CREATE TABLE farm_member (
    farm_id    uuid        NOT NULL REFERENCES farm (id),
    user_id    uuid        NOT NULL REFERENCES app_user (id),
    role       varchar(10) NOT NULL CHECK (role IN ('OWNER', 'MEMBER')),
    created_at timestamptz NOT NULL,
    PRIMARY KEY (farm_id, user_id)
);
CREATE INDEX farm_member_user_idx ON farm_member (user_id);

-- What other modules may read about farms. Keep its columns stable.
CREATE VIEW farm_summary AS
SELECT id, name, region, district, status = 'VERIFIED' AS verified
FROM farm;
