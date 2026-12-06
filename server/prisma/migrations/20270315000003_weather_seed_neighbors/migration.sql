-- Devolve as passagens Nublado ↔ Neblina e Nublado ↔ Ventania da carga inicial, com peso pequeno (.specs/weather/06-weather-balance.md).

UPDATE "ecobeasts"."weather_transitions" SET "weight" = 50 WHERE "from_weather_id" = 2 AND "to_weather_id" = 1;
UPDATE "ecobeasts"."weather_transitions" SET "weight" = 46 WHERE "from_weather_id" = 2 AND "to_weather_id" = 4;
UPDATE "ecobeasts"."weather_transitions" SET "weight" = 95 WHERE "from_weather_id" IN (7, 8) AND "to_weather_id" = 1;

INSERT INTO "ecobeasts"."weather_transitions" ("from_weather_id", "to_weather_id", "weight") VALUES
    (2, 7, 2), (2, 8, 2),
    (7, 2, 5), (8, 2, 5);
