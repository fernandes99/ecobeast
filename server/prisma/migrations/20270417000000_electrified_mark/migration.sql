-- A marca Maré Elétrica passa a se chamar Eletrificado (.specs/board-battle/54-ground-mark-vfx.md).
-- O slug electric_tide e a Técnica Maré Elétrica não mudam.

UPDATE "ecobeasts"."ground_effects" SET "name" = 'Eletrificado' WHERE "id" = 5;
