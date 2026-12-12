-- A Cerca de Espinhos e o Mergulho da Fênix, e o ritmo e a cura do Seedlet (.specs/starter-skills/03-seedlet-thorn-skills.md).

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (146, 'cerca_de_espinhos', 'Cerca de Espinhos', 'Faz brotar uma moita de espinhos num hexágono a até 2 de distância. Quem para no espinheiro se machuca.', 3, 3, 0, 0, 20, 0, 0, 1, false, 1, 1, 1, 2, false, 4, 6, 3),
    (147, 'mergulho_da_fenix', 'Mergulho da Fênix', 'Mergulha em linha reta, envolto em folhas douradas, até o primeiro da fileira, a até 3 hexágonos. Acerta um ponto fraco com mais facilidade.', 3, 1, 100, 95, 10, 0, 1, 1, true, 1, 1, 2, 3, false, NULL, NULL, 3);

UPDATE "ecobeasts"."species_skills" SET "level" = 13
WHERE "skill_learn_method_id" = 1 AND "species_id" IN (7, 8, 9)
    AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'folha_navalha');

UPDATE "ecobeasts"."species_skills" SET "level" = 11
WHERE "skill_learn_method_id" = 1 AND "species_id" IN (7, 8, 9)
    AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'espinho_venenoso');

UPDATE "ecobeasts"."species_skills" SET "level" = 18
WHERE "skill_learn_method_id" = 1 AND "species_id" IN (7, 8, 9)
    AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'garra_de_espinho');

DELETE FROM "ecobeasts"."species_skills"
WHERE ("skill_learn_method_id" = 2 AND "species_id" = 8
        AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'rasante'))
    OR ("skill_learn_method_id" = 1 AND "species_id" IN (7, 8, 9)
        AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'banho_de_sol'))
    OR ("skill_learn_method_id" = 1 AND "species_id" IN (8, 9)
        AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'cometa_de_polen'))
    OR ("skill_learn_method_id" = 1 AND "species_id" = 9
        AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'explosao_florida'));

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (7, 146, 1, 5),
    (8, 146, 1, 5),
    (9, 146, 1, 5),
    (8, (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'garra_de_espinho'), 2, 0),
    (9, 147, 1, 55);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
