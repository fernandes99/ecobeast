export const TAMER_XP_MULTIPLIER = 1.5;

/** Pesa muito contra os selvagens de nível baixo do começo e quase nada depois. */
export const ENEMY_LEVEL_BONUS = 3;

export function xpYield(baseXpYield: number, enemyLevel: number): number {
  return Math.floor((baseXpYield * (enemyLevel + ENEMY_LEVEL_BONUS)) / 7);
}

export function splitXp(total: number, receivers: number): number {
  return Math.max(1, Math.floor(total / receivers));
}
