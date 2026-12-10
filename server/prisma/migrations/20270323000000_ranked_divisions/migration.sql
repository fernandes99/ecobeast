-- As divisões do competitivo pela Glória (.specs/ranked-ladder/01-divisions-rules.md).

CREATE TABLE "ecobeasts"."ranked_divisions" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "min_glory" INTEGER NOT NULL,
    "step_glory" INTEGER NOT NULL,
    "loss_percent" INTEGER NOT NULL,
    "color_hex" TEXT NOT NULL,

    CONSTRAINT "ranked_divisions_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "ranked_divisions_slug_key" ON "ecobeasts"."ranked_divisions"("slug");
CREATE UNIQUE INDEX "ranked_divisions_min_glory_key" ON "ecobeasts"."ranked_divisions"("min_glory");
ALTER TABLE "ecobeasts"."ranked_divisions" ADD CONSTRAINT "ranked_divisions_slug_check" CHECK ("slug" ~ '^[a-z0-9_]+$');
ALTER TABLE "ecobeasts"."ranked_divisions" ADD CONSTRAINT "ranked_divisions_min_glory_check" CHECK ("min_glory" >= 0);
ALTER TABLE "ecobeasts"."ranked_divisions" ADD CONSTRAINT "ranked_divisions_step_glory_check" CHECK ("step_glory" >= 1);
ALTER TABLE "ecobeasts"."ranked_divisions" ADD CONSTRAINT "ranked_divisions_loss_percent_check" CHECK ("loss_percent" BETWEEN 1 AND 300);
ALTER TABLE "ecobeasts"."ranked_divisions" ADD CONSTRAINT "ranked_divisions_color_hex_check" CHECK ("color_hex" ~ '^#[0-9A-Fa-f]{6}$');

-- As porcentagens são uma proposta a revisar: quem vence metade das lutas para na Platina.
INSERT INTO "ecobeasts"."ranked_divisions" ("id", "slug", "name", "min_glory", "step_glory", "loss_percent", "color_hex") VALUES
    (1, 'bronze', 'Bronze', 0, 100, 40, '#C07A45'),
    (2, 'silver', 'Prata', 300, 100, 60, '#A9B6C4'),
    (3, 'gold', 'Ouro', 600, 100, 80, '#E8B830'),
    (4, 'platinum', 'Platina', 900, 100, 100, '#4FC3B8'),
    (5, 'diamond', 'Diamante', 1200, 100, 125, '#7FA8FF');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."ranked_divisions"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."ranked_divisions"));
