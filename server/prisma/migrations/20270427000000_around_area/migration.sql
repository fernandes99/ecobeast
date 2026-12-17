-- A área em volta: a forma Em volta, o Grito de Guerra e a Ovação em volta e a Técnica Chá para Todos (.specs/creature-roles/06-around-area.md).

INSERT INTO "ecobeasts"."area_shapes" ("id", "slug", "name") VALUES
    (4, 'around', 'Em volta');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."area_shapes"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."area_shapes"));

UPDATE "ecobeasts"."skills" SET "area_shape_id" = 4, "range" = 2,
    "description" = 'Solta um grito que chama para a briga os inimigos a até 2 hexágonos, de todos os lados. Por 2 vezes, eles só atacam, e miram em quem gritou se alcançarem.'
    WHERE "id" = 154;
UPDATE "ecobeasts"."skills" SET "area_shape_id" = 4, "range" = 2,
    "description" = 'Abre as asas, faz festa e chove confete em si mesma e nos aliados a até 2 hexágonos. Sobe muito o Ataque e o Ataque Especial de todos.'
    WHERE "id" = 127;

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (159, 'cha_para_todos', 'Chá para Todos', 'Serve uma rodada de chá quente para si e para os aliados ao lado, resmungando que ninguém agradece. Recupera um quarto do HP de cada um.', 13, 3, 0, 0, 5, 0, 0, 4, false, 1, 1, 4, 1, false, NULL, NULL, 4);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (688, 159, 3, 1, 100, NULL, NULL, NULL, NULL, 25);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (32, 159, 1, 30);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
