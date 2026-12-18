import { activeAt, combatantAt, isStanding, rollChance } from './field.js';
import { clampStage } from './stages.js';
import { breakShield, grantShield, loseHp, shieldFields } from './shield.js';
import { applyStatus, endProvoked } from './status.js';
import { statusChanceFactor } from '../items/held-effects.js';
import type {
  BattleSkill,
  BattleSkillEffect,
  Combatant,
  Spot,
  StageSlug,
  TurnContext,
} from './types.js';

/** Efeitos que valem sempre no autor, sem coluna de alvo no catálogo. */
const AUTHOR_EFFECTS = new Set(['heal', 'drain', 'recoil', 'self_damage']);
/** Numa Técnica para o time, a cura vai para o aliado escolhido. */
const ALLY_AUTHOR_EFFECTS = new Set(['drain', 'recoil', 'self_damage']);
/** O Talismã da Sorte corta a chance destes (new-items/03). */
const STATUS_EFFECTS = new Set(['apply_status', 'flinch']);
/** O dano fixo já foi o golpe (actions.ts); o Empurrar e o Puxar são do tabuleiro (displacement.ts). */
const SKIPPED_EFFECTS = new Set(['fixed_damage', 'push', 'pull', 'extra_vez']);

export function applyEffects(
  context: TurnContext,
  author: Spot,
  foe: Spot | null,
  skill: BattleSkill,
  dealt: number,
): void {
  for (const effect of skill.effects) {
    if (SKIPPED_EFFECTS.has(effect.effectSlug)) continue;
    const affected = isOnAuthor(effect, skill) ? author : foe;
    const creature = affected && activeAt(context.state, affected);
    if (!creature || !isStanding(creature)) continue;
    const factor = STATUS_EFFECTS.has(effect.effectSlug)
      ? statusChanceFactor(creature)
      : 1;
    if (!rollChance((effect.chance / 100) * factor, context.random)) continue;
    applyEffect(context, effect, affected!, dealt, author);
  }
}

function isOnAuthor(effect: BattleSkillEffect, skill: BattleSkill): boolean {
  const onAuthor =
    skill.targetSlug === 'ally' ? ALLY_AUTHOR_EFFECTS : AUTHOR_EFFECTS;
  return (
    onAuthor.has(effect.effectSlug) ||
    (effect.targetSlug ?? skill.targetSlug) === 'self'
  );
}

function applyEffect(
  context: TurnContext,
  effect: BattleSkillEffect,
  spot: Spot,
  dealt: number,
  author: Spot,
): void {
  const creature = combatantAt(context.state, spot);
  const percent = effect.percent ?? 0;
  switch (effect.effectSlug) {
    case 'apply_status':
      applyStatus(context, spot, effect.statusSlug!, author);
      break;
    case 'flinch':
      creature.isFeared = true;
      break;
    case 'modify_stat':
      if (!changeStage(context, spot, effect.statSlug!, effect.stages!)) {
        context.events.push({ type: 'effect_failed', ...spot });
      }
      break;
    case 'heal':
      if (!restoreHp(context, spot, portion(creature.stats.hp, percent))) {
        context.events.push({ type: 'effect_failed', ...spot });
      }
      break;
    case 'drain':
      restoreHp(context, spot, portion(dealt, percent));
      break;
    case 'recoil':
      hurtAuthor(context, spot, portion(dealt, percent));
      break;
    case 'self_damage':
      hurtAuthor(context, spot, portion(creature.stats.hp, percent));
      break;
    case 'cleanse':
      cleanse(context, spot);
      break;
    case 'shield':
      grantShield(context, spot, percent);
      break;
  }
}

/** Os estados ruins, na ordem do catálogo: o principal e os passageiros, sem o Revigorado. */
export function badStatuses(creature: Combatant): string[] {
  return [
    ...(creature.statusSlug ? [creature.statusSlug] : []),
    ...(creature.confusionTurns > 0 ? ['confusion'] : []),
    ...(creature.isFeared ? ['fear'] : []),
    ...(creature.trappedTurns > 0 ? ['trapped'] : []),
    ...(creature.isDazed ? ['dazed'] : []),
    ...(creature.soakedTurns > 0 ? ['soaked'] : []),
    ...((creature.provokedTurns ?? 0) > 0 ? ['provoked'] : []),
  ];
}

/** Tira os estados ruins; o Revigorado, o Protegido, o Guardado e os atributos ficam (creature-roles/03 e 04). */
function cleanse(context: TurnContext, spot: Spot): void {
  const creature = combatantAt(context.state, spot);
  const statuses = badStatuses(creature);
  if (statuses.length === 0) {
    context.events.push({ type: 'effect_failed', ...spot });
    return;
  }
  creature.statusSlug = null;
  creature.sleepTurns = 0;
  creature.confusionTurns = 0;
  creature.isFeared = false;
  creature.trappedTurns = 0;
  creature.isDazed = false;
  creature.soakedTurns = 0;
  endProvoked(creature);
  context.events.push({ type: 'status_cleansed', ...spot, statuses });
}

export function changeStage(
  context: TurnContext,
  spot: Spot,
  stat: StageSlug,
  stages: number,
): boolean {
  const creature = combatantAt(context.state, spot);
  const value = clampStage(creature.stages[stat] + stages);
  const change = value - creature.stages[stat];
  if (change === 0) return false;
  creature.stages[stat] = value;
  context.events.push({
    type: 'stat_changed',
    ...spot,
    stat,
    stages: change,
    value,
  });
  return true;
}

function portion(value: number, percent: number): number {
  return Math.max(1, Math.floor((value * percent) / 100));
}

function restoreHp(context: TurnContext, spot: Spot, amount: number): boolean {
  const creature = combatantAt(context.state, spot);
  const healed = Math.min(amount, creature.stats.hp - creature.currentHp);
  // Um ajuste no painel pode deixar o HP atual acima do novo máximo.
  if (healed <= 0) return false;
  creature.currentHp += healed;
  context.events.push({
    type: 'healed',
    ...spot,
    amount: healed,
    hp: creature.currentHp,
  });
  return true;
}

function hurtAuthor(context: TurnContext, spot: Spot, amount: number): void {
  const creature = combatantAt(context.state, spot);
  const { amount: damage, absorbed } = loseHp(creature, amount);
  context.events.push({
    type: 'recoil',
    ...spot,
    damage,
    hp: creature.currentHp,
    ...shieldFields(creature, absorbed),
  });
  breakShield(context.events, spot, creature, absorbed);
}
