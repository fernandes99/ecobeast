-- A vez a mais: o efeito Vez a mais e a Técnica Bis! (.specs/creature-roles/08-extra-vez.md).

INSERT INTO "ecobeasts"."effect_types" ("id", "slug", "name") VALUES
    (19, 'extra_vez', 'Vez a mais');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."effect_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."effect_types"));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (163, 'bis', 'Bis!', 'Grita ''bis!'' tão alto que um aliado a até 2 hexágonos volta ao palco na hora. Ele ganha uma vez a mais logo depois dela.', 10, 3, 0, 0, 5, 0, 0, 4, false, 1, 1, 1, 2, false, NULL, NULL, 5);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (692, 163, 19, 1, 100, NULL, NULL, NULL, NULL, NULL);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (47, 163, 1, 34);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
