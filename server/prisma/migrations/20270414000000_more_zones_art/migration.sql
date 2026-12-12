-- As 12 zonas que usam as decorações novas (.specs/more-zones/04-zones-new-art.md).
-- O Brejo tem share 0: o gerador o põe na beira dos lagos e dos rios, e não por faixa.
-- O Recife e o Recife fundo ficam fora das faixas dos mapas de clima Frio.
INSERT INTO "ecobeasts"."biome_zones" ("id", "slug", "biome_id", "name", "share", "sort_order") VALUES
    (57, 'temperate_orchard', 1, 'Pomar silvestre', 10, 6),
    (58, 'temperate_marsh', 1, 'Brejo', 0, 7),
    (59, 'boreal_moss', 2, 'Musgal', 12, 7),
    (60, 'hill_heather', 4, 'Urzal', 15, 5),
    (61, 'hill_burrows', 4, 'Tocas', 10, 6),
    (62, 'stone_crystals', 3, 'Cristais', 15, 4),
    (63, 'stone_cracks', 3, 'Fendas', 20, 5),
    (64, 'mountain_nests', 5, 'Ninhal', 20, 3),
    (65, 'desert_bones', 8, 'Ossada', 10, 5),
    (66, 'snow_birches', 9, 'Bétulas nevadas', 20, 5),
    (67, 'wshallow_reef', 6, 'Recife', 15, 5),
    (68, 'wdeep_reef', 7, 'Recife fundo', 15, 5);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."biome_zones"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."biome_zones"));
