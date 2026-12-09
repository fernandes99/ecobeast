-- O Vínculo: o efeito do item, o Pingente do Afeto e o inicial de quem já joga (.specs/bond/01-bond-rules.md).

ALTER TABLE "ecobeasts"."items" ADD COLUMN "bond_boost" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_bond_boost_check" CHECK ("bond_boost" > 0);

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "capture_bonus", "capture_boost", "xp_boost", "end_turn_heal", "bond_boost", "heal_amount", "cures_status") VALUES
    (21, 'affection_pendant', 'Pingente do Afeto', 'Equipado num Ecobeast, faz o Vínculo dele subir 1 a mais em cada ganho.', 5, 1500, 21, NULL, NULL, NULL, NULL, 1, NULL, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));

-- O inicial de cada Domador é o Ecobeast mais antigo dele (no empate, o menor uid), se ainda tiver o 70 de antes.
UPDATE "ecobeasts"."creature_instances" AS c
SET "bond" = 120
FROM (
    SELECT DISTINCT ON ("player_id") "uid"
    FROM "ecobeasts"."creature_instances"
    ORDER BY "player_id", "caught_at", "uid"
) AS first
WHERE c."uid" = first."uid" AND c."bond" = 70;
