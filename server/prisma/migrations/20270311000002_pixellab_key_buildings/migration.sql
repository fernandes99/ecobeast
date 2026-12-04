-- O Refúgio e a Loja de teste gerados pelo PixelLab, 4 variantes cada, na categoria Prédios
-- (.specs/pixellab-houses/03-key-buildings.md). As janelas do Refúgio e a vitrine da Loja acendem à noite.

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (197, 'pixellab_refuge', 'Refúgio PixelLab (teste)', 4, 2),
    (198, 'pixellab_shop', 'Loja PixelLab (teste)', 4, 2);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_blocks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_blocks"));
INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (197, 1, 0, true, ARRAY[-44, -2, 44, -2, 44, -14, -44, -14]),
    (197, 2, 0, true, ARRAY[-49, -2, 49, -2, 49, -14, -49, -14]),
    (197, 3, 0, true, ARRAY[-47, -2, 47, -2, 47, -14, -47, -14]),
    (197, 4, 0, true, ARRAY[-46, -2, 46, -2, 46, -14, -46, -14]),
    (198, 1, 0, true, ARRAY[-48, -2, 48, -2, 48, -14, -48, -14]),
    (198, 2, 0, true, ARRAY[-47, -2, 47, -2, 47, -14, -47, -14]),
    (198, 3, 0, true, ARRAY[-48, -2, 48, -2, 48, -14, -48, -14]),
    (198, 4, 0, true, ARRAY[-47, -2, 47, -2, 47, -14, -47, -14]);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_lights"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_lights"));
INSERT INTO "ecobeasts"."prop_type_lights" ("prop_type_id", "variant", "position", "x", "y", "radius", "color") VALUES
    (197, 1, 0, -29, -30, 8, 'ffcf70'),
    (197, 1, 1, 26, -30, 8, 'ffcf70'),
    (197, 2, 0, -21, -28, 8, 'ffcf70'),
    (197, 2, 1, 27, -31, 8, 'ffcf70'),
    (197, 3, 0, -33, -32, 8, 'ffcf70'),
    (197, 3, 1, 27, -32, 8, 'ffcf70'),
    (197, 4, 0, -32, -36, 8, 'ffcf70'),
    (197, 4, 1, 27, -36, 8, 'ffcf70'),
    (198, 1, 0, 16, -27, 10, 'ffcf70'),
    (198, 2, 0, -21, -27, 10, 'ffcf70'),
    (198, 3, 0, 19, -28, 10, 'ffcf70'),
    (198, 4, 0, -14, -28, 10, 'ffcf70');
