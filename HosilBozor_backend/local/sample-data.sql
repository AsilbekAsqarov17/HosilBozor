-- Made-up farms and produce for trying the app on your own computer. Never run this on a server.
-- Running it again changes nothing.
BEGIN;

INSERT INTO app_user (id, phone, name, language, created_at) VALUES
    ('00000000-0000-4000-8000-000000000001', '+998000000001', 'Namuna fermer', 'uz', now())
ON CONFLICT DO NOTHING;

INSERT INTO farm (id, name, region, district, pickup_point, status, created_at, version) VALUES
    ('00000000-0000-4000-8000-000000000011', 'Zarafshon', 'SAMARKAND', 'Urgut', 'Namuna ko‘chasi 1', 'VERIFIED', now(), 0),
    ('00000000-0000-4000-8000-000000000012', 'Chirchiq issiqxonasi', 'TASHKENT_REGION', 'Qibray', 'Namuna ko‘chasi 2', 'VERIFIED', now(), 0),
    ('00000000-0000-4000-8000-000000000013', 'Chust bog‘i', 'NAMANGAN', 'Chust', 'Namuna ko‘chasi 3', 'VERIFIED', now(), 0)
ON CONFLICT DO NOTHING;

INSERT INTO farm_member (farm_id, user_id, role, created_at)
SELECT id, '00000000-0000-4000-8000-000000000001', 'OWNER', now() FROM farm
WHERE id::text LIKE '00000000-0000-4000-8000-00000000001_'
ON CONFLICT DO NOTHING;

INSERT INTO listing (id, farm_id, category_id, title, description, price_per_kg, available_kg, minimum_kg, step_kg,
                     harvest_date, status, created_at, version)
SELECT ('00000000-0000-4000-8000-0000000001' || lpad(n::text, 2, '0'))::uuid,
       ('00000000-0000-4000-8000-00000000001' || farm)::uuid,
       category, title, 'Namuna uchun e’lon.', price, available, minimum, step,
       current_date - picked, 'ACTIVE', now() - make_interval(hours => n), 0
FROM (VALUES
    (1, 2, 'tomato', 'Issiqxona pomidori', 18000, 3000, 100, 50, 2),
    (2, 1, 'potato', 'Kartoshka', 5500, 12000, 500, 100, 60),
    (3, 1, 'onion', 'Sariq piyoz', 3200, 20000, 500, 100, 75),
    (4, 3, 'apple', 'Qizil olma', 11000, 6000, 200, 50, 80),
    (5, 1, 'carrot', 'Sariq sabzi', 4000, 8000, 300, 100, 20),
    (6, 2, 'lemon', 'Limon', 22000, 1500, 50, 10, 5),
    (7, 2, 'cucumber', 'Bodring', 16000, 2000, 100, 20, 1)
) AS sample (n, farm, category, title, price, available, minimum, step, picked)
ON CONFLICT DO NOTHING;

COMMIT;
