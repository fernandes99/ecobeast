-- Mais 2 cabelos do Domador, feitos no PixelLab (.specs/tamer-looks/07-pixellab-wardrobe.md, RF-19).
INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (28, 'hair_bob', 'Chanel com coque', 5, NULL, 'none'),
    (29, 'hair_volume', 'Volumoso', 5, NULL, 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
