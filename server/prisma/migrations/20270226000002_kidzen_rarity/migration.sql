-- A raridade da linha do Kidzen, a pedido do dono: o Kidzen e o Mantrock Incomuns e a Summitra Rara (.specs/kidzen-line/01-kidzen-line.md).

UPDATE "ecobeasts"."species" SET "rarity_id" = 2 WHERE "id" IN (51, 52);
UPDATE "ecobeasts"."species" SET "rarity_id" = 3 WHERE "id" = 53;
