-- A Arrancada Flamejante, que avança em linha reta e deixa o chão em chamas por onde passou (.specs/starter-skills/07-fire-dash.md).

INSERT INTO "ecobeasts"."effect_types" ("id", "slug", "name") VALUES (13, 'dash', 'Avançar');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."effect_types"', 'id'), GREATEST((SELECT max("id") FROM "ecobeasts"."effect_types"), (SELECT last_value FROM "ecobeasts"."effect_types_id_seq")));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (150, 'arrancada_flamejante', 'Arrancada Flamejante', 'Dispara em linha reta até um hexágono livre a até 2 de distância e acerta quem estiver no caminho. Deixa o chão em chamas por onde passou.', 1, 1, 55, 100, 15, 0, 0, 1, true, 1, 1, 2, 2, true, 1, 4, 2);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (679, 150, 13, 1, 100, 2, NULL, NULL, NULL, NULL);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (1, 150, 1, 26),
    (2, 150, 1, 26),
    (3, 150, 1, 26);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
