-- new-items/03: os equipáveis novos.
ALTER TABLE "ecobeasts"."items"
    ADD COLUMN "status_chance_factor" DOUBLE PRECISION,
    ADD COLUMN "endure_once" BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN "moves_first" BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN "immovable" BOOLEAN NOT NULL DEFAULT false;

ALTER TABLE "ecobeasts"."items"
    ADD CONSTRAINT "items_status_chance_factor_check" CHECK ("status_chance_factor" IS NULL OR ("status_chance_factor" > 0 AND "status_chance_factor" <= 1));

CREATE TABLE "ecobeasts"."item_stat_modifiers" (
    "item_id" INTEGER NOT NULL,
    "stat_id" INTEGER NOT NULL,
    "percent" INTEGER NOT NULL,

    CONSTRAINT "item_stat_modifiers_pkey" PRIMARY KEY ("item_id","stat_id"),
    CONSTRAINT "item_stat_modifiers_percent_check" CHECK ("percent" BETWEEN -50 AND 50 AND "percent" <> 0)
);

CREATE INDEX "item_stat_modifiers_stat_id_idx" ON "ecobeasts"."item_stat_modifiers"("stat_id");

ALTER TABLE "ecobeasts"."item_stat_modifiers" ADD CONSTRAINT "item_stat_modifiers_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES "ecobeasts"."items"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."item_stat_modifiers" ADD CONSTRAINT "item_stat_modifiers_stat_id_fkey" FOREIGN KEY ("stat_id") REFERENCES "ecobeasts"."stats"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "status_chance_factor", "endure_once", "moves_first", "immovable", "cures_status") VALUES
    (29, 'luck_talisman', 'Talismã da Sorte', 'Quem segura tem metade da chance de pegar qualquer status.', 5, NULL, 29, 0.5, false, false, false, false),
    (30, 'stubborn_heart', 'Coração Teimoso', 'Uma vez por luta, aguenta com 1 de HP um golpe que o derrubaria.', 5, NULL, 30, NULL, true, false, false, false),
    (31, 'swift_feather', 'Pena Veloz', 'Quem segura age primeiro na rodada, mas perde 10% da Defesa.', 5, NULL, 31, NULL, false, true, false, false),
    (32, 'sharp_claw', 'Garra Afiada', 'Aumenta em 10% o Ataque de quem segura.', 5, NULL, 32, NULL, false, false, false, false),
    (33, 'thick_shell', 'Casca Grossa', 'Aumenta em 10% a Defesa de quem segura.', 5, NULL, 33, NULL, false, false, false, false),
    (34, 'firm_root', 'Raiz Firme', 'Quem segura não é tirado do lugar por Técnica de inimigo.', 5, NULL, 34, NULL, false, false, true, false);

INSERT INTO "ecobeasts"."item_stat_modifiers" ("item_id", "stat_id", "percent") VALUES
    (31, (SELECT "id" FROM "ecobeasts"."stats" WHERE "slug" = 'def'), -10),
    (32, (SELECT "id" FROM "ecobeasts"."stats" WHERE "slug" = 'atk'), 10),
    (33, (SELECT "id" FROM "ecobeasts"."stats" WHERE "slug" = 'def'), 10);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));
