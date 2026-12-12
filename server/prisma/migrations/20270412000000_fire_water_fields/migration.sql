-- A Fogueira do Ruvo e do Snelt e o Charco do Nilu, no nível 7 (.specs/starter-skills/05-fire-water-fields.md).

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (148, 'fogueira', 'Fogueira', 'Acende uma fogueirinha num hexágono a até 2 de distância. Quem para no chão em chamas se queima.', 1, 3, 0, 0, 20, 0, 0, 1, false, 1, 1, 1, 2, false, 1, 6, 3),
    (149, 'charco', 'Charco', 'Alaga um hexágono a até 2 de distância. Quem para no charco fica Encharcado.', 2, 3, 0, 0, 20, 0, 0, 1, false, 1, 1, 1, 2, false, 11, 6, 3);

UPDATE "ecobeasts"."species_skills" SET "level" = 12
WHERE "skill_learn_method_id" = 1 AND "species_id" IN (4, 5, 6)
    AND "skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'jato_de_mare');

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (1, 148, 1, 7),
    (2, 148, 1, 7),
    (3, 148, 1, 7),
    (38, 148, 1, 7),
    (39, 148, 1, 7),
    (40, 148, 1, 7),
    (4, 149, 1, 7),
    (5, 149, 1, 7),
    (6, 149, 1, 7);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
