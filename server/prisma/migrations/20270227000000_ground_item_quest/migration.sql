-- O item no chão que só aparece durante uma missão (.specs/auralis/12-quest-ground-items.md): vazio, sempre aparece.

ALTER TABLE "ecobeasts"."island_ground_items" ADD COLUMN "quest_id" INTEGER;

CREATE INDEX "island_ground_items_quest_id_idx" ON "ecobeasts"."island_ground_items"("quest_id");

ALTER TABLE "ecobeasts"."island_ground_items" ADD CONSTRAINT "island_ground_items_quest_id_fkey" FOREIGN KEY ("quest_id") REFERENCES "ecobeasts"."quests"("id") ON DELETE SET NULL ON UPDATE CASCADE;
