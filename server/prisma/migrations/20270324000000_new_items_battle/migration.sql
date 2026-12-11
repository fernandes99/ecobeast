-- Os consumíveis da luta: as categorias novas, as colunas dos efeitos e os 7 itens, sem preço (.specs/new-items/01-battle-consumables.md).

ALTER TABLE "ecobeasts"."items" ADD COLUMN "heal_percent" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "revive_percent" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "restores_pp" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "battle_stat_id" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "battle_stat_percent" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "battle_stat_max" INTEGER;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "sure_flee" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "ecobeasts"."items" ADD COLUMN "calm_turns" INTEGER;

ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_heal_percent_check" CHECK ("heal_percent" BETWEEN 1 AND 100);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_revive_percent_check" CHECK ("revive_percent" BETWEEN 1 AND 100);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_battle_stat_percent_check" CHECK ("battle_stat_percent" BETWEEN 1 AND 100);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_battle_stat_max_check" CHECK ("battle_stat_max" BETWEEN 1 AND 10);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_battle_stat_together_check" CHECK (
    ("battle_stat_id" IS NULL AND "battle_stat_percent" IS NULL AND "battle_stat_max" IS NULL)
    OR ("battle_stat_id" IS NOT NULL AND "battle_stat_percent" IS NOT NULL AND "battle_stat_max" IS NOT NULL)
);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_calm_turns_check" CHECK ("calm_turns" BETWEEN 1 AND 5);
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_battle_stat_id_fkey" FOREIGN KEY ("battle_stat_id") REFERENCES "ecobeasts"."stats"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
CREATE INDEX "items_battle_stat_id_idx" ON "ecobeasts"."items"("battle_stat_id");

INSERT INTO "ecobeasts"."item_categories" ("id", "slug", "name", "sort_order") VALUES
    (6, 'battle', 'Luta', 6),
    (7, 'care', 'Cuidado', 7),
    (8, 'evolution', 'Evolução', 8),
    (9, 'tamer', 'Domador', 9);

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "heal_percent", "revive_percent", "restores_pp", "battle_stat_id", "battle_stat_percent", "battle_stat_max", "sure_flee", "calm_turns", "cures_status") VALUES
    (22, 'full_tonic', 'Tônico Total', 'Cura todo o HP de um Ecobeast e tira o status dele.', 2, NULL, 22, 100, NULL, false, NULL, NULL, NULL, false, NULL, true),
    (23, 'revival_breath', 'Sopro de Volta', 'Levanta um Ecobeast caído com metade do HP.', 2, NULL, 23, NULL, 50, false, NULL, NULL, NULL, false, NULL, false),
    (24, 'skill_nectar', 'Néctar das Técnicas', 'Enche o PP de uma Técnica de um Ecobeast.', 2, NULL, 24, NULL, NULL, true, NULL, NULL, NULL, false, NULL, false),
    (25, 'fury_dust', 'Pó de Fúria', 'Na luta, deixa um Ecobeast 5% mais forte no Ataque até o fim dela. Até 3 vezes no mesmo Ecobeast.', 6, NULL, 25, NULL, NULL, false, 2, 5, 3, false, NULL, false),
    (26, 'shield_dust', 'Pó de Escudo', 'Na luta, deixa um Ecobeast 5% mais resistente na Defesa até o fim dela. Até 3 vezes no mesmo Ecobeast.', 6, NULL, 26, NULL, NULL, false, 3, 5, 3, false, NULL, false),
    (27, 'escape_smoke', 'Fumaça de Fuga', 'Numa luta contra selvagens, a fuga sempre dá certo.', 6, NULL, 27, NULL, NULL, false, NULL, NULL, NULL, true, NULL, false),
    (28, 'calm_whistle', 'Apito Manso', 'Acalma um Ecobeast selvagem: ele perde a próxima vez.', 6, NULL, 28, NULL, NULL, false, NULL, NULL, NULL, false, 1, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."item_categories"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."item_categories"));
