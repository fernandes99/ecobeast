import type { Random } from '../battle/types.js';

/** Os 3 do time de batalha e da luta competitiva (competitive). */
export const RANKED_TEAM_SIZE = 3;

const BASE_STAKE = 30;
const STAKE_STEP = 20;
const MIN_STAKE = 5;
const MAX_STAKE = 60;
const PICK_AMONG = 10;

const clamp = (value: number, low: number, high: number) =>
  Math.min(Math.max(value, low), high);

/** O que o atacante ganha vencendo e perde perdendo (competitive/01, RF-02). */
export function gloryStake(
  attacker: number,
  defender: number,
): { win: number; loss: number } {
  return {
    win: clamp(
      Math.round(BASE_STAKE + (defender - attacker) / STAKE_STEP),
      MIN_STAKE,
      MAX_STAKE,
    ),
    loss: clamp(
      Math.round(BASE_STAKE + (attacker - defender) / STAKE_STEP),
      MIN_STAKE,
      MAX_STAKE,
    ),
  };
}

/** Quanto uma derrota tira em cada lado: a porcentagem da divisão de cada um. */
export interface LossPercents {
  attacker: number;
  defender: number;
}

/** A perda pela porcentagem da divisão, nunca menos de 1 (ranked-ladder/01, RF-05). */
export function scaledLoss(loss: number, lossPercent: number): number {
  return Math.max(1, Math.round((loss * lossPercent) / 100));
}

/** O defensor vencido perde metade do ganho; vencendo, não ganha nada. */
export function gloryResult(
  attacker: number,
  defender: number,
  attackerWon: boolean,
  shadow: boolean,
  percents: LossPercents,
): { attackerDelta: number; defenderDelta: number } {
  const stake = gloryStake(attacker, defender);
  if (!attackerWon) {
    return {
      attackerDelta: -scaledLoss(stake.loss, percents.attacker),
      defenderDelta: 0,
    };
  }
  return {
    attackerDelta: stake.win,
    defenderDelta: shadow
      ? 0
      : -scaledLoss(Math.floor(stake.win / 2), percents.defender),
  };
}

/** O que a luta vale para o atacante, mostrado no VS (ranked-ladder/01, RF-07). */
export function matchStake(
  attackerGlory: number,
  defenderGlory: number,
  attackerPercent: number,
): { win: number; loss: number } {
  const stake = gloryStake(attackerGlory, defenderGlory);
  return { win: stake.win, loss: scaledLoss(stake.loss, attackerPercent) };
}

export function applyGlory(glory: number, delta: number): number {
  return Math.max(glory + delta, 0);
}

/** As faixas da busca, em Glória e em soma dos níveis dos 3 (competitive/01, RF-05). */
export const MATCH_BANDS: readonly { glory: number; levelSum: number }[] = [
  { glory: 100, levelSum: 9 },
  { glory: 250, levelSum: 18 },
  { glory: 500, levelSum: 30 },
  { glory: Infinity, levelSum: Infinity },
];

/** Um entre os 10 primeiros, que já vêm pela distância da Glória. */
export function pickOpponent<T>(candidates: T[], random: Random): T | null {
  const pool = candidates.slice(0, PICK_AMONG);
  if (pool.length === 0) return null;
  return pool[Math.floor(random() * pool.length)];
}

/** O time do Domador sombra: uma espécie sorteada em cada nível do time do atacante. */
export function shadowTeam(
  levels: number[],
  speciesIds: number[],
  random: Random,
): { speciesId: number; level: number }[] {
  const pool = [...speciesIds];
  return levels.map((level) => {
    const source = pool.length > 0 ? pool : speciesIds;
    const index = Math.floor(random() * source.length);
    const speciesId = source[index];
    if (source === pool) pool.splice(index, 1);
    return { speciesId, level };
  });
}

export interface TeamCandidate {
  uid: string;
  location: 'party' | 'storage';
  partySlot: number | null;
  caughtAt: Date;
}

/** O primeiro time: a equipe pela ordem e o Santuário pela captura; nulo sem 3. */
export function defaultTeam(creatures: TeamCandidate[]): string[] | null {
  if (creatures.length < RANKED_TEAM_SIZE) return null;
  const party = creatures
    .filter((creature) => creature.location === 'party')
    .sort((a, b) => (a.partySlot ?? 0) - (b.partySlot ?? 0));
  const storage = creatures
    .filter((creature) => creature.location !== 'party')
    .sort((a, b) => a.caughtAt.getTime() - b.caughtAt.getTime());
  return [...party, ...storage]
    .slice(0, RANKED_TEAM_SIZE)
    .map((creature) => creature.uid);
}
