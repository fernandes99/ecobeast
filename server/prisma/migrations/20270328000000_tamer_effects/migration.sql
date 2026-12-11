-- new-items/06: os efeitos do Domador.
CREATE TABLE "ecobeasts"."tamer_effects" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL,

    CONSTRAINT "tamer_effects_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "tamer_effects_slug_check" CHECK ("slug" ~ '^[a-z0-9_]+$')
);

CREATE UNIQUE INDEX "tamer_effects_slug_key" ON "ecobeasts"."tamer_effects"("slug");

INSERT INTO "ecobeasts"."tamer_effects" ("id", "slug", "name", "description") VALUES
    (1, 'xp', 'Saber', 'Multiplica o XP dos Ecobeasts nas lutas.'),
    (2, 'coins', 'Sorte', 'Multiplica as moedas das lutas.'),
    (3, 'walk_speed', 'Vento', 'Multiplica a velocidade de andar em Explorar.'),
    (4, 'light_radius', 'Luz', 'Soma hexágonos à luz da noite e à névoa descoberta.');

SELECT setval(pg_get_serial_sequence('"ecobeasts"."tamer_effects"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."tamer_effects"));

CREATE TABLE "ecobeasts"."player_tamer_effects" (
    "player_id" UUID NOT NULL,
    "tamer_effect_id" INTEGER NOT NULL,
    "value" DOUBLE PRECISION NOT NULL,
    "ends_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "player_tamer_effects_pkey" PRIMARY KEY ("player_id","tamer_effect_id"),
    CONSTRAINT "player_tamer_effects_value_check" CHECK ("value" > 0)
);

CREATE INDEX "player_tamer_effects_tamer_effect_id_idx" ON "ecobeasts"."player_tamer_effects"("tamer_effect_id");

ALTER TABLE "ecobeasts"."player_tamer_effects" ADD CONSTRAINT "player_tamer_effects_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."player_tamer_effects" ADD CONSTRAINT "player_tamer_effects_tamer_effect_id_fkey" FOREIGN KEY ("tamer_effect_id") REFERENCES "ecobeasts"."tamer_effects"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "ecobeasts"."items"
    ADD COLUMN "tamer_effect_id" INTEGER,
    ADD COLUMN "effect_minutes" INTEGER,
    ADD COLUMN "effect_value" DOUBLE PRECISION;

ALTER TABLE "ecobeasts"."items"
    ADD CONSTRAINT "items_effect_minutes_check" CHECK ("effect_minutes" IS NULL OR "effect_minutes" BETWEEN 1 AND 600),
    ADD CONSTRAINT "items_effect_value_check" CHECK ("effect_value" IS NULL OR "effect_value" > 0),
    ADD CONSTRAINT "items_tamer_effect_check" CHECK (("tamer_effect_id" IS NULL) = ("effect_minutes" IS NULL) AND ("tamer_effect_id" IS NULL) = ("effect_value" IS NULL));

CREATE INDEX "items_tamer_effect_id_idx" ON "ecobeasts"."items"("tamer_effect_id");
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_tamer_effect_id_fkey" FOREIGN KEY ("tamer_effect_id") REFERENCES "ecobeasts"."tamer_effects"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "tamer_effect_id", "effect_minutes", "effect_value", "cures_status") VALUES
    (49, 'wisdom_incense', 'Incenso do Saber', 'Por 30 minutos, seus Ecobeasts ganham o dobro de XP nas lutas.', 9, NULL, 49, 1, 30, 2, false),
    (50, 'luck_clover', 'Trevo da Sorte', 'Por 30 minutos, as lutas dão 50% mais moedas.', 9, NULL, 50, 2, 30, 1.5, false),
    (51, 'wind_sandals', 'Sandálias do Vento', 'Por 30 minutos, você anda 25% mais rápido em Explorar.', 9, NULL, 51, 3, 30, 1.25, false),
    (52, 'lantern', 'Lanterna', 'Por 30 minutos, sua luz à noite e a névoa descoberta vão 2 hexágonos mais longe.', 9, NULL, 52, 4, 30, 2, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));
