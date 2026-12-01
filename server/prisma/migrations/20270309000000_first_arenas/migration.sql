-- As 2 primeiras Arenas de Liora, com os 5 Domadores de treino e os 2 Mestres (.specs/first-arenas/01-first-arenas.md).
-- Arena Garra (Instinto) na sala 1169 e Arena Colmeia (Inseto) na sala 1171, todos em luta 1x1.
DO $$
DECLARE
  liora CONSTANT INTEGER := 1199;
  garra_room CONSTANT INTEGER := 1169;
  colmeia_room CONSTANT INTEGER := 1171;
  teo INTEGER; marta INTEGER; brigida INTEGER;
  lino INTEGER; vera INTEGER; davi INTEGER; otavio INTEGER;
  boss_garra INTEGER; boss_colmeia INTEGER; trainer INTEGER;
BEGIN
  -- Os 7 NPCs pessoas (corpo 1 masculino, 2 feminino; a pele é uma paleta skin).
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_teo', 'Téo', 'Domador de treino da Arena Garra.', 1, 4, 5,
    E'Ei, você aí! Quer chegar na Mestra Brígida?\n\nPrimeiro vai ter que passar por mim!')
  RETURNING "id" INTO teo;
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_marta', 'Marta', 'Domadora de treino da Arena Garra.', 2, 4, 4,
    E'Calma, respira.\n\nNa Arena Garra a gente luta no instinto. Vamos ver o seu?')
  RETURNING "id" INTO marta;
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_brigida', 'Brígida', 'Mestra da Arena Garra, de Instinto.', 2, 5, 3,
    E'Sou Brígida, Mestra da Arena Garra.\n\nAqui não tem truque: é força, instinto e coragem.\n\nMostre as garras!')
  RETURNING "id" INTO brigida;
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_lino', 'Lino', 'Domador de treino da Arena Colmeia.', 1, 1, 5,
    E'Psiu! Fala baixo, os Ecobeasts de Inseto se assustam fácil.\n\nMas lutar, eles adoram!')
  RETURNING "id" INTO lino;
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_vera', 'Vera', 'Domadora de treino da Arena Colmeia.', 2, 6, 4,
    E'Eu cuido das abelhas da Arena Colmeia.\n\nElas trabalham juntas, e lutam juntas também!')
  RETURNING "id" INTO vera;
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_davi', 'Davi', 'Domador de treino da Arena Colmeia.', 1, 7, 4,
    E'Estudo cada patinha e cada antena.\n\nSei exatamente como um Inseto vai atacar. E você?')
  RETURNING "id" INTO davi;
  INSERT INTO "ecobeasts"."npcs" ("slug", "name", "description", "body_type_id", "skin_palette_id", "voice_id", "default_dialogue")
  VALUES ('arena_otavio', 'Otávio', 'Mestre da Arena Colmeia, de Inseto.', 1, 4, 3,
    E'Bem-vindo à Arena Colmeia.\n\nPassei a vida observando os Ecobeasts de Inseto: pequenos, sim, mas nunca fracos.\n\nMostre o que aprendeu.')
  RETURNING "id" INTO otavio;

  -- A aparência: (NPC, lugar, peça, paleta). Lugares: 1 rosto, 2 parte de baixo, 3 calçado,
  -- 4 parte de cima, 5 cabelo, 6 chapéu. O rosto leva a cor do cabelo.
  INSERT INTO "ecobeasts"."npc_appearance_parts" ("npc_id", "appearance_slot_id", "appearance_part_id", "palette_id") VALUES
    (teo, 1, 39, 10), (teo, 5, 4, 10), (teo, 4, 10, 17), (teo, 2, 13, 22), (teo, 3, 16, 24),
    (marta, 1, 37, 9), (marta, 5, 28, 9), (marta, 4, 10, 19), (marta, 2, 13, 3), (marta, 3, 16, 23),
    (brigida, 1, 38, 10), (brigida, 5, 29, 10), (brigida, 4, 10, 16), (brigida, 2, 13, 22), (brigida, 3, 16, 22),
    (lino, 1, 1, 2), (lino, 5, 3, 2), (lino, 6, 8, 18), (lino, 4, 10, 19), (lino, 2, 13, 17), (lino, 3, 16, 23),
    (vera, 1, 18, 11), (vera, 5, 28, 11), (vera, 4, 10, 18), (vera, 2, 13, 22), (vera, 3, 16, 24),
    (davi, 1, 40, 9), (davi, 5, 3, 9), (davi, 4, 10, 20), (davi, 2, 13, 23), (davi, 3, 16, 22),
    (otavio, 1, 34, 12), (otavio, 5, 35, 12), (otavio, 4, 10, 19), (otavio, 2, 13, 23), (otavio, 3, 16, 22);

  -- As salas com o nome das Arenas e os NPCs postos: os de treino no campo, o Mestre no tapete.
  UPDATE "ecobeasts"."interiors" SET "name" = 'Arena Garra', "updated_at" = CURRENT_TIMESTAMP WHERE "id" = garra_room;
  UPDATE "ecobeasts"."interiors" SET "name" = 'Arena Colmeia', "updated_at" = CURRENT_TIMESTAMP WHERE "id" = colmeia_room;
  INSERT INTO "ecobeasts"."interior_npcs" ("interior_id", "npc_id", "x", "y", "dialogue") VALUES
    (garra_room, teo, 9, 12, E'Ei, você aí! Quer chegar na Mestra Brígida?\n\nPrimeiro vai ter que passar por mim!'),
    (garra_room, marta, 9, 7, E'Calma, respira.\n\nNa Arena Garra a gente luta no instinto. Vamos ver o seu?'),
    (garra_room, brigida, 9, 2, E'Sou Brígida, Mestra da Arena Garra.\n\nAqui não tem truque: é força, instinto e coragem.\n\nMostre as garras!'),
    (colmeia_room, lino, 9, 12, E'Psiu! Fala baixo, os Ecobeasts de Inseto se assustam fácil.\n\nMas lutar, eles adoram!'),
    (colmeia_room, vera, 6, 9, E'Eu cuido das abelhas da Arena Colmeia.\n\nElas trabalham juntas, e lutam juntas também!'),
    (colmeia_room, davi, 12, 9, E'Estudo cada patinha e cada antena.\n\nSei exatamente como um Inseto vai atacar. E você?'),
    (colmeia_room, otavio, 9, 3, E'Bem-vindo à Arena Colmeia.\n\nPassei a vida observando os Ecobeasts de Inseto: pequenos, sim, mas nunca fracos.\n\nMostre o que aprendeu.');

  -- As equipes (espécies: 15 Puffcoo, 23 Snekit, 25 Prayling, 31 Hopling, 45 Budflit, 46 Cheerwing, 48 Bumbit).
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (teo, liora, 1, false) RETURNING "id" INTO trainer;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (trainer, 1, 15, 7), (trainer, 2, 23, 8);
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (marta, liora, 1, false) RETURNING "id" INTO trainer;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (trainer, 1, 31, 8), (trainer, 2, 23, 9);
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (brigida, liora, 1, true) RETURNING "id" INTO boss_garra;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (boss_garra, 1, 31, 10), (boss_garra, 2, 23, 11), (boss_garra, 3, 23, 12);
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (lino, liora, 1, false) RETURNING "id" INTO trainer;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (trainer, 1, 48, 10), (trainer, 2, 25, 11);
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (vera, liora, 1, false) RETURNING "id" INTO trainer;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (trainer, 1, 45, 11), (trainer, 2, 48, 12);
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (davi, liora, 1, false) RETURNING "id" INTO trainer;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (trainer, 1, 25, 11), (trainer, 2, 45, 12);
  INSERT INTO "ecobeasts"."tamers" ("npc_id", "island_id", "size", "counts_for_unlock") VALUES (otavio, liora, 1, true) RETURNING "id" INTO boss_colmeia;
  INSERT INTO "ecobeasts"."tamer_creatures" ("tamer_id", "position", "species_id", "level") VALUES (boss_colmeia, 1, 48, 12), (boss_colmeia, 2, 25, 13), (boss_colmeia, 3, 46, 14);

  -- As Arenas de Liora, na ordem: a Colmeia abre depois da Garra.
  INSERT INTO "ecobeasts"."arenas" ("island_id", "position", "name", "interior_id", "boss_tamer_id", "badge_slug", "badge_color")
  VALUES (liora, 1, 'Arena Garra', garra_room, boss_garra, 'beast', '#C8843A'),
         (liora, 2, 'Arena Colmeia', colmeia_room, boss_colmeia, 'flora', '#9BC53D');
END $$;
