-- Os marcos por número de insígnias e a Loja por insígnias (.specs/arenas-league/03-milestones.md).

CREATE TABLE "ecobeasts"."badge_milestones" (
    "id" SERIAL NOT NULL,
    "badges" INTEGER NOT NULL,
    "coins" INTEGER NOT NULL DEFAULT 0,
    "item_id" INTEGER,
    "item_quantity" INTEGER,

    CONSTRAINT "badge_milestones_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "badge_milestones_badges_check" CHECK ("badges" > 0),
    CONSTRAINT "badge_milestones_coins_check" CHECK ("coins" >= 0),
    CONSTRAINT "badge_milestones_item_check" CHECK (("item_id" IS NULL) = ("item_quantity" IS NULL) AND ("item_quantity" IS NULL OR "item_quantity" > 0))
);

CREATE UNIQUE INDEX "badge_milestones_badges_key" ON "ecobeasts"."badge_milestones"("badges");
CREATE INDEX "badge_milestones_item_id_idx" ON "ecobeasts"."badge_milestones"("item_id");
ALTER TABLE "ecobeasts"."badge_milestones" ADD CONSTRAINT "badge_milestones_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "ecobeasts"."items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

INSERT INTO "ecobeasts"."badge_milestones" ("id", "badges", "coins", "item_id", "item_quantity") VALUES
    (1, 3, 500, 2, 3),
    (2, 6, 1000, 3, 2),
    (3, 9, 2000, 3, 4);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."badge_milestones"', 'id'), 3);

CREATE TABLE "ecobeasts"."player_badge_milestones" (
    "player_id" UUID NOT NULL,
    "milestone_id" INTEGER NOT NULL,
    "granted_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "player_badge_milestones_pkey" PRIMARY KEY ("player_id","milestone_id")
);

CREATE INDEX "player_badge_milestones_milestone_id_idx" ON "ecobeasts"."player_badge_milestones"("milestone_id");
ALTER TABLE "ecobeasts"."player_badge_milestones" ADD CONSTRAINT "player_badge_milestones_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."player_badge_milestones" ADD CONSTRAINT "player_badge_milestones_milestone_id_fkey" FOREIGN KEY ("milestone_id") REFERENCES "ecobeasts"."badge_milestones"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "ecobeasts"."items"
    ADD COLUMN "required_badges" INTEGER,
    ADD CONSTRAINT "items_required_badges_check" CHECK ("required_badges" IS NULL OR "required_badges" > 0);
