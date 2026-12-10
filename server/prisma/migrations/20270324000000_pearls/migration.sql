-- As Pérolas, a moeda paga: o saldo, o histórico e o preço em Pérolas (.specs/premium-currency/01-pearl-balance.md).

CREATE TYPE "ecobeasts"."pearl_reason" AS ENUM ('purchase', 'spend', 'refund', 'grant', 'debug');

ALTER TABLE "ecobeasts"."items" ADD COLUMN "pearl_price" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_pearl_price_check" CHECK ("pearl_price" >= 1);

ALTER TABLE "ecobeasts"."players" ADD COLUMN "pearls" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "ecobeasts"."players" ADD CONSTRAINT "players_pearls_check" CHECK ("pearls" >= 0);

CREATE TABLE "ecobeasts"."pearl_ledger" (
    "id" BIGSERIAL NOT NULL,
    "player_id" UUID NOT NULL,
    "amount" INTEGER NOT NULL,
    "balance_after" INTEGER NOT NULL,
    "reason" "ecobeasts"."pearl_reason" NOT NULL,
    "item_id" INTEGER,
    "quantity" INTEGER,
    "store_order_id" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "pearl_ledger_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "pearl_ledger_player_id_created_at_idx" ON "ecobeasts"."pearl_ledger"("player_id", "created_at");
CREATE INDEX "pearl_ledger_item_id_idx" ON "ecobeasts"."pearl_ledger"("item_id");
CREATE UNIQUE INDEX "pearl_ledger_reason_store_order_id_key" ON "ecobeasts"."pearl_ledger"("reason", "store_order_id");
ALTER TABLE "ecobeasts"."pearl_ledger" ADD CONSTRAINT "pearl_ledger_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."pearl_ledger" ADD CONSTRAINT "pearl_ledger_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "ecobeasts"."items"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."pearl_ledger" ADD CONSTRAINT "pearl_ledger_amount_check" CHECK ("amount" <> 0);
ALTER TABLE "ecobeasts"."pearl_ledger" ADD CONSTRAINT "pearl_ledger_quantity_check" CHECK ("quantity" >= 1);

-- Os preços em Pérolas são uma proposta a revisar: 1 Pérola vale umas 60 moedas.
UPDATE "ecobeasts"."items" SET "pearl_price" = 10 WHERE "id" = 3;
UPDATE "ecobeasts"."items" SET "pearl_price" = 5 WHERE "id" = 5;
UPDATE "ecobeasts"."items" SET "pearl_price" = 3 WHERE "id" = 6;
UPDATE "ecobeasts"."items" SET "pearl_price" = 25 WHERE "id" = 19;
UPDATE "ecobeasts"."items" SET "pearl_price" = 30 WHERE "id" = 20;
UPDATE "ecobeasts"."items" SET "pearl_price" = 25 WHERE "id" = 21;

INSERT INTO "ecobeasts"."counters" ("id", "slug", "name", "subject") VALUES
    (19, 'pearls_spent', 'Pérolas gastas', 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."counters"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."counters"));
