CREATE TABLE category (
    id         varchar(30) PRIMARY KEY,
    parent_id  varchar(30) REFERENCES category (id),
    name_uz    varchar(80) NOT NULL,
    name_ru    varchar(80) NOT NULL,
    sort_order integer     NOT NULL
);

INSERT INTO category (id, parent_id, name_uz, name_ru, sort_order) VALUES
    ('vegetables', NULL, 'Sabzavotlar', 'Овощи', 1),
    ('fruits', NULL, 'Mevalar', 'Фрукты', 2),
    ('melons', NULL, 'Poliz ekinlari', 'Бахчевые', 3),
    ('grains', NULL, 'Don va dukkaklilar', 'Зерновые и бобовые', 4),
    ('tomato', 'vegetables', 'Pomidor', 'Помидоры', 1),
    ('cucumber', 'vegetables', 'Bodring', 'Огурцы', 2),
    ('potato', 'vegetables', 'Kartoshka', 'Картофель', 3),
    ('onion', 'vegetables', 'Piyoz', 'Лук', 4),
    ('carrot', 'vegetables', 'Sabzi', 'Морковь', 5),
    ('cabbage', 'vegetables', 'Karam', 'Капуста', 6),
    ('pepper', 'vegetables', 'Qalampir', 'Перец', 7),
    ('garlic', 'vegetables', 'Sarimsoq', 'Чеснок', 8),
    ('apple', 'fruits', 'Olma', 'Яблоки', 1),
    ('apricot', 'fruits', 'O‘rik', 'Абрикосы', 2),
    ('peach', 'fruits', 'Shaftoli', 'Персики', 3),
    ('grape', 'fruits', 'Uzum', 'Виноград', 4),
    ('cherry', 'fruits', 'Gilos', 'Черешня', 5),
    ('pomegranate', 'fruits', 'Anor', 'Гранаты', 6),
    ('lemon', 'fruits', 'Limon', 'Лимоны', 7),
    ('melon', 'melons', 'Qovun', 'Дыни', 1),
    ('watermelon', 'melons', 'Tarvuz', 'Арбузы', 2),
    ('pumpkin', 'melons', 'Qovoq', 'Тыквы', 3),
    ('wheat', 'grains', 'Bug‘doy', 'Пшеница', 1),
    ('rice', 'grains', 'Guruch', 'Рис', 2),
    ('mung_bean', 'grains', 'Mosh', 'Маш', 3),
    ('chickpea', 'grains', 'No‘xat', 'Нут', 4);

CREATE TABLE listing (
    id                   uuid PRIMARY KEY,
    farm_id              uuid           NOT NULL REFERENCES farm (id),
    category_id          varchar(30)    NOT NULL REFERENCES category (id),
    title                varchar(120)   NOT NULL,
    description          varchar(1000),
    price_per_kg         numeric(14, 2) NOT NULL CHECK (price_per_kg > 0),
    available_kg         numeric(12, 2) NOT NULL CHECK (available_kg >= 0),
    minimum_kg           numeric(12, 2) NOT NULL CHECK (minimum_kg > 0),
    step_kg              numeric(12, 2) NOT NULL CHECK (step_kg > 0),
    harvest_date         date           NOT NULL,
    status               varchar(10)    NOT NULL CHECK (status IN ('ACTIVE', 'PAUSED', 'HIDDEN')),
    hidden_reason        varchar(300),
    external_harvest_ref varchar(100),
    created_at           timestamptz    NOT NULL,
    version              bigint         NOT NULL
);
CREATE INDEX listing_farm_idx ON listing (farm_id);
CREATE INDEX listing_market_idx ON listing (created_at DESC) WHERE status = 'ACTIVE';
CREATE INDEX listing_category_idx ON listing (category_id) WHERE status = 'ACTIVE';
