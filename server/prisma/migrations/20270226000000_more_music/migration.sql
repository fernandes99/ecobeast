-- Mais 15 músicas para as áreas das ilhas (.specs/area-music/05-more-tracks.md).

INSERT INTO "ecobeasts"."music_tracks" ("id", "slug", "name") VALUES
    (8, 'breeze', 'Brisa (calma)'),
    (9, 'still_lake', 'Lago (calma)'),
    (10, 'market', 'Feira'),
    (11, 'harbor', 'Porto'),
    (12, 'forest', 'Bosque'),
    (13, 'cave', 'Caverna'),
    (14, 'dunes', 'Dunas'),
    (15, 'snowfall', 'Neve'),
    (16, 'festival', 'Festa'),
    (17, 'night_waltz', 'Valsa da noite'),
    (18, 'ruins', 'Ruínas'),
    (19, 'road', 'Estrada'),
    (20, 'volcano', 'Vulcão'),
    (21, 'swamp', 'Pântano'),
    (22, 'tropical', 'Ilha tropical');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."music_tracks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."music_tracks"));
