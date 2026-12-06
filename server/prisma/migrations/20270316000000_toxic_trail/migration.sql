-- O Rastro Tóxico, o Traço oculto do Snekit e do Venomaw (.specs/new-traits/01-toxic-trail.md).

INSERT INTO "ecobeasts"."traits" ("id", "slug", "name", "description") VALUES
    (7, 'toxic_trail', 'Rastro Tóxico', 'Deixa uma Poça Tóxica nos hexágonos por onde passa, que dura até o fim da segunda rodada seguinte.');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."traits"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."traits"));

INSERT INTO "ecobeasts"."species_traits" ("species_id", "trait_id", "slot", "is_hidden") VALUES
    (23, 7, 3, true),
    (24, 7, 3, true);
