export interface CappedCreature {
  id: string;
  speciesId: number;
  level: number;
  fainted: boolean;
}

/** Quem da equipe passa do nível máximo da Arena, desmaiado também (arenas-league/02). */
export function levelCapBlockers<T extends CappedCreature>(
  team: readonly T[],
  cap: number | null,
): T[] {
  if (cap === null) return [];
  return team.filter(({ level }) => level > cap);
}
