CREATE TABLE app_user (
    id          uuid PRIMARY KEY,
    phone       varchar(13)  NOT NULL UNIQUE CHECK (phone ~ '^\+998[0-9]{9}$'),
    name        varchar(100),
    language    varchar(2)   NOT NULL DEFAULT 'uz' CHECK (language IN ('uz', 'ru')),
    role        varchar(10)  NOT NULL DEFAULT 'USER' CHECK (role IN ('USER', 'STAFF')),
    active      boolean      NOT NULL DEFAULT true,
    created_at  timestamptz  NOT NULL
);

CREATE TABLE sign_in_code (
    id              uuid PRIMARY KEY,
    phone           varchar(13) NOT NULL,
    code_hash       varchar(64) NOT NULL,
    request_address varchar(45) NOT NULL,
    attempts        integer     NOT NULL DEFAULT 0,
    created_at      timestamptz NOT NULL,
    expires_at      timestamptz NOT NULL,
    used_at         timestamptz
);
CREATE INDEX sign_in_code_phone_idx ON sign_in_code (phone, created_at DESC);
CREATE INDEX sign_in_code_address_idx ON sign_in_code (request_address, created_at DESC);

CREATE TABLE refresh_token (
    id          uuid PRIMARY KEY,
    user_id     uuid        NOT NULL REFERENCES app_user (id),
    session_id  uuid        NOT NULL,
    token_hash  varchar(64) NOT NULL UNIQUE,
    created_at  timestamptz NOT NULL,
    expires_at  timestamptz NOT NULL,
    used_at     timestamptz,
    revoked_at  timestamptz
);
CREATE INDEX refresh_token_session_idx ON refresh_token (session_id);
