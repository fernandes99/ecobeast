-- A Puffcoo nasce também à Noite (puffcoo-line/04) e o Snekit também de Manhã (snekit-line/03).
INSERT INTO "ecobeasts"."species_day_phases" ("species_id", "day_phase_id") VALUES
  (15, 4),
  (23, 1)
ON CONFLICT DO NOTHING;
