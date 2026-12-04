-- A Arena de teste gerada pelo PixelLab, 2 variantes, na categoria Prédios
-- (.specs/pixellab-houses/04-arena.md). Os braseiros e as janelas acendem à noite.

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (199, 'pixellab_arena', 'Arena PixelLab (teste)', 2, 2);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_blocks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_blocks"));
INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (199, 0, 0, true, ARRAY[-60, -2, 60, -2, 60, -16, -60, -16]);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_lights"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_lights"));
INSERT INTO "ecobeasts"."prop_type_lights" ("prop_type_id", "variant", "position", "x", "y", "radius", "color") VALUES
    (199, 1, 0, -31, -29, 16, 'ff9a3c'),
    (199, 1, 1, 29, -29, 16, 'ff9a3c'),
    (199, 1, 2, -42, -55, 6, 'ffcf70'),
    (199, 1, 3, 40, -55, 6, 'ffcf70'),
    (199, 1, 4, -42, -38, 6, 'ffcf70'),
    (199, 1, 5, 40, -38, 6, 'ffcf70'),
    (199, 2, 0, -49, -50, 6, 'ffcf70'),
    (199, 2, 1, 47, -50, 6, 'ffcf70');
