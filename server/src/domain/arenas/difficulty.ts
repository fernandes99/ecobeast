import type { StatBlock } from '../rules/types.js';

export interface Band {
  slug: string;
  name: string;
  minRatio: number;
  color: string;
}

export interface RatedCreature {
  stats: StatBlock;
  elementIds: number[];
  fainted: boolean;
}

const strength = (creature: RatedCreature) =>
  Object.values(creature.stats).reduce((sum, value) => sum + value, 0);

function hit(
  attacker: RatedCreature,
  defender: RatedCreature,
  efficacy: ReadonlyMap<string, number>,
): number {
  return Math.max(
    ...attacker.elementIds.map((attack) =>
      defender.elementIds.reduce(
        (product, defense) =>
          product * (efficacy.get(`${attack}:${defense}`) ?? 1),
        1,
      ),
    ),
    0,
  );
}

function advantage(
  attackers: readonly RatedCreature[],
  defenders: readonly RatedCreature[],
  efficacy: ReadonlyMap<string, number>,
): number {
  let total = 0;
  for (const attacker of attackers) {
    for (const defender of defenders)
      total += hit(attacker, defender, efficacy);
  }
  return total / (attackers.length * defenders.length);
}

/**
 * A avaliação da Arena com a equipe de agora (arenas-league/02): a força dos N melhores
 * de pé, vezes a vantagem de Elemento, sobre a força do Mestre, na faixa que alcança.
 */
export function arenaDifficulty(
  player: readonly RatedCreature[],
  master: readonly RatedCreature[],
  efficacy: ReadonlyMap<string, number>,
  bands: readonly Band[],
): Band {
  const sorted = [...bands].sort((a, b) => a.minRatio - b.minRatio);
  const lowest = sorted[0]!;
  const standing = player
    .filter(({ fainted }) => !fainted)
    .sort((a, b) => strength(b) - strength(a))
    .slice(0, Math.max(1, master.length));
  if (standing.length === 0 || master.length === 0) return lowest;
  const mine = standing.reduce((sum, creature) => sum + strength(creature), 0);
  const theirs = master.reduce((sum, creature) => sum + strength(creature), 0);
  const theirAdvantage = advantage(master, standing, efficacy);
  const edge =
    theirAdvantage > 0
      ? advantage(standing, master, efficacy) / theirAdvantage
      : 1;
  const ratio = theirs > 0 ? (mine * edge) / theirs : Infinity;
  return sorted.filter(({ minRatio }) => ratio >= minRatio).at(-1) ?? lowest;
}
