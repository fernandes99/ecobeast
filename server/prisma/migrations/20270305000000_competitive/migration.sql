-- O competitivo: a Glória, o time de batalha de 3 e as lutas, que são o histórico (.specs/competitive/01-ranked-data.md).

CREATE TYPE "ecobeasts"."ranked_match_state" AS ENUM ('pending', 'fighting', 'done');

CREATE TABLE "ecobeasts"."ranked_profiles" (
    "player_id" UUID NOT NULL,
    "glory" INTEGER NOT NULL DEFAULT 0,
    "team_level_sum" INTEGER,
    "defenses_seen_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ranked_profiles_pkey" PRIMARY KEY ("player_id"),
    CONSTRAINT "ranked_profiles_glory_check" CHECK ("glory" >= 0)
);

CREATE TABLE "ecobeasts"."ranked_team_slots" (
    "player_id" UUID NOT NULL,
    "slot" INTEGER NOT NULL,
    "creature_uid" UUID NOT NULL,

    CONSTRAINT "ranked_team_slots_pkey" PRIMARY KEY ("player_id","slot"),
    CONSTRAINT "ranked_team_slots_slot_check" CHECK ("slot" BETWEEN 1 AND 3)
);

CREATE TABLE "ecobeasts"."ranked_matches" (
    "id" UUID NOT NULL,
    "attacker_id" UUID,
    "defender_id" UUID,
    "is_shadow" BOOLEAN NOT NULL,
    "attacker_name" TEXT NOT NULL,
    "defender_name" TEXT NOT NULL,
    "state" "ecobeasts"."ranked_match_state" NOT NULL DEFAULT 'pending',
    "attacker_won" BOOLEAN,
    "attacker_glory" INTEGER NOT NULL,
    "defender_glory" INTEGER NOT NULL,
    "attacker_delta" INTEGER,
    "defender_delta" INTEGER,
    "attacker_team" JSONB NOT NULL,
    "defender_team" JSONB NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "finished_at" TIMESTAMPTZ(3),

    CONSTRAINT "ranked_matches_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "ranked_profiles_glory_team_level_sum_idx" ON "ecobeasts"."ranked_profiles"("glory", "team_level_sum");
CREATE UNIQUE INDEX "ranked_team_slots_creature_uid_key" ON "ecobeasts"."ranked_team_slots"("creature_uid");
CREATE INDEX "ranked_matches_attacker_id_state_idx" ON "ecobeasts"."ranked_matches"("attacker_id", "state");
CREATE INDEX "ranked_matches_attacker_id_finished_at_idx" ON "ecobeasts"."ranked_matches"("attacker_id", "finished_at");
CREATE INDEX "ranked_matches_defender_id_finished_at_idx" ON "ecobeasts"."ranked_matches"("defender_id", "finished_at");

ALTER TABLE "ecobeasts"."ranked_profiles" ADD CONSTRAINT "ranked_profiles_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."ranked_team_slots" ADD CONSTRAINT "ranked_team_slots_player_id_fkey" FOREIGN KEY ("player_id") REFERENCES "ecobeasts"."players"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."ranked_team_slots" ADD CONSTRAINT "ranked_team_slots_creature_uid_fkey" FOREIGN KEY ("creature_uid") REFERENCES "ecobeasts"."creature_instances"("uid") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."ranked_matches" ADD CONSTRAINT "ranked_matches_attacker_id_fkey" FOREIGN KEY ("attacker_id") REFERENCES "ecobeasts"."players"("id") ON DELETE SET NULL ON UPDATE CASCADE;
ALTER TABLE "ecobeasts"."ranked_matches" ADD CONSTRAINT "ranked_matches_defender_id_fkey" FOREIGN KEY ("defender_id") REFERENCES "ecobeasts"."players"("id") ON DELETE SET NULL ON UPDATE CASCADE;
