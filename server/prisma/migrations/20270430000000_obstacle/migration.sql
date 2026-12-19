-- O Obstáculo: a marca que bloqueia e as Técnicas Parede de Favo, Colmeia Viva e Pilar de Pedra (.specs/creature-roles/09-obstacle.md).

ALTER TABLE "ecobeasts"."ground_effects" ADD COLUMN "blocks" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "ecobeasts"."ground_effects" ADD CONSTRAINT "ground_effects_blocks_check"
    CHECK (NOT "blocks" OR ("damage_percent" IS NULL AND "heal_percent" IS NULL AND "status_condition_id" IS NULL));

INSERT INTO "ecobeasts"."ground_effects" ("id", "slug", "name", "color_hex", "blocks") VALUES
    (13, 'honeycomb', 'Favo de Cera', '#C98A2E', true),
    (14, 'rock', 'Rocha', '#8A7F72', true);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."ground_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."ground_effects"));

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (164, 'parede_de_favo', 'Parede de Favo', 'Ergue uma parede de favo de cera num hexágono a até 2 de distância. Ninguém passa por ela, e os golpes em linha param nela.', 15, 3, 0, 0, 10, 0, 0, 1, false, 1, 1, 1, 2, false, 13, 6, 3),
    (165, 'colmeia_viva', 'Colmeia Viva', 'Levanta três paredes de favo em triângulo a até 2 de distância. Elas fecham o caminho por pouco tempo.', 15, 3, 0, 0, 5, 0, 0, 1, false, 1, 1, 3, 2, false, 13, 4, 4),
    (166, 'pilar_de_pedra', 'Pilar de Pedra', 'Faz subir do chão um pilar de pedra num hexágono a até 2 de distância. Ninguém passa por ele, e os golpes em linha param nele.', 5, 3, 0, 0, 10, 0, 0, 1, false, 1, 1, 1, 2, false, 14, 6, 3);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (49, 164, 1, 30),
    (50, 165, 1, 44),
    (14, 166, 1, 38);
