-- O campo de luta das salas (.specs/arena-field/01-room-field.md): o tabuleiro fixo de uma
-- luta na sala, o canto dele em pixels da sala e a laje (client/assets/interiors/slabs/).
ALTER TABLE "ecobeasts"."interiors"
  ADD COLUMN "field_columns" SMALLINT,
  ADD COLUMN "field_rows" SMALLINT,
  ADD COLUMN "field_x" SMALLINT,
  ADD COLUMN "field_y" SMALLINT,
  ADD COLUMN "field_slab" TEXT;

-- O hexágono da laje tem 32×29 px, de 32 em 32 na linha e de 21 em 21 entre as linhas,
-- com as linhas ímpares 16 px para a direita.
ALTER TABLE "ecobeasts"."interiors" ADD CONSTRAINT "interiors_field_check" CHECK (
  ("field_columns" IS NULL AND "field_rows" IS NULL AND "field_x" IS NULL AND "field_y" IS NULL AND "field_slab" IS NULL)
  OR (
    "field_columns" BETWEEN 4 AND 16 AND "field_rows" BETWEEN 4 AND 16
    AND "field_x" >= 0 AND "field_y" >= 0
    AND "field_slab" ~ '^[a-z0-9_]{1,40}$'
    AND "field_x" + "field_columns" * 32 + 16 <= "width" * 16
    AND "field_y" + ("field_rows" - 1) * 21 + 29 <= "height" * 16
  )
);

-- O campo de luta das 8 salas de Arena: make_arena_field.py (.specs/arena-field/01-room-field.md).
-- Cada sala é achada pelo tile do campo no meio dela, e não pelo nome, que o dono troca no F2.
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 96, "field_slab" = 'stone' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fdr_dungeon' AND t."col" = 2 AND t."row" = 0);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 96, "field_slab" = 'brick' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fdr_dungeon' AND t."col" = 18 AND t."row" = 0);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 104, "field_slab" = 'castle' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fdr_castle' AND t."col" = 7 AND t."row" = 0);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 104, "field_slab" = 'fortress' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fdr_castle' AND t."col" = 23 AND t."row" = 0);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 96, "field_slab" = 'blue' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fd_dungeon' AND t."col" = 12 AND t."row" = 22);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 96, "field_slab" = 'pink' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fd_dungeon' AND t."col" = 20 AND t."row" = 22);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 96, "field_slab" = 'lilac' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fd_dungeon' AND t."col" = 9 AND t."row" = 23);
UPDATE "ecobeasts"."interiors" i SET "field_columns" = 5, "field_rows" = 5, "field_x" = 64, "field_y" = 96, "field_slab" = 'dark' WHERE i."width" = 19 AND i."height" = 16 AND EXISTS (SELECT 1 FROM "ecobeasts"."interior_tiles" t WHERE t."interior_id" = i."id" AND t."layer" = 'floor' AND t."x" = 9 AND t."y" = 9 AND t."sheet" = 'fd_dungeon' AND t."col" = 17 AND t."row" = 23);
