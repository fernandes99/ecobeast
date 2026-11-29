-- A regra da casa das Arenas e as faixas da avaliação (.specs/arenas-league/02-arena-gate.md).

ALTER TABLE "ecobeasts"."arenas"
    ADD COLUMN "level_cap" INTEGER,
    ADD CONSTRAINT "arenas_level_cap_check" CHECK ("level_cap" IS NULL OR "level_cap" BETWEEN 1 AND 100);

CREATE TABLE "ecobeasts"."arena_marks" (
    "arena_id" INTEGER NOT NULL,
    "ground_effect_id" INTEGER NOT NULL,
    "count" INTEGER NOT NULL,

    CONSTRAINT "arena_marks_pkey" PRIMARY KEY ("arena_id","ground_effect_id"),
    CONSTRAINT "arena_marks_count_check" CHECK ("count" BETWEEN 1 AND 12)
);

CREATE INDEX "arena_marks_ground_effect_id_idx" ON "ecobeasts"."arena_marks"("ground_effect_id");
ALTER TABLE "ecobeasts"."arena_marks" ADD CONSTRAINT "arena_marks_arena_id_fkey" FOREIGN KEY ("arena_id") REFERENCES "ecobeasts"."arenas"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."arena_marks" ADD CONSTRAINT "arena_marks_ground_effect_id_fkey" FOREIGN KEY ("ground_effect_id") REFERENCES "ecobeasts"."ground_effects"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE TABLE "ecobeasts"."difficulty_bands" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "min_ratio" DOUBLE PRECISION NOT NULL,
    "color" TEXT NOT NULL,

    CONSTRAINT "difficulty_bands_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "difficulty_bands_min_ratio_check" CHECK ("min_ratio" >= 0),
    CONSTRAINT "difficulty_bands_color_check" CHECK ("color" ~ '^#[0-9A-Fa-f]{6}$')
);

CREATE UNIQUE INDEX "difficulty_bands_slug_key" ON "ecobeasts"."difficulty_bands"("slug");

INSERT INTO "ecobeasts"."difficulty_bands" ("id", "slug", "name", "min_ratio", "color") VALUES
    (1, 'very_hard', 'Muito difícil', 0, '#E5534B'),
    (2, 'hard', 'Difícil', 0.65, '#F28C38'),
    (3, 'challenging', 'Desafiadora', 0.8, '#F2B33D'),
    (4, 'even', 'Equilibrada', 0.95, '#0DA4F6'),
    (5, 'easy', 'Fácil', 1.25, '#68C661');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."difficulty_bands"', 'id'), 5);
