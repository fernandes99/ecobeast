-- O cabelo Careca, uma coroa de cabelo em volta da cabeça, feito no PixelLab (.specs/tamer-looks/07-pixellab-wardrobe.md, RF-20).
INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (30, 'hair_ring', 'Careca', 5, NULL, 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
