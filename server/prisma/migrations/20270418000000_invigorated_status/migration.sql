-- O estado Brotando passa a se chamar Revigorado, com o slug invigorated (.specs/status-descriptions/02-invigorated.md).

UPDATE "ecobeasts"."status_conditions" SET "slug" = 'invigorated', "name" = 'Revigorado' WHERE "id" = 11;

UPDATE "ecobeasts"."skills" SET "description" = replace("description", 'Brotando', 'Revigorado') WHERE "description" LIKE '%Brotando%';
