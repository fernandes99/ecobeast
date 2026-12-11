-- O tamanho do bando de cada espécie e o teto de cada raridade (.specs/wild-herds/01-herd-data.md).

ALTER TABLE "ecobeasts"."rarities" ADD COLUMN "max_herd" INTEGER NOT NULL DEFAULT 1;
ALTER TABLE "ecobeasts"."rarities" ADD CONSTRAINT "rarities_max_herd_check" CHECK ("max_herd" >= 1);

ALTER TABLE "ecobeasts"."species" ADD COLUMN "herd_min" INTEGER NOT NULL DEFAULT 1;
ALTER TABLE "ecobeasts"."species" ADD COLUMN "herd_max" INTEGER NOT NULL DEFAULT 1;
ALTER TABLE "ecobeasts"."species" ADD CONSTRAINT "species_herd_check" CHECK ("herd_min" >= 1 AND "herd_max" >= "herd_min");

UPDATE "ecobeasts"."rarities" AS r SET "max_herd" = v.max_herd
FROM (VALUES ('common', 5), ('uncommon', 4), ('rare', 3), ('epic', 2), ('ancestral', 1)) AS v(slug, max_herd)
WHERE r."slug" = v.slug;

UPDATE "ecobeasts"."species" AS s SET "herd_min" = v.herd_min, "herd_max" = v.herd_max
FROM (VALUES
    ('ruvo', 2, 3), ('ruvak', 1, 2), ('nilu', 1, 3), ('nilgar', 1, 2),
    ('seedlet', 1, 2), ('grovequill', 1, 2), ('clod', 1, 2),
    ('puffcoo', 3, 5), ('galecrest', 2, 4), ('tidebud', 1, 3), ('kelpcoil', 1, 2),
    ('hopling', 1, 3), ('pouchmend', 1, 2), ('glimshell', 1, 3), ('lumoshell', 1, 2),
    ('veilmoth', 2, 2), ('snelt', 1, 2), ('fuzzap', 2, 3), ('blizzvolt', 1, 2),
    ('nectoad', 1, 2), ('budflit', 2, 4), ('cheerwing', 2, 4), ('galafly', 1, 3),
    ('bumbit', 3, 5), ('buzzwork', 2, 4), ('kidzen', 2, 4), ('mantrock', 1, 2)
) AS v(slug, herd_min, herd_max)
WHERE s."slug" = v.slug;
