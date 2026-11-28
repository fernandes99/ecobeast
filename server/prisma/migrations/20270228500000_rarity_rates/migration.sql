-- As taxas dos Ecobeasts que mudaram de raridade em 2026-11-28, pela escala da game-data/09.

-- Captura (capture_rate).
UPDATE "ecobeasts"."species" SET "capture_rate" = 75 WHERE "id" = 12;              -- Clod, Comum 1ª forma
UPDATE "ecobeasts"."species" SET "capture_rate" = 40 WHERE "id" IN (33, 41);       -- Glimshell e Fuzzap, Raros 1ª forma
UPDATE "ecobeasts"."species" SET "capture_rate" = 25 WHERE "id" = 34;              -- Lumoshell, Raro 2ª forma
UPDATE "ecobeasts"."species" SET "capture_rate" = 15 WHERE "id" IN (14, 22, 35, 42); -- Ingot, Noclume, Prismback e Blizzvolt, Raros finais
UPDATE "ecobeasts"."species" SET "capture_rate" = 25 WHERE "id" IN (47, 50);       -- Galafly e Bloomarch, Incomuns finais

-- Nascimento por bioma (species_biomes.rate, o peso dentro do bioma).
UPDATE "ecobeasts"."species_biomes" AS b SET "rate" = v.rate
FROM (VALUES
  (14, 3, 1), (14, 5, 2), (14, 8, 1),          -- Ingot
  (22, 2, 1),                                  -- Noclume
  (33, 3, 12), (33, 10, 8),                    -- Glimshell
  (34, 3, 4), (34, 10, 2),                     -- Lumoshell
  (35, 3, 1), (35, 10, 1),                     -- Prismback
  (41, 5, 3), (41, 9, 12), (41, 12, 6),        -- Fuzzap
  (42, 5, 1), (42, 9, 3), (42, 12, 2),         -- Blizzvolt
  (47, 1, 2), (47, 4, 1),                      -- Galafly
  (50, 1, 2), (50, 4, 1)                       -- Bloomarch
) AS v(species_id, biome_id, rate)
WHERE b."species_id" = v.species_id AND b."biome_id" = v.biome_id;
