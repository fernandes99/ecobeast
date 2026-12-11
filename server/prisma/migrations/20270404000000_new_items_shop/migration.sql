UPDATE "ecobeasts"."items" AS i SET "price" = v."price"
FROM (VALUES
    ('skill_nectar', 1000),
    ('fury_dust', 450),
    ('shield_dust', 450),
    ('escape_smoke', 400),
    ('calm_whistle', 500),
    ('memory_flower', 1500),
    ('wind_sandals', 1000),
    ('lantern', 1000)
) AS v("slug", "price")
WHERE i."slug" = v."slug";
