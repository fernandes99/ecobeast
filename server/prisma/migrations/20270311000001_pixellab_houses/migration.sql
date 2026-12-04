-- As 4 casas de teste geradas pelo dono no site do PixelLab, na categoria Casas (.specs/pixellab-houses/02-site-houses.md).

INSERT INTO "ecobeasts"."prop_types" ("id", "slug", "name", "variants", "prop_category_id") VALUES
    (193, 'pixellab_house_slate', 'Casa PixelLab ardósia (teste)', 1, 1),
    (194, 'pixellab_house_red', 'Casa PixelLab telhado vermelho (teste)', 1, 1),
    (195, 'pixellab_house_timber', 'Casa PixelLab enxaimel (teste)', 1, 1),
    (196, 'pixellab_house_dormers', 'Casa PixelLab mansarda (teste)', 1, 1);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_types"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_types"));

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_blocks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_blocks"));
INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (193, 0, 0, true, ARRAY[-40, -2, 40, -2, 40, -14, -40, -14]),
    (194, 0, 0, true, ARRAY[-48, -2, 48, -2, 48, -14, -48, -14]),
    (195, 0, 0, true, ARRAY[-46, -2, 46, -2, 46, -14, -46, -14]),
    (196, 0, 0, true, ARRAY[-46, -2, 46, -2, 46, -14, -46, -14]);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_lights"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_lights"));
INSERT INTO "ecobeasts"."prop_type_lights" ("prop_type_id", "variant", "position", "x", "y", "radius", "color") VALUES
    (193, 0, 0, 16, -63, 6, 'ffcf70'),
    (193, 0, 1, 17, -25, 8, 'ffcf70'),
    (194, 0, 0, -31, -25, 8, 'ffcf70'),
    (194, 0, 1, 31, -25, 8, 'ffcf70'),
    (195, 0, 0, 25, -29, 8, 'ffcf70'),
    (196, 0, 0, -25, -32, 8, 'ffcf70'),
    (196, 0, 1, 25, -32, 8, 'ffcf70');
