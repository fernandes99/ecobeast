-- O busto de cada NPC, a pasta assets/characters/busts/<bust>/ do jogo (.specs/npc-busts/01-busts.md).

ALTER TABLE "ecobeasts"."npcs" ADD COLUMN "bust" TEXT;
ALTER TABLE "ecobeasts"."npcs" ADD CONSTRAINT "npcs_bust_check" CHECK ("bust" ~ '^[a-z0-9_]+$' AND char_length("bust") <= 40);
