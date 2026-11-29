-- O Capuz do Domador, feito no PixelLab, que esconde o cabelo inteiro (.specs/tamer-looks/07-pixellab-wardrobe.md, RF-21).
INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (31, 'hood', 'Capuz', 6, NULL, 'all');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
