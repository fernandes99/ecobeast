-- Os itens equipáveis: os efeitos, o item equipado de cada Ecobeast, a categoria e os 2 primeiros itens (.specs/held-items/01-held-rules.md).

ALTER TABLE "ecobeasts"."items" ADD COLUMN "xp_boost" DOUBLE PRECISION;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "end_turn_heal" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_xp_boost_check" CHECK ("xp_boost" > 0);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_end_turn_heal_check" CHECK ("end_turn_heal" > 0);

ALTER TABLE "ecobeasts"."creature_instances" DROP CONSTRAINT "creature_instances_held_item_id_check";
ALTER TABLE "ecobeasts"."creature_instances" ADD CONSTRAINT "creature_instances_held_item_id_fkey" FOREIGN KEY ("held_item_id") REFERENCES "ecobeasts"."items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

INSERT INTO "ecobeasts"."item_categories" ("id", "slug", "name", "sort_order") VALUES
    (5, 'held', 'Equipáveis', 5);

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "capture_bonus", "capture_boost", "xp_boost", "end_turn_heal", "heal_amount", "cures_status") VALUES
    (19, 'apprentice_ribbon', 'Fita do Aprendiz', 'Equipada num Ecobeast, faz ele ganhar 5% a mais de XP nas lutas.', 5, 1500, 19, NULL, NULL, 1.05, NULL, NULL, false),
    (20, 'restoring_sap', 'Seiva Restauradora', 'Equipada num Ecobeast, recupera 1/16 do HP dele no fim de cada vez na luta.', 5, 2000, 20, NULL, NULL, NULL, 16, NULL, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."item_categories"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."item_categories"));
