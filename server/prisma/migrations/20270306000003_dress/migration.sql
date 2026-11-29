-- O Vestido do Domador, feito no PixelLab, no lugar da parte de cima (.specs/tamer-looks/07-pixellab-wardrobe.md, RF-22).
INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (32, 'dress', 'Vestido', 4, NULL, 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
