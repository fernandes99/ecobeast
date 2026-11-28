-- O Clod vira Comum e o Ingot Raro (game-data/08); o Crag segue Incomum.
UPDATE "ecobeasts"."species" SET "rarity_id" = 1 WHERE "id" = 12;
UPDATE "ecobeasts"."species" SET "rarity_id" = 3 WHERE "id" = 14;
