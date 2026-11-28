-- A linha do Kidzen: a cabra montesa meditadora, de Psíquico com o Terra na Summitra, a primeira linha que começa em Psíquico e o primeiro Suporte Protetor, que evolui nos níveis 16 e 34 (.specs/kidzen-line/01-kidzen-line.md).

INSERT INTO "ecobeasts"."species" ("id", "slug", "name", "description", "growth_rate_id", "rarity_id", "base_xp_yield", "capture_rate", "gender_ratio", "height_m", "weight_kg", "evolves_from_species_id") VALUES
    (51, 'kidzen', 'Kidzen', 'Fecha os olhos e cruza as patinhas para meditar como os mais velhos, mas espia com um olho só. Não aguenta ficar parado por muito tempo e logo sai pulando de pedra em pedra.', 2, 1, 52, 75, 0.5, 0.5, 8.0, NULL),
    (52, 'mantrock', 'Mantrock', 'Repete o mesmo mantra até as pedrinhas em volta dos chifres flutuarem. É teimoso: quando escolhe proteger alguém, finca os cascos e não sai da frente por nada.', 2, 1, 138, 45, 0.5, 0.9, 35.0, 51),
    (53, 'summitra', 'Summitra', 'Medita no ponto mais alto da montanha desde antes de o sol nascer. O anel de pedras atrás da cabeça vira escudo para quem está perto, e quem fica ao lado dela para de ter medo.', 2, 1, 220, 25, 0.5, 1.4, 90.0, 52);
INSERT INTO "ecobeasts"."species_elements" ("species_id", "slot", "element_id") VALUES
    (51, 1, 10),
    (52, 1, 10),
    (53, 1, 10),
    (53, 2, 5);
INSERT INTO "ecobeasts"."species_stats" ("species_id", "stat_id", "base_value", "training_yield") VALUES
    (51, 1, 50, 0),
    (51, 2, 35, 0),
    (51, 3, 60, 1),
    (51, 4, 45, 0),
    (51, 5, 55, 0),
    (51, 6, 55, 0),
    (52, 1, 70, 0),
    (52, 2, 45, 0),
    (52, 3, 85, 2),
    (52, 4, 55, 0),
    (52, 5, 75, 0),
    (52, 6, 70, 0),
    (53, 1, 95, 0),
    (53, 2, 60, 0),
    (53, 3, 110, 2),
    (53, 4, 75, 0),
    (53, 5, 95, 1),
    (53, 6, 85, 0);
INSERT INTO "ecobeasts"."species_traits" ("species_id", "trait_id", "slot", "is_hidden") VALUES
    (51, 4, 1, false),
    (51, 6, 3, true),
    (52, 4, 1, false),
    (52, 6, 3, true),
    (53, 4, 1, false),
    (53, 6, 3, true);
INSERT INTO "ecobeasts"."species_skills" ("species_id", "skill_id", "skill_learn_method_id", "level") VALUES
    (51, 48, 1, 1),
    (51, 47, 1, 9),
    (52, 48, 1, 1),
    (52, 47, 1, 9),
    (52, 44, 1, 22),
    (52, 46, 1, 26),
    (53, 48, 1, 1),
    (53, 47, 1, 9),
    (53, 44, 1, 22),
    (53, 46, 1, 26),
    (53, 50, 1, 38);
INSERT INTO "ecobeasts"."evolutions" ("id", "species_id", "evolved_species_id", "evolution_trigger_id", "min_level") VALUES
    (73, 51, 52, 1, 16),
    (74, 52, 53, 1, 34);
INSERT INTO "ecobeasts"."species_biomes" ("species_id", "biome_id", "rate") VALUES
    (51, 5, 35),
    (51, 3, 20),
    (52, 5, 10),
    (52, 3, 5),
    (53, 5, 3),
    (53, 3, 1);
INSERT INTO "ecobeasts"."species_biome_zones" ("species_id", "biome_zone_id", "rate_percent") VALUES
    (51, 20, 200),
    (52, 20, 200),
    (53, 20, 200);
INSERT INTO "ecobeasts"."species_day_phases" ("species_id", "day_phase_id") VALUES
    (51, 1),
    (51, 2),
    (51, 3),
    (52, 1),
    (52, 2),
    (52, 3),
    (53, 1),
    (53, 2),
    (53, 3);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."species"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."species"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."evolutions"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."evolutions"));
