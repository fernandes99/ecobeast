-- O Limpo em uns 40% do tempo: de 10 a 23 minutos (.specs/weather/06-weather-balance.md).

UPDATE "ecobeasts"."weathers" SET "min_seconds" = 600, "max_seconds" = 1380 WHERE "id" = 1;
