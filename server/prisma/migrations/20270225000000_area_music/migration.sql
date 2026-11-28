-- As músicas de fundo das áreas das ilhas (.specs/area-music/01-music-data.md).

CREATE TABLE "ecobeasts"."music_tracks" (
    "id" SERIAL NOT NULL,
    "slug" TEXT NOT NULL,
    "name" TEXT NOT NULL,

    CONSTRAINT "music_tracks_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "music_tracks_slug_key" ON "ecobeasts"."music_tracks"("slug");
ALTER TABLE "ecobeasts"."music_tracks" ADD CONSTRAINT "music_tracks_slug_check" CHECK ("slug" ~ '^[a-z0-9_]+$');
ALTER TABLE "ecobeasts"."music_tracks" ADD CONSTRAINT "music_tracks_name_check" CHECK (char_length("name") BETWEEN 1 AND 40);

INSERT INTO "ecobeasts"."music_tracks" ("id", "slug", "name") VALUES
    (1, 'explore', 'Explorar'),
    (2, 'town_1', 'Cidade 1'),
    (3, 'town_2', 'Cidade 2'),
    (4, 'calm_1', 'Campo 1'),
    (5, 'calm_2', 'Campo 2'),
    (6, 'danger_1', 'Perigo 1'),
    (7, 'danger_2', 'Perigo 2');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."music_tracks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."music_tracks"));

CREATE TABLE "ecobeasts"."island_area_tracks" (
    "area_id" INTEGER NOT NULL,
    "music_track_id" INTEGER NOT NULL,
    "position" INTEGER NOT NULL,

    CONSTRAINT "island_area_tracks_pkey" PRIMARY KEY ("area_id", "music_track_id")
);

CREATE INDEX "island_area_tracks_music_track_id_idx" ON "ecobeasts"."island_area_tracks"("music_track_id");
ALTER TABLE "ecobeasts"."island_area_tracks" ADD CONSTRAINT "island_area_tracks_position_check" CHECK ("position" BETWEEN 0 AND 19);
ALTER TABLE "ecobeasts"."island_area_tracks" ADD CONSTRAINT "island_area_tracks_area_id_fkey" FOREIGN KEY ("area_id") REFERENCES "ecobeasts"."island_areas"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."island_area_tracks" ADD CONSTRAINT "island_area_tracks_music_track_id_fkey" FOREIGN KEY ("music_track_id") REFERENCES "ecobeasts"."music_tracks"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE TABLE "ecobeasts"."island_sound_areas" (
    "id" SERIAL NOT NULL,
    "island_map_id" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "color_hex" TEXT NOT NULL,

    CONSTRAINT "island_sound_areas_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "island_sound_areas_island_map_id_idx" ON "ecobeasts"."island_sound_areas"("island_map_id");
ALTER TABLE "ecobeasts"."island_sound_areas" ADD CONSTRAINT "island_sound_areas_name_check" CHECK (char_length("name") BETWEEN 1 AND 40);
ALTER TABLE "ecobeasts"."island_sound_areas" ADD CONSTRAINT "island_sound_areas_color_hex_check" CHECK ("color_hex" ~ '^#[0-9A-Fa-f]{6}$');
ALTER TABLE "ecobeasts"."island_sound_areas" ADD CONSTRAINT "island_sound_areas_island_map_id_fkey" FOREIGN KEY ("island_map_id") REFERENCES "ecobeasts"."island_maps"("id") ON DELETE CASCADE ON UPDATE CASCADE;

CREATE TABLE "ecobeasts"."island_sound_area_tracks" (
    "sound_area_id" INTEGER NOT NULL,
    "music_track_id" INTEGER NOT NULL,
    "position" INTEGER NOT NULL,

    CONSTRAINT "island_sound_area_tracks_pkey" PRIMARY KEY ("sound_area_id", "music_track_id")
);

CREATE INDEX "island_sound_area_tracks_music_track_id_idx" ON "ecobeasts"."island_sound_area_tracks"("music_track_id");
ALTER TABLE "ecobeasts"."island_sound_area_tracks" ADD CONSTRAINT "island_sound_area_tracks_position_check" CHECK ("position" BETWEEN 0 AND 19);
ALTER TABLE "ecobeasts"."island_sound_area_tracks" ADD CONSTRAINT "island_sound_area_tracks_sound_area_id_fkey" FOREIGN KEY ("sound_area_id") REFERENCES "ecobeasts"."island_sound_areas"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."island_sound_area_tracks" ADD CONSTRAINT "island_sound_area_tracks_music_track_id_fkey" FOREIGN KEY ("music_track_id") REFERENCES "ecobeasts"."music_tracks"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE "ecobeasts"."island_tiles" ADD COLUMN "sound_area_id" INTEGER;
CREATE INDEX "island_tiles_sound_area_id_idx" ON "ecobeasts"."island_tiles"("sound_area_id");
ALTER TABLE "ecobeasts"."island_tiles" ADD CONSTRAINT "island_tiles_sound_area_id_fkey" FOREIGN KEY ("sound_area_id") REFERENCES "ecobeasts"."island_sound_areas"("id") ON DELETE SET NULL ON UPDATE CASCADE;
