-- Quem já terminou a luta do tutorial não vê o tour do Hub (.specs/hub-tour/05-tour-hub.md, RF-08).

INSERT INTO "ecobeasts"."player_story_marks" ("player_id", "mark")
SELECT "player_id", "tour"."mark"
FROM "ecobeasts"."player_story_marks"
CROSS JOIN (VALUES ('tour_hub'), ('tour_arquipelago'), ('tour_liora')) AS "tour" ("mark")
WHERE "player_story_marks"."mark" = 'tutorial_concluido'
ON CONFLICT DO NOTHING;
