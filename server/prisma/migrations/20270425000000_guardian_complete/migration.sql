-- O Guardião completo: os estados Provocado e Guardado e as Técnicas Provocar, Grito de Guerra e Escudo Vivo (.specs/creature-roles/04-guardian-complete.md).

INSERT INTO "ecobeasts"."status_conditions" ("id", "slug", "name", "is_volatile", "description") VALUES
    (12, 'provoked', 'Provocado', true, 'Só usa Técnicas de dano e, se alcança quem provocou, mira nele. Dura 2 vezes.'),
    (13, 'guarded', 'Guardado', true, 'Um aliado ao lado toma no lugar dele os golpes de um alvo, até a próxima vez desse aliado.');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."status_conditions"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."status_conditions"));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (153, 'provocar', 'Provocar', 'Encara um inimigo a até 3 hexágonos e o desafia. Por 2 vezes, ele só ataca, e mira em quem provocou se alcançar.', 13, 3, 0, 100, 15, 0, 0, 1, false, 1, 1, 1, 3, false, NULL, NULL, 2),
    (154, 'grito_de_guerra', 'Grito de Guerra', 'Solta um grito que chama para a briga os inimigos à frente. Por 2 vezes, eles só atacam, e miram em quem gritou se alcançarem.', 13, 3, 0, 90, 5, 0, 0, 1, false, 1, 1, 3, 2, false, NULL, NULL, 4),
    (155, 'escudo_vivo', 'Escudo Vivo', 'Fica na frente de um aliado ao lado. Até a próxima vez, toma no lugar dele os golpes de um alvo.', 13, 3, 0, 0, 10, 0, 0, 4, false, 1, 1, 1, 1, false, NULL, NULL, 2);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (682, 153, 1, 1, 100, NULL, 12, NULL, NULL, NULL),
    (683, 154, 1, 1, 100, NULL, 12, NULL, NULL, NULL),
    (684, 155, 1, 1, 100, NULL, 13, NULL, NULL, NULL);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (43, 153, 1, 10),
    (44, 153, 1, 10),
    (44, 154, 1, 40),
    (33, 155, 1, 26),
    (34, 155, 1, 26),
    (35, 155, 1, 26);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
