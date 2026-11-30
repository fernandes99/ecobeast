-- O rosto ganha a cor (as paletas de cabelo) e os rostos Velho e Velho de bigode (.specs/tamer-looks/08-face-color.md).
UPDATE "ecobeasts"."appearance_slots" SET "palette_kind" = 'hair' WHERE "id" = 1;

UPDATE "ecobeasts"."player_appearance_parts" AS face
SET "palette_id" = COALESCE(
    (SELECT hair."palette_id" FROM "ecobeasts"."player_appearance_parts" AS hair
     WHERE hair."player_id" = face."player_id" AND hair."appearance_slot_id" = 5),
    2)
WHERE face."appearance_slot_id" = 1 AND face."palette_id" IS NULL;

UPDATE "ecobeasts"."npc_appearance_parts" AS face
SET "palette_id" = COALESCE(
    (SELECT hair."palette_id" FROM "ecobeasts"."npc_appearance_parts" AS hair
     WHERE hair."npc_id" = face."npc_id" AND hair."appearance_slot_id" = 5),
    2)
WHERE face."appearance_slot_id" = 1 AND face."palette_id" IS NULL;

INSERT INTO "ecobeasts"."appearance_parts" ("id", "slug", "name", "appearance_slot_id", "body_type_id", "hair_cut") VALUES
    (33, 'face_old', 'Velho', 1, NULL, 'none'),
    (34, 'face_old_stache', 'Velho de bigode', 1, NULL, 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."appearance_parts"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."appearance_parts"));
