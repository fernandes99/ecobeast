-- Mais 4 Lojas na vista de cima geradas pelo PixelLab, as variantes 3 a 6 da peça 207
-- (.specs/pixellab-houses/08-steep-shop.md). As vitrines, as janelas e as lanternas acendem à noite.

UPDATE "ecobeasts"."prop_types" SET "variants" = 6 WHERE "id" = 207;

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_blocks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_blocks"));
INSERT INTO "ecobeasts"."prop_type_blocks" ("prop_type_id", "variant", "position", "closed", "points") VALUES
    (207, 3, 0, true, ARRAY[-40, -2, 40, -2, 40, -14, -40, -14]),
    (207, 4, 0, true, ARRAY[-48, -2, 48, -2, 48, -14, -48, -14]),
    (207, 5, 0, true, ARRAY[-48, -2, 48, -2, 48, -14, -48, -14]),
    (207, 6, 0, true, ARRAY[-42, -2, 42, -2, 42, -14, -42, -14]);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."prop_type_lights"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."prop_type_lights"));
INSERT INTO "ecobeasts"."prop_type_lights" ("prop_type_id", "variant", "position", "x", "y", "radius", "color") VALUES
    (207, 3, 0, -25, -20, 8, 'ffcf70'),
    (207, 3, 1, 25, -20, 8, 'ffcf70'),
    (207, 3, 2, 0, -20, 6, 'ffcf70'),
    (207, 4, 0, 17, -23, 12, 'ffcf70'),
    (207, 4, 1, -37, -72, 5, 'ffcf70'),
    (207, 4, 2, 38, -72, 5, 'ffcf70'),
    (207, 5, 0, -13, -23, 12, 'ffcf70'),
    (207, 6, 0, -28, -17, 9, 'ffcf70'),
    (207, 6, 1, 26, -17, 9, 'ffcf70'),
    (207, 6, 2, -12, -23, 6, 'ff9a3c'),
    (207, 6, 3, 11, -23, 6, 'ff9a3c'),
    (207, 6, 4, -15, -51, 5, 'ffcf70'),
    (207, 6, 5, 13, -51, 5, 'ffcf70');
