-- As casas de teste de 3 tamanhos geradas pelo PixelLab, 4 variantes cada, na categoria Casas
-- (.specs/pixellab-houses/05-house-sizes.md). As janelas e as lanternas acendem à noite.

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (200, 'pixellab_cottage_small', 'Casa pequena PixelLab (teste)', 4, 1),
    (201, 'pixellab_fisher_hut', 'Cabana de pescador PixelLab (teste)', 4, 1),
    (202, 'pixellab_townhouse', 'Sobrado PixelLab (teste)', 4, 1);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_blocks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_blocks"));
INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (200, 1, 0, true, ARRAY[-34, -2, 34, -2, 34, -12, -34, -12]),
    (200, 2, 0, true, ARRAY[-32, -2, 32, -2, 32, -12, -32, -12]),
    (200, 3, 0, true, ARRAY[-34, -2, 34, -2, 34, -12, -34, -12]),
    (200, 4, 0, true, ARRAY[-34, -2, 34, -2, 34, -12, -34, -12]),
    (201, 1, 0, true, ARRAY[-41, -2, 41, -2, 41, -14, -41, -14]),
    (201, 2, 0, true, ARRAY[-41, -2, 41, -2, 41, -14, -41, -14]),
    (201, 3, 0, true, ARRAY[-43, -2, 43, -2, 43, -14, -43, -14]),
    (201, 4, 0, true, ARRAY[-42, -2, 42, -2, 42, -14, -42, -14]),
    (202, 1, 0, true, ARRAY[-53, -2, 53, -2, 53, -14, -53, -14]),
    (202, 2, 0, true, ARRAY[-53, -2, 53, -2, 53, -14, -53, -14]),
    (202, 3, 0, true, ARRAY[-54, -2, 54, -2, 54, -14, -54, -14]),
    (202, 4, 0, true, ARRAY[-52, -2, 52, -2, 52, -14, -52, -14]);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_lights"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_lights"));
INSERT INTO "ecobeasts"."prop_type_lights" ("prop_type_id", "variant", "position", "x", "y", "radius", "color") VALUES
    (200, 1, 0, 15, -29, 7, 'ffcf70'),
    (200, 2, 0, -21, -27, 5, 'ffcf70'),
    (200, 2, 1, -8, -26, 5, 'ffcf70'),
    (200, 3, 0, -20, -28, 6, 'ffcf70'),
    (200, 4, 0, 20, -30, 6, 'ffcf70'),
    (200, 4, 1, -36, -27, 5, 'ffcf70'),
    (201, 1, 0, 22, -48, 7, 'ffcf70'),
    (201, 1, 1, 43, -47, 5, 'ffcf70'),
    (201, 2, 0, -24, -46, 7, 'ffcf70'),
    (201, 2, 1, 24, -46, 7, 'ffcf70'),
    (201, 3, 0, -22, -45, 6, 'ffcf70'),
    (201, 3, 1, -11, -49, 5, 'ffcf70'),
    (201, 4, 0, 23, -40, 6, 'ffcf70'),
    (202, 1, 0, -38, -87, 5, 'ffcf70'),
    (202, 1, 1, 37, -87, 5, 'ffcf70'),
    (202, 1, 2, -37, -54, 6, 'ffcf70'),
    (202, 1, 3, -1, -58, 6, 'ffcf70'),
    (202, 1, 4, 37, -54, 6, 'ffcf70'),
    (202, 1, 5, -37, -22, 6, 'ffcf70'),
    (202, 1, 6, 37, -22, 6, 'ffcf70'),
    (202, 2, 0, -1, -88, 6, 'ffcf70'),
    (202, 2, 1, -1, -60, 8, 'ffcf70'),
    (202, 3, 0, -34, -98, 5, 'ffcf70'),
    (202, 3, 1, 31, -98, 5, 'ffcf70'),
    (202, 3, 2, -37, -67, 6, 'ffcf70'),
    (202, 3, 3, 0, -68, 6, 'ffcf70'),
    (202, 3, 4, 35, -67, 6, 'ffcf70'),
    (202, 3, 5, -37, -28, 6, 'ffcf70'),
    (202, 3, 6, 35, -28, 6, 'ffcf70'),
    (202, 4, 0, -18, -91, 5, 'ffcf70'),
    (202, 4, 1, 37, -92, 5, 'ffcf70'),
    (202, 4, 2, -1, -65, 7, 'ffcf70'),
    (202, 4, 3, -33, -29, 6, 'ffcf70'),
    (202, 4, 4, 0, -29, 6, 'ffcf70'),
    (202, 4, 5, 35, -28, 6, 'ffcf70');
