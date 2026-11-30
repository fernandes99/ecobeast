-- O cabelo Quase careca, de fios ralos, feito no PixelLab (.specs/tamer-looks/07-pixellab-wardrobe.md, RF-23).
INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (35, 'hair_thin', 'Quase careca', 5, NULL, 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
