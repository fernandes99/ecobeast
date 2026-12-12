-- Quem nasce mais em cada zona da fase 04, aprovado pelo dono em 2026-12-12 (.specs/more-zones/04-zones-new-art.md, RF-06).
-- Só quem já nasce no bioma da zona. Só as espécies que existem.
INSERT INTO "ecobeasts"."species_biome_zones" ("species_id", "biome_zone_id", "rate_percent")
SELECT "v"."species_id", "v"."biome_zone_id", "v"."rate_percent"
FROM (VALUES
    (15, 57, 200), (48, 57, 150),
    (43, 58, 200), (4, 58, 150),
    (7, 59, 200), (43, 59, 150),
    (31, 60, 200), (45, 60, 150),
    (12, 61, 200), (23, 61, 150),
    (33, 62, 200), (51, 62, 150),
    (38, 63, 200), (13, 63, 150),
    (16, 64, 200),
    (29, 65, 200), (23, 65, 150),
    (10, 66, 200), (41, 66, 150),
    (17, 67, 200), (4, 67, 150),
    (18, 68, 200), (5, 68, 150)
) AS "v" ("species_id", "biome_zone_id", "rate_percent")
WHERE EXISTS (SELECT 1 FROM "ecobeasts"."species" "s" WHERE "s"."id" = "v"."species_id");
