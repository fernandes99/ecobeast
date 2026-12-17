-- O Posicionador completo: os efeitos Empurrar e Puxar e as Técnicas Sopro Forte, Tufão e Atração (.specs/creature-roles/05-positioner-complete.md).

INSERT INTO "ecobeasts"."effect_types" ("id", "slug", "name") VALUES
    (16, 'push', 'Empurrar'),
    (17, 'pull', 'Puxar');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."effect_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."effect_types"));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (156, 'sopro_forte', 'Sopro Forte', 'Sopra forte num inimigo a até 2 hexágonos e o empurra 1 hexágono para longe. Se ele bater na borda ou em outro Ecobeast, os dois se machucam.', 6, 2, 40, 100, 15, 0, 0, 1, false, 1, 1, 1, 2, false, NULL, NULL, 2),
    (157, 'tufao', 'Tufão', 'Um tufão que empurra o inimigo 2 hexágonos para longe. Se ele bater na borda ou em outro Ecobeast, os dois se machucam.', 6, 2, 65, 90, 10, 0, 0, 1, false, 1, 1, 1, 3, false, NULL, NULL, 3),
    (158, 'atracao', 'Atração', 'Puxa um inimigo a até 4 hexágonos para 2 hexágonos mais perto. Se ele bater em outro Ecobeast no caminho, os dois se machucam.', 14, 3, 0, 90, 10, 0, 0, 1, false, 1, 1, 1, 4, false, NULL, NULL, 3);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent", "value") VALUES
    (685, 156, 16, 1, 100, NULL, NULL, NULL, NULL, 10, 1),
    (686, 157, 16, 1, 100, NULL, NULL, NULL, NULL, 10, 2),
    (687, 158, 17, 1, 100, NULL, NULL, NULL, NULL, 10, 2);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (15, 156, 1, 18),
    (16, 156, 1, 18),
    (16, 157, 1, 40),
    (37, 158, 1, 28);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
