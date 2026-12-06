-- As Frutas: o multiplicador na captura, a categoria e as 2 frutas básicas (.specs/berries/01-berry-rules.md).

ALTER TABLE "ecobeasts"."items" ADD COLUMN "capture_boost" DOUBLE PRECISION;
ALTER TABLE "ecobeasts"."items" ADD CONSTRAINT "items_capture_boost_check" CHECK ("capture_boost" > 0);

INSERT INTO "ecobeasts"."item_categories" ("id", "slug", "name", "sort_order") VALUES
    (4, 'berry', 'Frutas', 4);

INSERT INTO "ecobeasts"."items" ("id", "slug", "name", "description", "item_category_id", "price", "sort_order", "capture_bonus", "capture_boost", "heal_amount", "cures_status") VALUES
    (17, 'wild_berry', 'Amora Silvestre', 'Lançada num Ecobeast selvagem, deixa a captura um pouco mais fácil até o fim da luta.', 4, 50, 17, NULL, 1.1, NULL, false),
    (18, 'sweet_berry', 'Pitanga Doce', 'Mais doce que a Amora: lançada num Ecobeast selvagem, deixa a captura mais fácil até o fim da luta.', 4, 120, 18, NULL, 1.2, NULL, false);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."items"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."items"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."item_categories"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."item_categories"));
