-- The Telegram chat where a person gets messages. One chat may belong to several accounts.
CREATE TABLE telegram_link (
    user_id   uuid PRIMARY KEY REFERENCES app_user (id),
    chat_id   bigint      NOT NULL,
    linked_at timestamptz NOT NULL
);
CREATE INDEX telegram_link_chat_idx ON telegram_link (chat_id);

-- One link at a time that the app opens in Telegram. It works once.
CREATE TABLE telegram_invite (
    user_id    uuid PRIMARY KEY REFERENCES app_user (id),
    code_hash  varchar(64) NOT NULL UNIQUE,
    expires_at timestamptz NOT NULL
);

-- Messages waiting to be sent. A row is deleted once Telegram has it.
CREATE TABLE telegram_message (
    id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id     uuid          NOT NULL REFERENCES app_user (id),
    text        varchar(2000) NOT NULL,
    tries       integer       NOT NULL DEFAULT 0,
    next_try_at timestamptz   NOT NULL,
    created_at  timestamptz   NOT NULL
);
CREATE INDEX telegram_message_due_idx ON telegram_message (next_try_at);
