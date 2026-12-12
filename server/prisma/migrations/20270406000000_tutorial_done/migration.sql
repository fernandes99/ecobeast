-- Quem já tem um Ecobeast não vê o tutorial (.specs/tutorial/04-tutorial-flow.md, RF-06).

INSERT INTO "ecobeasts"."player_story_marks" ("player_id", "mark")
SELECT DISTINCT "player_id", 'tutorial_concluido' FROM "ecobeasts"."creature_instances"
ON CONFLICT DO NOTHING;
