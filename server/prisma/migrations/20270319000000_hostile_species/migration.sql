-- Os Ecobeasts hostis de Explorar: a espécie marcada persegue o Domador (.specs/hostile-creatures/01-hostile-rules.md).

ALTER TABLE "ecobeasts"."species" ADD COLUMN "hostile" BOOLEAN NOT NULL DEFAULT false;
