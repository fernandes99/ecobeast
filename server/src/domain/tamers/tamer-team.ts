export const MAX_TAMER_CREATURES = 6;
export const MAX_TAMER_LEVEL = 100;
const MAX_SIZE = 3;

export const SIZE_RANGE = 'O formato precisa ser 1×1, 2×2 ou 3×3.';
export const TEAM_SIZE = `A equipe precisa ter de 1 a ${MAX_TAMER_CREATURES} Ecobeasts.`;
export const SPECIES_MISSING = 'Esse Ecobeast não existe.';
export const LEVEL_RANGE = `O nível precisa ser de 1 a ${MAX_TAMER_LEVEL}.`;

export function tooSmallFor(size: number): string {
  return `Um Domador ${size}×${size} precisa de pelo menos ${size} Ecobeasts.`;
}

export interface TamerTeamInput {
  size: number;
  creatures: { speciesId: number; level: number }[];
}

/** A primeira regra que a equipe fixa quebra (npc-fixed-teams/01), ou nulo. */
export function tamerTeamError(
  input: TamerTeamInput,
  speciesIds: ReadonlySet<number>,
): string | null {
  const { size, creatures } = input;
  if (!Number.isInteger(size) || size < 1 || size > MAX_SIZE) return SIZE_RANGE;
  if (creatures.length < 1 || creatures.length > MAX_TAMER_CREATURES) {
    return TEAM_SIZE;
  }
  for (const { speciesId, level } of creatures) {
    if (!speciesIds.has(speciesId)) return SPECIES_MISSING;
    if (!Number.isInteger(level) || level < 1 || level > MAX_TAMER_LEVEL) {
      return LEVEL_RANGE;
    }
  }
  if (creatures.length < size) return tooSmallFor(size);
  return null;
}
