-- O papel no catálogo: as famílias, os subpapéis e o subpapel de cada espécie (.specs/creature-roles/02-role-in-catalog.md).

CREATE TABLE "ecobeasts"."roles" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "sort_order" INTEGER NOT NULL,

    CONSTRAINT "roles_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ecobeasts"."sub_roles" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "role_id" INTEGER NOT NULL,
    "sort_order" INTEGER NOT NULL,

    CONSTRAINT "sub_roles_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "roles_slug_key" ON "ecobeasts"."roles"("slug");
CREATE UNIQUE INDEX "roles_sort_order_key" ON "ecobeasts"."roles"("sort_order");
CREATE UNIQUE INDEX "sub_roles_slug_key" ON "ecobeasts"."sub_roles"("slug");
CREATE UNIQUE INDEX "sub_roles_sort_order_key" ON "ecobeasts"."sub_roles"("sort_order");
CREATE INDEX "sub_roles_role_id_idx" ON "ecobeasts"."sub_roles"("role_id");

ALTER TABLE "ecobeasts"."sub_roles" ADD CONSTRAINT "sub_roles_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "ecobeasts"."roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "ecobeasts"."roles" ADD CONSTRAINT "roles_slug_check" CHECK ("slug" ~ '^[a-z0-9_]+$');
ALTER TABLE "ecobeasts"."sub_roles" ADD CONSTRAINT "sub_roles_slug_check" CHECK ("slug" ~ '^[a-z0-9_]+$');

INSERT INTO "ecobeasts"."roles" ("id", "slug", "name", "sort_order") VALUES
    (1, 'guardian', 'Guardião', 1),
    (2, 'support', 'Suporte', 2),
    (3, 'controller', 'Controlador', 3),
    (4, 'attacker', 'Atacante', 4),
    (5, 'fighter', 'Lutador', 5);

INSERT INTO "ecobeasts"."sub_roles" ("id", "slug", "name", "role_id", "sort_order") VALUES
    (1, 'wall', 'Muralha', 1, 1),
    (2, 'taunter', 'Provocador', 1, 2),
    (3, 'bodyguard', 'Guarda-costas', 1, 3),
    (4, 'healer', 'Curandeiro', 2, 4),
    (5, 'protector', 'Protetor', 2, 5),
    (6, 'inspirer', 'Inspirador', 2, 6),
    (7, 'weakener', 'Enfraquecedor', 3, 7),
    (8, 'disruptor', 'Perturbador', 3, 8),
    (9, 'architect', 'Arquiteto', 3, 9),
    (10, 'positioner', 'Posicionador', 3, 10),
    (11, 'swift', 'Veloz', 4, 11),
    (12, 'cannon', 'Canhão', 4, 12),
    (13, 'sniper', 'Atirador', 4, 13),
    (14, 'brawler', 'Brigão', 5, 14),
    (15, 'counter', 'Contra-atacador', 5, 15),
    (16, 'initiator', 'Iniciador', 5, 16);

SELECT setval(pg_get_serial_sequence('"ecobeasts"."roles"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."roles"));
SELECT setval(pg_get_serial_sequence('"ecobeasts"."sub_roles"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."sub_roles"));

ALTER TABLE "ecobeasts"."species" ADD COLUMN "sub_role_id" INTEGER;

-- As formas finais, pela tabela "Os papéis de hoje" do README e pela seção "Papel" das linhas.
UPDATE "ecobeasts"."species" AS s SET "sub_role_id" = r."id"
FROM (VALUES
    ('ruvaroth', 'swift'),
    ('arbornix', 'swift'),
    ('solantis', 'swift'),
    ('umbrantis', 'swift'),
    ('venomaw', 'swift'),
    ('echofrost', 'swift'),
    ('galecrest', 'swift'),
    ('tempestide', 'swift'),
    ('noclume', 'swift'),
    ('gatemoth', 'swift'),
    ('magmollusk', 'cannon'),
    ('nilgorr', 'brawler'),
    ('ingot', 'brawler'),
    ('dunestrike', 'brawler'),
    ('prismback', 'wall'),
    ('pouchmend', 'healer'),
    ('toxbloom', 'wall'),
    ('galafly', 'inspirer'),
    ('blizzvolt', 'disruptor'),
    ('summitra', 'protector'),
    ('bloomarch', 'architect')
) AS f("species_slug", "sub_role_slug")
JOIN "ecobeasts"."sub_roles" AS r ON r."slug" = f."sub_role_slug"
WHERE s."slug" = f."species_slug";

-- As outras formas herdam da forma final da linha; numa linha que se divide, da primeira pelo id.
WITH RECURSIVE "chain" AS (
    SELECT "id" AS "final_id", "id" AS "species_id", "sub_role_id"
    FROM "ecobeasts"."species" WHERE "sub_role_id" IS NOT NULL
    UNION ALL
    SELECT c."final_id", s."evolves_from_species_id", c."sub_role_id"
    FROM "chain" AS c JOIN "ecobeasts"."species" AS s ON s."id" = c."species_id"
    WHERE s."evolves_from_species_id" IS NOT NULL
)
UPDATE "ecobeasts"."species" AS t SET "sub_role_id" = x."sub_role_id"
FROM (
    SELECT DISTINCT ON ("species_id") "species_id", "sub_role_id"
    FROM "chain" ORDER BY "species_id", "final_id"
) AS x
WHERE t."id" = x."species_id" AND t."sub_role_id" IS NULL;

ALTER TABLE "ecobeasts"."species" ALTER COLUMN "sub_role_id" SET NOT NULL;

CREATE INDEX "species_sub_role_id_idx" ON "ecobeasts"."species"("sub_role_id");

ALTER TABLE "ecobeasts"."species" ADD CONSTRAINT "species_sub_role_id_fkey" FOREIGN KEY ("sub_role_id") REFERENCES "ecobeasts"."sub_roles"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
