-- As 16 zonas que usam a arte de hoje (.specs/more-zones/01-zones-current-art.md).
-- O Pico nevado tem share 0: o gerador o põe pela altura, no miolo da Montanha, e não por faixa.
INSERT INTO "ecobeasts"."biome_zones" ("id", "slug", "biome_id", "name", "share", "sort_order") VALUES
    (41, 'boreal_mushrooms', 2, 'Cogumelal', 12, 4),
    (42, 'boreal_birches', 2, 'Bosque de bétulas', 12, 5),
    (43, 'boreal_deadfall', 2, 'Tronqueira', 12, 6),
    (44, 'hill_grass', 4, 'Capinzal', 20, 4),
    (45, 'stone_moss', 3, 'Musgal de pedra', 25, 3),
    (46, 'mountain_lichen', 5, 'Encosta de líquen', 30, 2),
    (47, 'mountain_snowcap', 5, 'Pico nevado', 0, 3),
    (48, 'desert_sandstone', 8, 'Pedras de arenito', 25, 4),
    (49, 'snow_berries', 9, 'Bosque de Frutas', 20, 4),
    (50, 'beach_rocks', 10, 'Costão', 20, 3),
    (51, 'beach_scrub', 10, 'Restinga', 25, 4),
    (52, 'glacier_cracks', 12, 'Campo de fendas', 30, 2),
    (53, 'glacier_shards', 12, 'Cristais de gelo', 20, 3),
    (54, 'volcano_vents', 13, 'Campo de fumarolas', 25, 2),
    (55, 'volcano_burnt', 13, 'Mata queimada', 25, 3),
    (56, 'volcano_obsidian', 13, 'Obsidiana', 15, 4);

-- A Comum da Montanha, da Praia, da Geleira e do Vulcão divide o bioma com as zonas novas.
UPDATE "ecobeasts"."biome_zones" SET "share" = 50 WHERE "id" IN (5, 10, 35, 38);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."biome_zones"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."biome_zones"));
