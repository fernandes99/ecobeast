import type { BattleStatSlug, Combatant, StageSlug } from './types.js';

const MIN_STAGE = -6;
const MAX_STAGE = 6;
const PARALYSIS_SPEED = 0.5;

export function noStages(): Record<StageSlug, number> {
  return {
    atk: 0,
    def: 0,
    sp_atk: 0,
    sp_def: 0,
    spd: 0,
    accuracy: 0,
    evasion: 0,
  };
}

export function clampStage(stage: number): number {
  return Math.min(MAX_STAGE, Math.max(MIN_STAGE, stage));
}

export function stageMultiplier(stage: number): number {
  return stage >= 0 ? (2 + stage) / 2 : 2 / (2 - stage);
}

/** O multiplicador dos itens no atributo (new-items/01): os Pós e o item segurado. */
export function itemStatFactor(
  combatant: Combatant,
  slug: BattleStatSlug,
): number {
  const percent =
    (combatant.statPercent?.[slug] ?? 0) +
    (combatant.held?.statPercent?.[slug] ?? 0);
  return 1 + percent / 100;
}

export function effectiveStat(
  combatant: Combatant,
  slug: BattleStatSlug,
): number {
  const value =
    combatant.stats[slug] *
    stageMultiplier(combatant.stages[slug]) *
    itemStatFactor(combatant, slug);
  const isSlowed = slug === 'spd' && combatant.statusSlug === 'paralysis';
  return isSlowed ? value * PARALYSIS_SPEED : value;
}
