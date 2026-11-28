-- A captura e a taxa de nascer da linha do Kidzen na raridade nova: o Kidzen e o Mantrock Incomuns, como o Hopling, e a Summitra Rara, como o Prismback (.specs/kidzen-line/01-kidzen-line.md).

UPDATE "ecobeasts"."species" SET "capture_rate" = 45 WHERE "id" = 51;
UPDATE "ecobeasts"."species" SET "capture_rate" = 30 WHERE "id" = 52;
UPDATE "ecobeasts"."species" SET "capture_rate" = 15 WHERE "id" = 53;
UPDATE "ecobeasts"."species_biomes" SET "rate" = 25 WHERE "species_id" = 51 AND "biome_id" = 5;
UPDATE "ecobeasts"."species_biomes" SET "rate" = 15 WHERE "species_id" = 51 AND "biome_id" = 3;
