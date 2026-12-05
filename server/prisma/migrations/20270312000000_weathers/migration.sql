-- O tempo do mundo: os tempos, a escada e a tradução pelo bioma (.specs/weather/01-world-weather.md).

CREATE TABLE "ecobeasts"."weathers" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "element_id" INTEGER,
    "bonus_percent" INTEGER NOT NULL,
    "night_weather_id" INTEGER,
    "min_seconds" INTEGER NOT NULL,
    "max_seconds" INTEGER NOT NULL,

    CONSTRAINT "weathers_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "ecobeasts"."weather_transitions" (
    "from_weather_id" INTEGER NOT NULL,
    "to_weather_id" INTEGER NOT NULL,
    "weight" INTEGER NOT NULL,

    CONSTRAINT "weather_transitions_pkey" PRIMARY KEY ("from_weather_id","to_weather_id")
);

CREATE TABLE "ecobeasts"."weather_biome_variants" (
    "weather_id" INTEGER NOT NULL,
    "biome_id" INTEGER NOT NULL,
    "shown_weather_id" INTEGER NOT NULL,

    CONSTRAINT "weather_biome_variants_pkey" PRIMARY KEY ("weather_id","biome_id")
);

CREATE UNIQUE INDEX "weathers_slug_key" ON "ecobeasts"."weathers"("slug");
CREATE INDEX "weathers_element_id_idx" ON "ecobeasts"."weathers"("element_id");
CREATE INDEX "weathers_night_weather_id_idx" ON "ecobeasts"."weathers"("night_weather_id");
CREATE INDEX "weather_transitions_to_weather_id_idx" ON "ecobeasts"."weather_transitions"("to_weather_id");
CREATE INDEX "weather_biome_variants_biome_id_idx" ON "ecobeasts"."weather_biome_variants"("biome_id");
CREATE INDEX "weather_biome_variants_shown_weather_id_idx" ON "ecobeasts"."weather_biome_variants"("shown_weather_id");
CREATE INDEX "skill_effects_weather_id_idx" ON "ecobeasts"."skill_effects"("weather_id");

ALTER TABLE "ecobeasts"."weathers" ADD CONSTRAINT "weathers_element_id_fkey" FOREIGN KEY ("element_id") REFERENCES "ecobeasts"."elements"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."weathers" ADD CONSTRAINT "weathers_night_weather_id_fkey" FOREIGN KEY ("night_weather_id") REFERENCES "ecobeasts"."weathers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."weather_transitions" ADD CONSTRAINT "weather_transitions_from_weather_id_fkey" FOREIGN KEY ("from_weather_id") REFERENCES "ecobeasts"."weathers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."weather_transitions" ADD CONSTRAINT "weather_transitions_to_weather_id_fkey" FOREIGN KEY ("to_weather_id") REFERENCES "ecobeasts"."weathers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."weather_biome_variants" ADD CONSTRAINT "weather_biome_variants_weather_id_fkey" FOREIGN KEY ("weather_id") REFERENCES "ecobeasts"."weathers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."weather_biome_variants" ADD CONSTRAINT "weather_biome_variants_biome_id_fkey" FOREIGN KEY ("biome_id") REFERENCES "ecobeasts"."biomes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."weather_biome_variants" ADD CONSTRAINT "weather_biome_variants_shown_weather_id_fkey" FOREIGN KEY ("shown_weather_id") REFERENCES "ecobeasts"."weathers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."skill_effects" ADD CONSTRAINT "skill_effects_weather_id_fkey" FOREIGN KEY ("weather_id") REFERENCES "ecobeasts"."weathers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "ecobeasts"."weathers" ADD CONSTRAINT "weathers_slug_check" CHECK ("slug" ~ '^[a-z0-9_]+$');
ALTER TABLE "ecobeasts"."weathers" ADD CONSTRAINT "weathers_bonus_percent_check" CHECK ("bonus_percent" BETWEEN 0 AND 100 AND ("element_id" IS NOT NULL OR "bonus_percent" = 0));
ALTER TABLE "ecobeasts"."weathers" ADD CONSTRAINT "weathers_min_seconds_check" CHECK ("min_seconds" >= 120);
ALTER TABLE "ecobeasts"."weathers" ADD CONSTRAINT "weathers_max_seconds_check" CHECK ("max_seconds" >= "min_seconds");
ALTER TABLE "ecobeasts"."weather_transitions" ADD CONSTRAINT "weather_transitions_weight_check" CHECK ("weight" >= 1);
ALTER TABLE "ecobeasts"."weather_transitions" ADD CONSTRAINT "weather_transitions_distinct_check" CHECK ("from_weather_id" <> "to_weather_id");

INSERT INTO "ecobeasts"."weathers" ("id", "slug", "name", "element_id", "bonus_percent", "night_weather_id", "min_seconds", "max_seconds") VALUES
    (1, 'clear', 'Limpo', NULL, 0, NULL, 300, 1200),
    (2, 'cloudy', 'Nublado', NULL, 0, NULL, 300, 1200),
    (3, 'sunny', 'Ensolarado', 1, 5, 1, 300, 1200),
    (4, 'rain', 'Chuva', 2, 5, NULL, 300, 1200),
    (5, 'storm', 'Tempestade', 4, 5, NULL, 300, 900),
    (6, 'snow', 'Neve', 7, 5, NULL, 300, 1200),
    (7, 'fog', 'Neblina', 11, 5, NULL, 300, 900),
    (8, 'gale', 'Ventania', 6, 5, NULL, 300, 900),
    (9, 'sandstorm', 'Tempestade de areia', 5, 5, NULL, 300, 1200);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."weathers"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."weathers"));

INSERT INTO "ecobeasts"."weather_transitions" ("from_weather_id", "to_weather_id", "weight") VALUES
    (1, 2, 40), (1, 3, 35), (1, 8, 15), (1, 7, 10),
    (2, 1, 35), (2, 4, 40), (2, 7, 15), (2, 8, 10),
    (3, 1, 100),
    (4, 2, 70), (4, 5, 30),
    (5, 4, 100),
    (7, 1, 50), (7, 2, 50),
    (8, 1, 60), (8, 2, 40);

INSERT INTO "ecobeasts"."weather_biome_variants" ("weather_id", "biome_id", "shown_weather_id") VALUES
    (4, 9, 6), (5, 9, 6),
    (4, 8, 2), (5, 8, 9), (8, 8, 9);
