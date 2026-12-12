-- Quem nasce mais em cada zona nova, aprovado pelo dono em 2026-12-12 (.specs/more-zones/01-zones-current-art.md, RF-05).
-- Só quem já nasce no bioma da zona; o Musgal de pedra fica sem exceção. Só as espécies que existem.
INSERT INTO "ecobeasts"."species_biome_zones" ("species_id", "biome_zone_id", "rate_percent")
SELECT "v"."species_id", "v"."biome_zone_id", "v"."rate_percent"
FROM (VALUES
    (36, 41, 200), (43, 41, 150),
    (20, 42, 200), (7, 42, 150),
    (25, 43, 200),
    (31, 44, 200), (15, 44, 150),
    (51, 46, 200), (52, 46, 150),
    (42, 47, 200), (16, 47, 150),
    (23, 48, 200), (13, 48, 150),
    (41, 49, 200), (10, 49, 150),
    (33, 50, 200), (17, 50, 150),
    (15, 51, 200), (29, 51, 150),
    (11, 52, 200),
    (42, 53, 200), (11, 53, 150),
    (38, 54, 200), (40, 54, 150),
    (1, 55, 200),
    (39, 56, 200)
) AS "v" ("species_id", "biome_zone_id", "rate_percent")
WHERE EXISTS (SELECT 1 FROM "ecobeasts"."species" "s" WHERE "s"."id" = "v"."species_id");
