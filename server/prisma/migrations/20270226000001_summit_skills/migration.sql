-- As Técnicas da cabra do cume: a primeira Física de Psíquico, duas que sobem as defesas de um aliado e uma que baixa os ataques de um inimigo (.specs/kidzen-line/02-summit-skills.md).

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (132, 'cabecada_zen', 'Cabeçada Zen', 'Esvazia a mente e dá uma cabeçada certeira com os chifres. Pode deixar o alvo Atordoado.', 10, 1, 70, 95, 15, 0, 0, 1, true, 1, 1, 1, 1, false, NULL, NULL, 1),
    (133, 'mantra_firme', 'Mantra Firme', 'Repete um mantra junto de um aliado a até 2 hexágonos, ou de si mesmo. Aumenta muito a Defesa.', 10, 3, 0, 0, 15, 0, 0, 4, false, 1, 1, 1, 2, false, NULL, NULL, 2),
    (134, 'olhar_teimoso', 'Olhar Teimoso', 'Encara um inimigo a até 3 hexágonos sem piscar, até ele perder a vontade de brigar. Diminui o Ataque e o Ataque Especial dele.', 10, 3, 0, 100, 20, 0, 0, 1, false, 1, 1, 1, 3, false, NULL, NULL, 2),
    (135, 'aura_serena', 'Aura Serena', 'Envolve um aliado a até 3 hexágonos, ou a si mesmo, com a calma do cume e um anel de pedras. Aumenta muito a Defesa Especial e um pouco a Defesa.', 10, 3, 0, 0, 5, 0, 0, 4, false, 1, 1, 1, 3, false, NULL, NULL, 4);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (94, 132, 1, 1, 20, NULL, 9, NULL, NULL, NULL),
    (95, 133, 2, 1, 100, 4, NULL, 3, 2, NULL),
    (96, 134, 2, 1, 100, 1, NULL, 2, -1, NULL),
    (97, 134, 2, 2, 100, 1, NULL, 4, -1, NULL),
    (98, 135, 2, 1, 100, 4, NULL, 5, 2, NULL),
    (99, 135, 2, 2, 100, 4, NULL, 3, 1, NULL);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (51, 132, 1, 6),
    (51, 134, 1, 13),
    (52, 132, 1, 6),
    (52, 134, 1, 13),
    (52, 133, 1, 18),
    (53, 135, 2, 0),
    (53, 132, 1, 6),
    (53, 134, 1, 13),
    (53, 133, 1, 18),
    (53, 135, 1, 42);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
