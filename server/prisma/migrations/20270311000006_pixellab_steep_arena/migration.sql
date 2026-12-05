-- A Arena na vista de cima gerada pelo PixelLab, 4 variantes, na categoria Prédios
-- (.specs/pixellab-houses/07-steep-arena.md). Os braseiros e as janelas das torres acendem à noite.

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (208, 'pixellab_steep_arena', 'Arena de telhado alto PixelLab (teste)', 4, 2);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_blocks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_blocks"));
INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (208, 1, 0, true, ARRAY[-55, -2, 55, -2, 55, -16, -55, -16]),
    (208, 2, 0, true, ARRAY[-54, -2, 54, -2, 54, -16, -54, -16]),
    (208, 3, 0, true, ARRAY[-56, -2, 56, -2, 56, -16, -56, -16]),
    (208, 4, 0, true, ARRAY[-52, -2, 52, -2, 52, -16, -52, -16]);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_lights"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_lights"));
INSERT INTO "ecobeasts"."prop_type_lights" ("prop_type_id", "variant", "position", "x", "y", "radius", "color") VALUES
    (208, 3, 0, -27, -23, 14, 'ff9a3c'),
    (208, 3, 1, 26, -23, 14, 'ff9a3c'),
    (208, 3, 2, -53, -46, 5, 'ffcf70'),
    (208, 3, 3, 52, -46, 5, 'ffcf70');
