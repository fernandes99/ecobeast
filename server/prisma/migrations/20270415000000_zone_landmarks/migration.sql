-- O Naufrágio, o casco e as tocas grandes das Tocas (.specs/more-zones/05-shipwreck.md).
-- O Naufrágio não é faixa (share 0): o assignZones faz a mancha na Praia encostada no mar.

INSERT INTO "ecobeasts"."biome_zones" ("id", "slug", "biome_id", "name", "share", "sort_order") VALUES
    (69, 'beach_wreck', 10, 'Naufrágio', 0, 5);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."biome_zones"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."biome_zones"));

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (237, 'wreck_hull', 'Casco naufragado', 2, 8),
    (238, 'big_burrow', 'Toca grande', 1, 6),
    (239, 'big_burrow_mound', 'Montículo da toca', 1, 6);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (237, 0, 0, true, ARRAY[-78, -20, -66, -8, 44, -18, 56, -30, 44, -38, -62, -30]),
    (237, 2, 0, true, ARRAY[-70, -22, -60, -10, 4, -22, 14, -32, 2, -42, -58, -32]),
    (238, 0, 0, true, ARRAY[-30, -22, -15, -6, 15, -6, 30, -22, 15, -38, -15, -38]),
    (239, 0, 0, true, ARRAY[-38, -20, -19, -6, 19, -6, 38, -20, 19, -34, -19, -34]);
