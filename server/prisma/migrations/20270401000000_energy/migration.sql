-- A energia do Domador: os números numa linha só, o saldo e a hora no jogador, e os contadores (.specs/energy/01-energy-balance.md).

CREATE TABLE "ecobeasts"."energy_rules" (
    "id" INTEGER NOT NULL DEFAULT 1,
    "max_energy" INTEGER NOT NULL,
    "regen_seconds" INTEGER NOT NULL,
    "battle_cost" INTEGER NOT NULL,
    "level_up_energy" INTEGER NOT NULL,
    "refill_energy" INTEGER NOT NULL,
    "refill_pearl_price" INTEGER NOT NULL,
    "energy_cap" INTEGER NOT NULL,

    CONSTRAINT "energy_rules_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "energy_rules_id_check" CHECK ("id" = 1),
    CONSTRAINT "energy_rules_max_energy_check" CHECK ("max_energy" >= 1),
    CONSTRAINT "energy_rules_regen_seconds_check" CHECK ("regen_seconds" >= 1),
    CONSTRAINT "energy_rules_battle_cost_check" CHECK ("battle_cost" >= 1),
    CONSTRAINT "energy_rules_level_up_energy_check" CHECK ("level_up_energy" >= 0),
    CONSTRAINT "energy_rules_refill_energy_check" CHECK ("refill_energy" >= 1),
    CONSTRAINT "energy_rules_refill_pearl_price_check" CHECK ("refill_pearl_price" >= 1),
    CONSTRAINT "energy_rules_energy_cap_check" CHECK ("energy_cap" >= "max_energy")
);

-- O preço e o teto são uma proposta a revisar pelo dono.
INSERT INTO "ecobeasts"."energy_rules"
    ("id", "max_energy", "regen_seconds", "battle_cost", "level_up_energy", "refill_energy", "refill_pearl_price", "energy_cap")
VALUES (1, 10, 600, 1, 5, 10, 20, 99);

ALTER TABLE "ecobeasts"."players" ADD COLUMN "energy" INTEGER NOT NULL DEFAULT 10;
ALTER TABLE "ecobeasts"."players" ADD COLUMN "energy_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE "ecobeasts"."players" ADD CONSTRAINT "players_energy_check" CHECK ("energy" >= 0);

INSERT INTO "ecobeasts"."counters" ("id", "slug", "name", "subject") VALUES
    (20, 'energy_spent', 'Energia gasta', 'none'),
    (21, 'energy_bought', 'Energia comprada', 'none');
SELECT setval(pg_get_serial_sequence('"ecobeasts"."counters"', 'id'), (SELECT MAX("id") FROM "ecobeasts"."counters"));
