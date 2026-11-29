export interface TamerLevelRow {
  level: number;
  xpTotal: number;
  rewardCoins: number;
  rewardItemId: number | null;
  rewardItemQuantity: number | null;
}

export type TamerXpSources = ReadonlyMap<string, number>;

export interface TamerBattleInput {
  rawEnemyXp: number;
  victory: boolean;
  opponentIsTamer: boolean;
  newSpeciesCount: number;
  /** O Domador da ilha (auralis/04): a primeira vitória, a do Mestre de Arena (05) ou uma revanche, no lugar do `tamer_win`. */
  islandTamer?: 'first' | 'rematch' | 'arena';
  islandUnlocked?: boolean;
  /** A primeira vitória contra o Campeão da Liga (arenas-league/04). */
  leagueChampion?: boolean;
}

export interface TamerLevelUp {
  xp: number;
  level: number;
  levels: TamerLevelRow[];
}

export function tamerXpFromBattle(
  input: TamerBattleInput,
  sources: TamerXpSources,
): number {
  const source = (slug: string): number => sources.get(slug) ?? 0;
  let xp = input.newSpeciesCount * source('new_species');
  if (input.victory) {
    xp += Math.floor((input.rawEnemyXp * source('battle_xp_percent')) / 100);
    if (input.islandTamer === 'first') xp += source('island_tamer_win');
    else if (input.islandTamer === 'arena') xp += source('arena');
    else if (input.islandTamer === 'rematch') {
      xp += source('island_tamer_rematch');
    } else if (input.opponentIsTamer) xp += source('tamer_win');
    if (input.islandUnlocked) xp += source('island_unlocked');
    if (input.leagueChampion) xp += source('league_champion');
  }
  return xp;
}

export function addTamerXp(
  xp: number,
  level: number,
  gained: number,
  levels: readonly TamerLevelRow[],
): TamerLevelUp {
  const total = xp + gained;
  const reached = levels.filter(
    (row) => row.level > level && row.xpTotal <= total,
  );
  return {
    xp: total,
    level: reached.at(-1)?.level ?? level,
    levels: reached,
  };
}

export function levelBounds(
  level: number,
  levels: readonly TamerLevelRow[],
): { levelXp: number; nextLevelXp: number | null } {
  return {
    levelXp: levels.find((row) => row.level === level)?.xpTotal ?? 0,
    nextLevelXp: levels.find((row) => row.level === level + 1)?.xpTotal ?? null,
  };
}
