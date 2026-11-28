-- A linha do Kidzen na escala de captura e de taxa por raridade (.specs/game-data/09-rarity-rates.md): o Kidzen e o Mantrock Incomuns e a Summitra Rara (.specs/kidzen-line/01-kidzen-line.md).

UPDATE "ecobeasts"."species" SET "capture_rate" = 55 WHERE "id" = 51;
UPDATE "ecobeasts"."species" SET "capture_rate" = 35 WHERE "id" = 52;
UPDATE "ecobeasts"."species_biomes" SET "rate" = 2 WHERE "species_id" = 53 AND "biome_id" = 5;
