-- As Técnicas físicas de Água do Nilu, o Borrifo no nível 5 e a Maré Vazante que drena (.specs/starter-skills/02-nilu-water-skills.md).

INSERT INTO "ecobeasts"."skills" ("id", "slug", "name", "description", "element_id", "skill_category_id", "power", "accuracy", "max_pp", "priority", "crit_stage", "skill_target_id", "makes_contact", "min_hits", "max_hits", "area_shape_id", "range", "pierces", "ground_effect_id", "ground_turns", "cooldown") VALUES
    (141, 'borrifo', 'Borrifo', 'Borrifa água no primeiro da linha, a até 2 hexágonos.', 2, 2, 25, 100, 30, 0, 0, 1, false, 1, 1, 2, 2, false, NULL, NULL, 0),
    (142, 'estalo_d_agua', 'Estalo d''Água', 'Estala a pinça com tanta força que solta um jato curto de água no alvo colado.', 2, 1, 35, 100, 30, 0, 0, 1, true, 1, 1, 1, 1, false, NULL, NULL, 0),
    (143, 'mare_vazante', 'Maré Vazante', 'Agarra o alvo e puxa a força dele como a maré que vaza. Recupera metade do dano causado.', 2, 1, 60, 100, 15, 0, 0, 1, true, 1, 1, 1, 1, false, NULL, NULL, 1),
    (144, 'ressaca', 'Ressaca', 'Avança como a ressaca do mar e derruba o alvo com a força da água.', 2, 1, 90, 100, 15, 0, 0, 1, true, 1, 1, 1, 1, false, NULL, NULL, 2),
    (145, 'quebra_mar', 'Quebra-Mar', 'Se joga contra o alvo como uma onda gigante quebrando nas pedras, mas recebe 33% do dano causado.', 2, 1, 120, 85, 5, 0, 0, 1, true, 1, 1, 1, 1, false, NULL, NULL, 3);

INSERT INTO "ecobeasts"."skill_effects" ("id", "skill_id", "effect_type_id", "sort_order", "chance", "skill_target_id", "status_condition_id", "stat_id", "stages", "percent") VALUES
    (677, 143, 4, 1, 100, NULL, NULL, NULL, NULL, 50),
    (678, 145, 5, 1, 100, NULL, NULL, NULL, NULL, 33);

DELETE FROM "ecobeasts"."species_skills"
WHERE "skill_learn_method_id" = 1 AND (
    ("skill_id" = 22 AND "species_id" IN (4, 5, 6))
    OR ("skill_id" = 26 AND "species_id" IN (5, 6))
    OR ("skill_id" = (SELECT "id" FROM "ecobeasts"."skills" WHERE "slug" = 'poca_toxica') AND "species_id" = 6)
);

INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (4, 141, 1, 5),
    (5, 141, 1, 5),
    (6, 141, 1, 5),
    (4, 142, 1, 9),
    (5, 142, 1, 9),
    (6, 142, 1, 9),
    (4, 143, 1, 27),
    (5, 143, 1, 27),
    (6, 143, 1, 27),
    (4, 144, 1, 31),
    (5, 144, 1, 34),
    (6, 144, 1, 34),
    (5, 145, 1, 55),
    (6, 145, 1, 55);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."skills"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skills"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."skill_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."skill_effects"));
