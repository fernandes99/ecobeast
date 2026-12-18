-- O Escudo: o efeito Escudo e as Técnicas Escudo de Rocha, Égide e Véu de Luz (.specs/creature-roles/07-shield.md).

INSERT INTO "ecobeasts"."effect_types" ("id", "slug", "name") VALUES
    (18, 'shield', 'Escudo');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."effect_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."effect_types"));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (160, 'escudo_de_rocha', 'Escudo de Rocha', 'Ergue placas de pedra em volta de um aliado a até 2 hexágonos, ou de si mesma, e cruza os braços como quem diz que dali ninguém passa. Dá um escudo de um quarto do HP, que segura todo dano até quebrar.', 5, 3, 0, 0, 10, 0, 0, 4, false, 1, 1, 1, 2, false, NULL, NULL, 3),
    (161, 'egide', 'Égide', 'Fecha os olhos e firma o pensamento até o ar em volta endurecer. Ela e os aliados ao lado ganham um escudo de 15% do HP, que segura todo dano até quebrar.', 10, 3, 0, 0, 5, 0, 0, 4, false, 1, 1, 4, 1, false, NULL, NULL, 4),
    (162, 'veu_de_luz', 'Véu de Luz', 'Abre o casco e espalha uma luz que gruda em si mesmo ou num aliado ao lado. Dá um escudo de um quinto do HP, que segura todo dano até quebrar.', 12, 3, 0, 0, 10, 0, 0, 4, false, 1, 1, 1, 1, false, NULL, NULL, 3);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (689, 160, 18, 1, 100, NULL, NULL, NULL, NULL, 25),
    (690, 161, 18, 1, 100, NULL, NULL, NULL, NULL, 15),
    (691, 162, 18, 1, 100, NULL, NULL, NULL, NULL, 20);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (53, 160, 1, 30),
    (53, 161, 1, 46),
    (35, 162, 1, 30);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
