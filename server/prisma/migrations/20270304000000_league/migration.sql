-- A Liga: a sala, os 4 Guardiões e o Campeão, a tentativa e o Hall da Fama (.specs/arenas-league/04-league.md).

CREATE TABLE "ecobeasts"."leagues" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "interior_id" INTEGER NOT NULL,
    "required_badges" INTEGER NOT NULL DEFAULT 12,

    CONSTRAINT "leagues_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "leagues_name_check" CHECK (char_length("name") BETWEEN 1 AND 40),
    CONSTRAINT "leagues_required_badges_check" CHECK ("required_badges" > 0)
);

CREATE UNIQUE INDEX "leagues_interior_id_key" ON "ecobeasts"."leagues"("interior_id");
ALTER TABLE "ecobeasts"."leagues" ADD CONSTRAINT "leagues_interior_id_fkey" FOREIGN KEY ("interior_id") REFERENCES "ecobeasts"."interiors"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE TABLE "ecobeasts"."league_members" (
    "league_id" INTEGER NOT NULL,
    "position" INTEGER NOT NULL,
    "tamer_id" INTEGER NOT NULL,

    CONSTRAINT "league_members_pkey" PRIMARY KEY ("league_id","position"),
    CONSTRAINT "league_members_position_check" CHECK ("position" BETWEEN 1 AND 5)
);

CREATE UNIQUE INDEX "league_members_tamer_id_key" ON "ecobeasts"."league_members"("tamer_id");
ALTER TABLE "ecobeasts"."league_members" ADD CONSTRAINT "league_members_league_id_fkey" FOREIGN KEY ("league_id") REFERENCES "ecobeasts"."leagues"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."league_members" ADD CONSTRAINT "league_members_tamer_id_fkey" FOREIGN KEY ("tamer_id") REFERENCES "ecobeasts"."tamers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

CREATE TABLE "ecobeasts"."player_league_runs" (
    "player_id" UUID NOT NULL,
    "league_id" INTEGER NOT NULL,
    "next_position" INTEGER NOT NULL DEFAULT 1,
    "fighting" BOOLEAN NOT NULL DEFAULT false,
    "started_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "player_league_runs_pkey" PRIMARY KEY ("player_id"),
    CONSTRAINT "player_league_runs_next_position_check" CHECK ("next_position" BETWEEN 1 AND 5)
);

CREATE INDEX "player_league_runs_league_id_idx" ON "ecobeasts"."player_league_runs"("league_id");
ALTER TABLE "ecobeasts"."player_league_runs" ADD CONSTRAINT "player_league_runs_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."player_league_runs" ADD CONSTRAINT "player_league_runs_league_id_fkey" FOREIGN KEY ("league_id") REFERENCES "ecobeasts"."leagues"("id") ON DELETE CASCADE ON UPDATE CASCADE;

CREATE TABLE "ecobeasts"."player_league_wins" (
    "id" SERIAL NOT NULL,
    "player_id" UUID NOT NULL,
    "league_id" INTEGER NOT NULL,
    "won_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "team" JSONB NOT NULL,

    CONSTRAINT "player_league_wins_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "player_league_wins_player_id_idx" ON "ecobeasts"."player_league_wins"("player_id");
CREATE INDEX "player_league_wins_league_id_idx" ON "ecobeasts"."player_league_wins"("league_id");
ALTER TABLE "ecobeasts"."player_league_wins" ADD CONSTRAINT "player_league_wins_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."player_league_wins" ADD CONSTRAINT "player_league_wins_league_id_fkey" FOREIGN KEY ("league_id") REFERENCES "ecobeasts"."leagues"("id") ON DELETE CASCADE ON UPDATE CASCADE;

INSERT INTO "ecobeasts"."tamer_xp_sources" ("id", "slug", "name", "amount") VALUES
    (9, 'league_champion', 'Primeira vitória contra o Campeão da Liga', 3000);
SELECT setval(pg_get_serial_sequence('"ecobeasts"."tamer_xp_sources"', 'id'), 9);
