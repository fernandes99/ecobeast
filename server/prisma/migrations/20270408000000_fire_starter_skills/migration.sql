-- A Fagulha e o Bafo Quente no Ruvo e no Snelt, e a Faísca Rápida no nível 9 (.specs/starter-skills/01-ruvo-fire-skills.md).

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (139, 'fagulha', 'Fagulha', 'Solta uma fagulha no primeiro da linha, a até 2 hexágonos, com 10% de chance de deixá-lo Queimado.', 1, 2, 25, 100, 30, 0, 0, 1, false, 1, 1, 2, 2, false, NULL, NULL, 0),
    (140, 'bafo_quente', 'Bafo Quente', 'Sopra um bafo quente à frente, num triângulo de 3 hexágonos colado em quem usa.', 1, 2, 30, 100, 20, 0, 0, 1, false, 1, 1, 3, 1, false, NULL, NULL, 1);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (676, 139, 1, 1, 10, NULL, 1, NULL, NULL, NULL);

UPDATE "ecobeasts"."species_skills" SET "level" = 9
WHERE "skill_id" = 5 AND "skill_learn_method_id" = 1 AND "species_id" IN (1, 2, 3, 38, 39, 40);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (1, 139, 1, 1),
    (2, 139, 1, 1),
    (3, 139, 1, 1),
    (38, 139, 1, 1),
    (39, 139, 1, 1),
    (40, 139, 1, 1),
    (1, 140, 1, 16),
    (2, 140, 1, 16),
    (3, 140, 1, 16),
    (38, 140, 1, 16),
    (39, 140, 1, 16),
    (40, 140, 1, 16);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
