-- O Limpo mais comum: as durações e a escada do tempo (.specs/weather/06-weather-balance.md).

UPDATE "ecobeasts"."weathers" AS w
SET "min_seconds" = v.min_s, "max_seconds" = v.max_s
FROM (VALUES
    (1, 720, 2100),
    (2, 300, 720),
    (3, 480, 1500),
    (4, 360, 900),
    (5, 360, 900),
    (7, 360, 1080),
    (8, 360, 1080)
) AS v(id, min_s, max_s)
WHERE w."id" = v.id;

DELETE FROM "ecobeasts"."weather_transitions";

INSERT INTO "ecobeasts"."weather_transitions" ("from_weather_id", "to_weather_id", "weight") VALUES
    (1, 3, 27), (1, 2, 25), (1, 7, 24), (1, 8, 24),
    (2, 4, 50), (2, 1, 40), (2, 7, 5), (2, 8, 5),
    (3, 1, 100),
    (4, 5, 55), (4, 2, 45),
    (5, 4, 50), (5, 2, 50),
    (7, 1, 85), (7, 2, 15),
    (8, 1, 85), (8, 2, 15);
