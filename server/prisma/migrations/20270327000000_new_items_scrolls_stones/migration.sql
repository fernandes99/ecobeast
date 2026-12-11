-- new-items/05: os Pergaminhos e as Pedras de Evolução.
UPDATE "ecobeasts"."items" SET "name" = 'Bala de Experiência Pequena' WHERE "id" = 35;
UPDATE "ecobeasts"."items" SET "name" = 'Bala de Experiência Média' WHERE "id" = 36;
UPDATE "ecobeasts"."items" SET "name" = 'Bala de Experiência Grande' WHERE "id" = 37;

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (136, 'redemoinho', 'Redemoinho', 'Um vento que gira em linha e deixa um redemoinho no chão por 3 turnos.', 6, 2, 60, 95, 15, 0, 0, 1, false, 1, 1, 2, 3, false, 3, 3, 2),
    (137, 'mordida_sedenta', 'Mordida Sedenta', 'Uma mordida das sombras que devolve metade do dano em HP.', 11, 1, 65, 100, 15, 0, 0, 1, true, 1, 1, 1, 1, false, NULL, NULL, 2),
    (138, 'guarda_de_ferro', 'Guarda de Ferro', 'Fecha a guarda de metal e se protege dos golpes até a próxima vez.', 8, 3, 0, 0, 10, 4, 0, 2, false, 1, 1, 1, 1, false, NULL, NULL, 3);

INSERT INTO "ecobeasts"."skill_effects" ("skill_id", "effect_type_id", "sort_order", "chance", "percent") VALUES
    (137, (SELECT "id" FROM "ecobeasts"."effect_types" WHERE "slug" = 'drain'), 1, 100, 50),
    (138, (SELECT "id" FROM "ecobeasts"."effect_types" WHERE "slug" = 'protect'), 1, 100, NULL);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));

ALTER TABLE "ecobeasts"."items" ADD COLUMN "teaches_skill_id" INTEGER;
CREATE INDEX "items_teaches_skill_id_idx" ON "ecobeasts"."items"("teaches_skill_id");
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_teaches_skill_id_fkey" FOREIGN KEY ("teaches_skill_id") REFERENCES "ecobeasts"."skills"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "teaches_skill_id", "cures_status") VALUES
    (41, 'scroll_whirlwind', 'Pergaminho: Redemoinho', 'Ensina Redemoinho a um Ecobeast de Vento.', 7, NULL, 41, 136, false),
    (42, 'scroll_thirsty_bite', 'Pergaminho: Mordida Sedenta', 'Ensina Mordida Sedenta a um Ecobeast de Sombra.', 7, NULL, 42, 137, false),
    (43, 'scroll_iron_guard', 'Pergaminho: Guarda de Ferro', 'Ensina Guarda de Ferro a um Ecobeast de Metal.', 7, NULL, 43, 138, false),
    (44, 'ice_stone', 'Pedra do Gelo', 'Faz Fuzzap evoluir, com Vínculo alto.', 8, NULL, 44, NULL, false),
    (45, 'flora_stone', 'Pedra da Flora', 'Faz Nectoad evoluir, a partir do nível 22.', 8, NULL, 45, NULL, false),
    (46, 'fire_stone', 'Pedra do Fogo', 'Faz Smeltrudge evoluir, a partir do nível 32.', 8, NULL, 46, NULL, false),
    (47, 'earth_stone', 'Pedra da Terra', 'Faz Mantrock evoluir, a partir do nível 34.', 8, NULL, 47, NULL, false),
    (48, 'arcane_stone', 'Pedra do Arcano', 'Faz Veilmoth evoluir.', 8, NULL, 48, NULL, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));

ALTER TABLE "ecobeasts"."evolutions" DROP CONSTRAINT "evolutions_item_id_check";
CREATE INDEX "evolutions_item_id_idx" ON "ecobeasts"."evolutions"("item_id");
ALTER TABLE "ecobeasts"."evolutions" ADD CONSTRAINT "evolutions_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "ecobeasts"."items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

UPDATE "ecobeasts"."evolutions" SET "evolution_trigger_id" = 2, "item_id" = 44, "min_level" = NULL, "min_bond" = 220 WHERE "species_id" = (SELECT "id" FROM "ecobeasts"."species" WHERE "name" = 'Fuzzap');
UPDATE "ecobeasts"."evolutions" SET "evolution_trigger_id" = 2, "item_id" = 45, "min_level" = 22 WHERE "species_id" = (SELECT "id" FROM "ecobeasts"."species" WHERE "name" = 'Nectoad');
UPDATE "ecobeasts"."evolutions" SET "evolution_trigger_id" = 2, "item_id" = 46, "min_level" = 32 WHERE "species_id" = (SELECT "id" FROM "ecobeasts"."species" WHERE "name" = 'Smeltrudge');
UPDATE "ecobeasts"."evolutions" SET "evolution_trigger_id" = 2, "item_id" = 47, "min_level" = 34 WHERE "species_id" = (SELECT "id" FROM "ecobeasts"."species" WHERE "name" = 'Mantrock');
UPDATE "ecobeasts"."evolutions" SET "evolution_trigger_id" = 2, "item_id" = 48, "min_level" = NULL WHERE "species_id" = (SELECT "id" FROM "ecobeasts"."species" WHERE "name" = 'Veilmoth');
