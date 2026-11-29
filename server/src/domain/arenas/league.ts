/** Os 4 Guardiões e o Campeão (arenas-league/04). */
export const LEAGUE_SIZE = 5;

export interface LeagueStep {
  nextPosition: number | null;
  champion: boolean;
}

/** O que a luta de `position` faz com a tentativa da Liga. */
export function leagueStep(
  position: number,
  result: 'victory' | 'defeat',
): LeagueStep {
  if (result !== 'victory') return { nextPosition: null, champion: false };
  if (position >= LEAGUE_SIZE) return { nextPosition: null, champion: true };
  return { nextPosition: position + 1, champion: false };
}

/**
 * A luta da Liga só conta se a tentativa ainda está nela: o Desistir, a cura ou outra
 * luta no meio apagam a tentativa, e a luta que sobrar não vale.
 */
export function leagueRunMatches(
  run: { nextPosition: number; fighting: boolean } | null,
  position: number,
): boolean {
  return run !== null && run.fighting && run.nextPosition === position;
}
