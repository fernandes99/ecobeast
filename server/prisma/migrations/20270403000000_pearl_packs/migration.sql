-- Os pacotes de Pérolas da Google Play (.specs/premium-currency/04-google-play.md).

CREATE TABLE "ecobeasts"."pearl_packs" (
    "id" SERIAL NOT NULL,
    "product_id" TEXT NOT NULL,
    "pearls" INTEGER NOT NULL,
    "bonus_pearls" INTEGER NOT NULL DEFAULT 0,
    "sort_order" INTEGER NOT NULL,

    CONSTRAINT "pearl_packs_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "pearl_packs_product_id_key" ON "ecobeasts"."pearl_packs"("product_id");
ALTER TABLE "ecobeasts"."pearl_packs" ADD CONSTRAINT "pearl_packs_product_id_check" CHECK ("product_id" ~ '^[a-z0-9][a-z0-9_.]*$');
ALTER TABLE "ecobeasts"."pearl_packs" ADD CONSTRAINT "pearl_packs_pearls_check" CHECK ("pearls" >= 1);
ALTER TABLE "ecobeasts"."pearl_packs" ADD CONSTRAINT "pearl_packs_bonus_pearls_check" CHECK ("bonus_pearls" >= 0);

-- Uma proposta a revisar: os preços ficam na Play Console, não aqui.
INSERT INTO "ecobeasts"."pearl_packs" ("id", "product_id", "pearls", "bonus_pearls", "sort_order") VALUES
    (1, 'pearls_50', 50, 0, 1),
    (2, 'pearls_100', 100, 10, 2),
    (3, 'pearls_250', 250, 40, 3),
    (4, 'pearls_500', 500, 100, 4);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."pearl_packs"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."pearl_packs"));
