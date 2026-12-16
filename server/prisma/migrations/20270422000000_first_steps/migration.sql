-- Os Primeiros passos (.specs/hub-tour/03-first-steps-server.md): o catálogo, a lista e o progresso.

CREATE TABLE "ecobeasts"."first_step_kinds" (
    "id" INTEGER NOT NULL,
    "slug" TEXT NOT NULL,

    CONSTRAINT "first_step_kinds_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "first_step_kinds_slug_key" ON "ecobeasts"."first_step_kinds"("slug");
ALTER TABLE "ecobeasts"."first_step_kinds" ADD CONSTRAINT "first_step_kinds_slug_check" CHECK ("slug" ~ '^[a-z_]{1,40}$');

INSERT INTO "ecobeasts"."first_step_kinds" ("id", "slug") VALUES
    (1, 'counter'),
    (2, 'quests_claimed'),
    (3, 'ranked_team'),
    (4, 'badges');

CREATE TABLE "ecobeasts"."first_steps" (
    "id" SERIAL NOT NULL,
    "position" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "first_step_kind_id" INTEGER NOT NULL,
    "counter_id" INTEGER,
    "amount" INTEGER NOT NULL,
    "coins" INTEGER NOT NULL DEFAULT 0,
    "pearls" INTEGER NOT NULL DEFAULT 0,
    "item_id" INTEGER,
    "item_quantity" INTEGER,

    CONSTRAINT "first_steps_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "first_steps_position_key" ON "ecobeasts"."first_steps"("position");
CREATE INDEX "first_steps_first_step_kind_id_idx" ON "ecobeasts"."first_steps"("first_step_kind_id");
CREATE INDEX "first_steps_counter_id_idx" ON "ecobeasts"."first_steps"("counter_id");
CREATE INDEX "first_steps_item_id_idx" ON "ecobeasts"."first_steps"("item_id");
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_first_step_kind_id_fkey" FOREIGN KEY ("first_step_kind_id") REFERENCES "ecobeasts"."first_step_kinds"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_counter_id_fkey" FOREIGN KEY ("counter_id") REFERENCES "ecobeasts"."counters"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "ecobeasts"."items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_position_check" CHECK ("position" > 0);
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_title_check" CHECK (char_length("title") BETWEEN 1 AND 60);
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_amount_check" CHECK ("amount" > 0);
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_coins_check" CHECK ("coins" >= 0);
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_pearls_check" CHECK ("pearls" >= 0);
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_item_quantity_check" CHECK ("item_quantity" > 0);
-- O contador só no tipo counter (id 1).
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_counter_check" CHECK (("first_step_kind_id" = 1) = ("counter_id" IS NOT NULL));
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_item_check" CHECK (("item_id" IS NULL) = ("item_quantity" IS NULL));
ALTER TABLE "ecobeasts"."first_steps" ADD CONSTRAINT "first_steps_reward_check" CHECK ("coins" > 0 OR "pearls" > 0 OR "item_id" IS NOT NULL);

-- A lista do README da iniciativa, a revisar pelo dono no Supabase.
INSERT INTO "ecobeasts"."first_steps" ("position", "title", "first_step_kind_id", "counter_id", "amount", "coins", "pearls", "item_id", "item_quantity") VALUES
    (1, 'Capture 2 Ecobeasts', 1, (SELECT "id" FROM "ecobeasts"."counters" WHERE "slug" = 'captures'), 2, 0, 0, (SELECT "id" FROM "ecobeasts"."items" WHERE "slug" = 'bond_sphere'), 3),
    (2, 'Conclua uma missão de Liora', 2, NULL, 1, 150, 0, NULL, NULL),
    (3, 'Vença 3 Domadores', 1, (SELECT "id" FROM "ecobeasts"."counters" WHERE "slug" = 'wins_tamer'), 3, 0, 0, (SELECT "id" FROM "ecobeasts"."items" WHERE "slug" = 'light_tonic'), 2),
    (4, 'Monte seu time de batalha', 3, NULL, 3, 200, 0, NULL, NULL),
    (5, 'Ganhe sua primeira insígnia', 4, NULL, 1, 0, 10, NULL, NULL);

CREATE TABLE "ecobeasts"."player_first_steps" (
    "player_id" UUID NOT NULL,
    "first_step_id" INTEGER NOT NULL,
    "base" INTEGER NOT NULL DEFAULT 0,
    "claimed_at" TIMESTAMPTZ(3),

    CONSTRAINT "player_first_steps_pkey" PRIMARY KEY ("player_id","first_step_id")
);

CREATE INDEX "player_first_steps_first_step_id_idx" ON "ecobeasts"."player_first_steps"("first_step_id");
ALTER TABLE "ecobeasts"."player_first_steps" ADD CONSTRAINT "player_first_steps_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."player_first_steps" ADD CONSTRAINT "player_first_steps_first_step_id_fkey" FOREIGN KEY ("first_step_id") REFERENCES "ecobeasts"."first_steps"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."player_first_steps" ADD CONSTRAINT "player_first_steps_base_check" CHECK ("base" >= 0);
