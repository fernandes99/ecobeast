-- As pedras gigantes do mar e os Nenúfares (.specs/more-zones/06-sea-rocks-and-lilies.md).
-- Os Nenúfares não são faixa (share 0): o assignZones os põe só na Água rasa dos lagos.

INSERT INTO "ecobeasts"."biome_zones" ("id", "slug", "biome_id", "name", "share", "sort_order") VALUES
    (70, 'wshallow_lilies', 6, 'Nenúfares', 0, 7);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."biome_zones"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."biome_zones"));

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (240, 'sea_column', 'Coluna do mar', 2, 14),
    (241, 'sea_arch', 'Arco do mar', 1, 14),
    (242, 'sea_boulders', 'Pedras do mar', 1, 14);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (240, 0, 0, true, ARRAY[-30, -20, -15, -8, 15, -8, 30, -20, 15, -32, -15, -32]),
    (241, 0, 0, true, ARRAY[-55, -22, -48, -14, -34, -14, -27, -22, -34, -30, -48, -30]),
    (241, 0, 1, true, ARRAY[29, -22, 36, -14, 50, -14, 57, -22, 50, -30, 36, -30]),
    (242, 0, 0, true, ARRAY[-52, -30, -26, -16, 26, -16, 52, -30, 26, -44, -26, -44]);
