-- O Curandeiro completo: os efeitos Reviver e Limpar estados e as Técnicas Primeiros Socorros e Chá de Ervas (.specs/creature-roles/03-healer-complete.md).

INSERT INTO "ecobeasts"."effect_types" ("id", "slug", "name") VALUES
    (14, 'revive', 'Reviver'),
    (15, 'cleanse', 'Limpar estados');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."effect_types"', 'id'), GREATEST((SELECT max("id") FROM "ecobeasts"."effect_types"), (SELECT last_value FROM "ecobeasts"."effect_types_id_seq")));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (151, 'primeiros_socorros', 'Primeiros Socorros', 'Remexe a bolsa, bufando, e põe de pé um aliado caído. Ele volta com um quarto do HP, perto dela se houver lugar no campo.', 13, 3, 0, 0, 5, 0, 0, 4, false, 1, 1, 1, 1, false, NULL, NULL, 5),
    (152, 'cha_de_ervas', 'Chá de Ervas', 'Faz um aliado a até 2 hexágonos engolir um chá amargo. Tira os estados ruins dele.', 13, 3, 0, 0, 10, 0, 0, 4, false, 1, 1, 1, 2, false, NULL, NULL, 3);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (680, 151, 14, 1, 100, NULL, NULL, NULL, NULL, 25),
    (681, 152, 15, 1, 100, NULL, NULL, NULL, NULL, NULL);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (31, 152, 1, 12),
    (32, 152, 1, 12),
    (32, 151, 1, 32);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
