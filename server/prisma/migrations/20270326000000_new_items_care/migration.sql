-- new-items/04: os itens de cuidado.
ALTER TABLE "ecobeasts"."items"
    ADD COLUMN "xp_amount" INTEGER,
    ADD COLUMN "training_points" INTEGER,
    ADD COLUMN "rerolls_temperament" BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN "relearns_skill" BOOLEAN NOT NULL DEFAULT false;

ALTER TABLE "ecobeasts"."items"
    ADD CONSTRAINT "items_xp_amount_check" CHECK ("xp_amount" IS NULL OR "xp_amount" >= 1),
    ADD CONSTRAINT "items_training_points_check" CHECK ("training_points" IS NULL OR "training_points" BETWEEN 1 AND 252);

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "xp_amount", "training_points", "rerolls_temperament", "relearns_skill", "cures_status") VALUES
    (35, 'xp_candy_small', 'Bala de Experiência P', 'Dá 250 de XP a um Ecobeast.', 7, NULL, 35, 250, NULL, false, false, false),
    (36, 'xp_candy_medium', 'Bala de Experiência M', 'Dá 1.000 de XP a um Ecobeast.', 7, NULL, 36, 1000, NULL, false, false, false),
    (37, 'xp_candy_large', 'Bala de Experiência G', 'Dá 4.000 de XP a um Ecobeast.', 7, NULL, 37, 4000, NULL, false, false, false),
    (38, 'training_grains', 'Grãos de Treino', 'Soma 10 pontos de Treino no atributo escolhido, até 252.', 7, NULL, 38, NULL, 10, false, false, false),
    (39, 'temperament_herb', 'Erva do Temperamento', 'Sorteia um Temperamento novo para um Ecobeast.', 7, NULL, 39, NULL, NULL, true, false, false),
    (40, 'memory_flower', 'Flor da Memória', 'Faz um Ecobeast lembrar uma Técnica da espécie que ele já passou do nível.', 7, NULL, 40, NULL, NULL, false, true, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));
