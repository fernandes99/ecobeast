-- Os rostos Olhos coloridos, Olhos com cílios, Bravo, Piscadinha e Óculos (.specs/tamer-looks/09-expressive-faces.md).
INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (36, 'face_iris', 'Olhos coloridos', 1, NULL, 'none'),
    (37, 'face_lashes', 'Olhos com cílios', 1, NULL, 'none'),
    (38, 'face_angry', 'Bravo', 1, NULL, 'none'),
    (39, 'face_wink', 'Piscadinha', 1, NULL, 'none'),
    (40, 'face_glasses', 'Óculos', 1, NULL, 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
