-- O símbolo e a cor da insígnia de cada Arena (.specs/arenas-league/01-badges.md).

ALTER TABLE "ecobeasts"."arenas"
    ADD COLUMN "badge_slug" TEXT NOT NULL DEFAULT 'arena',
    ADD COLUMN "badge_color" TEXT NOT NULL DEFAULT '#7A6FF0',
    ADD CONSTRAINT "arenas_badge_slug_check" CHECK ("badge_slug" ~ '^[a-z0-9_]{1,40}$'),
    ADD CONSTRAINT "arenas_badge_color_check" CHECK ("badge_color" ~ '^#[0-9A-Fa-f]{6}$');
