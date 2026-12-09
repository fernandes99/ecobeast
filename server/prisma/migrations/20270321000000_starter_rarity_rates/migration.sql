-- Os 9 iniciais na escala de Raro, pela game-data/10.

-- Captura (capture_rate).
UPDATE "ecobeasts"."species" SET "capture_rate" = 40 WHERE "id" IN (1, 4, 7); -- Ruvo, Nilu e Seedlet, 1ª forma
UPDATE "ecobeasts"."species" SET "capture_rate" = 25 WHERE "id" IN (2, 5, 8); -- Ruvak, Nilgar e Grovequill, 2ª forma
UPDATE "ecobeasts"."species" SET "capture_rate" = 15 WHERE "id" IN (3, 6, 9); -- Ruvaroth, Nilgorr e Arbornix, finais

-- Nascimento por bioma (species_biomes.rate, o peso dentro do bioma).
UPDATE "ecobeasts"."species_biomes" AS b SET "rate" = v.rate
FROM (VALUES
  (1, 1, 15), (1, 2, 3), (1, 3, 8), (1, 4, 13), (1, 5, 5), (1, 8, 10), (1, 13, 5), -- Ruvo
  (2, 1, 3), (2, 2, 1), (2, 3, 4), (2, 4, 5), (2, 5, 5), (2, 8, 4), (2, 13, 4),     -- Ruvak
  (3, 1, 1), (3, 3, 2), (3, 4, 1), (3, 5, 2), (3, 8, 1), (3, 13, 2),                -- Ruvaroth
  (4, 1, 1), (4, 2, 1), (4, 6, 15), (4, 7, 5), (4, 9, 2), (4, 10, 8),               -- Nilu
  (5, 1, 1), (5, 2, 1), (5, 6, 5), (5, 7, 3), (5, 9, 1), (5, 10, 1),                -- Nilgar
  (6, 6, 1), (6, 7, 2), (6, 10, 1),                                                 -- Nilgorr
  (7, 1, 8), (7, 2, 15), (7, 3, 1), (7, 4, 2), (7, 5, 1), (7, 8, 1), (7, 10, 2),    -- Seedlet
  (8, 1, 2), (8, 2, 5), (8, 3, 1), (8, 4, 1), (8, 5, 1),                            -- Grovequill
  (9, 1, 1), (9, 2, 2), (9, 4, 1), (9, 5, 1)                                        -- Arbornix
) AS v(species_id, biome_id, rate)
WHERE b."species_id" = v.species_id AND b."biome_id" = v.biome_id;
