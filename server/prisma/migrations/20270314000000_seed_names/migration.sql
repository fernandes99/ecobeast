-- A Esfera vira Semente: só os nomes e as descrições (.specs/capture/03-seed-roots.md).

UPDATE "ecobeasts"."items" SET "name" = 'Semente de Vínculo', "description" = 'A semente básica para capturar um Ecobeast.' WHERE "id" = 1;
UPDATE "ecobeasts"."items" SET "name" = 'Semente Reforçada', "description" = 'Captura com mais facilidade que a Semente de Vínculo.' WHERE "id" = 2;
UPDATE "ecobeasts"."items" SET "name" = 'Semente Suprema', "description" = 'A semente mais forte: captura com o dobro de facilidade.' WHERE "id" = 3;
UPDATE "ecobeasts"."item_categories" SET "name" = 'Sementes' WHERE "id" = 1;
UPDATE "ecobeasts"."counters" SET "name" = 'Sementes usadas' WHERE "id" = 5;
UPDATE "ecobeasts"."counters" SET "name" = 'Na primeira Semente' WHERE "id" = 6;
