-- Mais 20 músicas para as áreas das ilhas (.specs/area-music/06-twenty-tracks.md).

INSERT INTO "ecobeasts"."music_tracks" ("id", "slug", "name") VALUES
    (23, 'dawn', 'Amanhecer (calma)'),
    (24, 'rain', 'Chuva'),
    (25, 'meadow', 'Campina'),
    (26, 'castle', 'Castelo'),
    (27, 'lullaby', 'Cantiga de ninar (calma)'),
    (28, 'mine', 'Mina'),
    (29, 'sky', 'Céu'),
    (30, 'deep_sea', 'Fundo do mar'),
    (31, 'chase', 'Perseguição'),
    (32, 'campfire', 'Fogueira'),
    (33, 'temple', 'Templo'),
    (34, 'carnival', 'Parque'),
    (35, 'haunted', 'Mansão assombrada'),
    (36, 'sunset', 'Pôr do sol'),
    (37, 'journey', 'Jornada'),
    (38, 'jungle', 'Selva'),
    (39, 'river', 'Rio'),
    (40, 'workshop', 'Oficina'),
    (41, 'starry_night', 'Noite estrelada'),
    (42, 'bounce', 'Brincadeira');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."music_tracks"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."music_tracks"));
