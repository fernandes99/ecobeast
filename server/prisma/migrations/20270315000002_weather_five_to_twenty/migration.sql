-- Todos os tempos de 5 a 20 minutos, e o Limpo em uns 40% pela escada (.specs/weather/06-weather-balance.md).

UPDATE "ecobeasts"."weathers" SET "min_seconds" = 300, "max_seconds" = 1200 WHERE "id" IN (1, 2, 3, 4, 5, 7, 8);

DELETE FROM "ecobeasts"."weather_transitions";

INSERT INTO "ecobeasts"."weather_transitions" ("from_weather_id", "to_weather_id", "weight") VALUES
    (1, 3, 27), (1, 7, 26), (1, 8, 26), (1, 2, 21),
    (2, 1, 52), (2, 4, 48),
    (3, 1, 100),
    (4, 5, 55), (4, 2, 45),
    (5, 2, 70), (5, 4, 30),
    (7, 1, 100),
    (8, 1, 100);
