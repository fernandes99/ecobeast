import { calculateDamage, rollDamageFactor } from './damage.js';
import { awardXp, heldItem } from './experience.js';
import { combatantAt, rollChance } from './field.js';
import { breakShield, loseHp, shieldFields } from './shield.js';
import type {
  BattleSkill,
  CannotActReason,
  Combatant,
  Random,
  Spot,
  TurnContext,
} from './types.js';

const PARALYSIS_CHANCE = 0.25;
const THAW_CHANCE = 0.2;
const CONFUSED_HIT_CHANCE = 0.33;
const MAX_SLEEP_TURNS = 3;
const MIN_CONFUSION_TURNS = 2;
const MAX_CONFUSION_TURNS = 5;
const TRAPPED_TURNS = 2;
const PROVOKED_TURNS = 2;
const SOAKED_TURNS = 3;
const INVIGORATED_TURNS = 5;
const INVIGORATED_HEAL = 1 / 16;

const END_OF_TURN_LOSS: Record<string, number> = {
  burn: 1 / 16,
  poison: 1 / 8,
};

const CONFUSED_HIT: BattleSkill = {
  id: 0,
  elementId: null,
  elementSlug: null,
  category: 'physical',
  power: 40,
  accuracy: 0,
  maxPp: 0,
  cooldown: 0,
  priority: 0,
  critStage: 0,
  minHits: 1,
  maxHits: 1,
  targetSlug: 'self',
  effects: [],
  areaShape: 'single',
  range: 1,
  pierces: false,
  groundEffectId: null,
  groundTurns: null,
};

export function rollSleepTurns(random: Random): number {
  return 1 + Math.floor(random() * MAX_SLEEP_TURNS);
}

export function canAct(context: TurnContext, spot: Spot): boolean {
  const creature = combatantAt(context.state, spot);
  if (creature.isFeared) return loseTurn(context, spot, 'fear');
  if (creature.statusSlug === 'freeze' && !thaw(context, spot)) return false;
  if (creature.statusSlug === 'sleep' && !wakeUp(context, spot)) return false;
  if (
    creature.statusSlug === 'paralysis' &&
    rollChance(PARALYSIS_CHANCE, context.random)
  ) {
    return loseTurn(context, spot, 'paralysis');
  }
  return creature.confusionTurns === 0 || !hitsItself(context, spot);
}

function loseTurn(
  context: TurnContext,
  spot: Spot,
  reason: CannotActReason,
): false {
  context.events.push({ type: 'cannot_act', ...spot, reason });
  return false;
}

function thaw(context: TurnContext, spot: Spot): boolean {
  if (!rollChance(THAW_CHANCE, context.random)) {
    return loseTurn(context, spot, 'freeze');
  }
  combatantAt(context.state, spot).statusSlug = null;
  context.events.push({ type: 'thawed', ...spot });
  return true;
}

function wakeUp(context: TurnContext, spot: Spot): boolean {
  const creature = combatantAt(context.state, spot);
  if (creature.sleepTurns > 0) {
    creature.sleepTurns -= 1;
    return loseTurn(context, spot, 'sleep');
  }
  creature.statusSlug = null;
  context.events.push({ type: 'woke_up', ...spot });
  return true;
}

function hitsItself(context: TurnContext, spot: Spot): boolean {
  const { catalog, events, random } = context;
  const creature = combatantAt(context.state, spot);
  creature.confusionTurns -= 1;

  const isHit = rollChance(CONFUSED_HIT_CHANCE, random);
  if (isHit) {
    const damage = calculateDamage({
      attacker: creature,
      defender: creature,
      skill: CONFUSED_HIT,
      catalog,
      isCritical: false,
      randomFactor: rollDamageFactor(random),
    });
    const { amount: lost, absorbed } = loseHp(creature, damage);
    events.push({
      type: 'confused_hit',
      ...spot,
      damage: lost,
      hp: creature.currentHp,
      ...shieldFields(creature, absorbed),
    });
    breakShield(events, spot, creature, absorbed);
  }
  if (creature.confusionTurns === 0 && creature.currentHp > 0) {
    events.push({ type: 'status_ended', ...spot, status: 'confusion' });
  }
  return isHit;
}

export function applyStatus(
  context: TurnContext,
  spot: Spot,
  statusSlug: string,
  author?: Spot,
): void {
  const { events, random } = context;
  const creature = combatantAt(context.state, spot);
  if (
    isImmune(context, creature, statusSlug) ||
    !(statusSlug === 'provoked' || statusSlug === 'guarded'
      ? setLinked(context, spot, statusSlug, author)
      : setStatus(creature, statusSlug, random))
  ) {
    events.push({ type: 'effect_failed', ...spot });
    return;
  }
  events.push({ type: 'status_applied', ...spot, status: statusSlug });
}

/**
 * O Provocado e o Guardado guardam quem aplicou e trocam por um novo (RF-06); um
 * guarda-costas guarda um aliado por vez.
 */
function setLinked(
  context: TurnContext,
  spot: Spot,
  statusSlug: 'provoked' | 'guarded',
  author: Spot | undefined,
): boolean {
  const { state } = context;
  if (!author) return false;
  const teamIndex = state[author.side].activeIndices[author.position];
  if (teamIndex === null || teamIndex === undefined) return false;
  const creature = combatantAt(state, spot);
  if (statusSlug === 'provoked') {
    if (author.side === spot.side) return false;
    creature.provokedTurns = PROVOKED_TURNS;
    creature.provokedBy = {
      side: author.side,
      position: author.position,
      teamIndex,
    };
    return true;
  }
  if (author.side !== spot.side || author.position === spot.position) {
    return false;
  }
  state[spot.side].activeIndices.forEach((index, position) => {
    if (position === spot.position || index === null) return;
    const other = state[spot.side].team[index]!;
    if (
      other.guardedBy?.position === author.position &&
      other.guardedBy.teamIndex === teamIndex
    ) {
      delete other.guardedBy;
      context.events.push({
        type: 'status_ended',
        side: spot.side,
        position,
        status: 'guarded',
      });
    }
  });
  creature.guardedBy = { position: author.position, teamIndex };
  return true;
}

export function isImmune(
  context: TurnContext,
  creature: Combatant,
  statusSlug: string,
): boolean {
  const immuneElementIds =
    context.catalog.statusImmunities.get(statusSlug) ?? [];
  return creature.elementIds.some((elementId) =>
    immuneElementIds.includes(elementId),
  );
}

export function hasStatus(creature: Combatant, statusSlug: string): boolean {
  switch (statusSlug) {
    case 'confusion':
      return creature.confusionTurns > 0;
    case 'fear':
      return creature.isFeared;
    case 'trapped':
      return (creature.trappedTurns ?? 0) > 0;
    case 'soaked':
      return (creature.soakedTurns ?? 0) > 0;
    case 'invigorated':
      return (creature.invigoratedTurns ?? 0) > 0;
    case 'dazed':
      return creature.isDazed;
    case 'provoked':
      return (creature.provokedTurns ?? 0) > 0;
    case 'guarded':
      return creature.guardedBy !== undefined;
    default:
      return creature.statusSlug !== null;
  }
}

function setStatus(
  creature: Combatant,
  statusSlug: string,
  random: Random,
): boolean {
  switch (statusSlug) {
    case 'confusion': {
      if (creature.confusionTurns > 0) return false;
      const range = MAX_CONFUSION_TURNS - MIN_CONFUSION_TURNS + 1;
      creature.confusionTurns =
        MIN_CONFUSION_TURNS + Math.floor(random() * range);
      return true;
    }
    case 'fear':
      creature.isFeared = true;
      return true;
    case 'trapped':
      if ((creature.trappedTurns ?? 0) > 0) return false;
      creature.trappedTurns = TRAPPED_TURNS;
      return true;
    case 'soaked':
      creature.soakedTurns = SOAKED_TURNS;
      return true;
    case 'invigorated':
      if ((creature.invigoratedTurns ?? 0) > 0) return false;
      creature.invigoratedTurns = INVIGORATED_TURNS;
      return true;
    case 'dazed':
      if (creature.isDazed) return false;
      creature.isDazed = true;
      return true;
    default:
      if (creature.statusSlug !== null) return false;
      creature.statusSlug = statusSlug;
      if (statusSlug === 'sleep') creature.sleepTurns = rollSleepTurns(random);
      return true;
  }
}

export function clearVolatile(creature: Combatant): void {
  creature.confusionTurns = 0;
  creature.isFeared = false;
  creature.trappedTurns = 0;
  creature.soakedTurns = 0;
  creature.invigoratedTurns = 0;
  creature.isDazed = false;
  creature.isProtected = false;
  endProvoked(creature);
  delete creature.guardedBy;
  delete creature.shieldHp;
}

export function faintIfDown(context: TurnContext, spot: Spot): void {
  const creature = combatantAt(context.state, spot);
  if (creature.currentHp > 0) return;
  const firstFall = creature.fainted !== true;
  creature.fainted = true;
  creature.statusSlug = null;
  creature.sleepTurns = 0;
  clearVolatile(creature);
  context.events.push({ type: 'fainted', ...spot });
  if (spot.side === 'enemy' && firstFall) awardXp(context, creature);
}

export function applyStatusDamage(context: TurnContext, spot: Spot): void {
  const creature = combatantAt(context.state, spot);
  const status = creature.statusSlug;
  const loss = status === null ? undefined : END_OF_TURN_LOSS[status];
  if (status !== null && loss !== undefined) {
    const { amount: damage, absorbed } = loseHp(
      creature,
      Math.max(1, Math.floor(creature.stats.hp * loss)),
    );
    context.events.push({
      type: 'status_damage',
      ...spot,
      status,
      damage,
      hp: creature.currentHp,
      ...shieldFields(creature, absorbed),
    });
    breakShield(context.events, spot, creature, absorbed);
    faintIfDown(context, spot);
  }
}

/** Fim da vez de quem está revigorado: cura 1/16 do HP máximo, sem passar dele. */
export function applyInvigoratedHeal(context: TurnContext, spot: Spot): void {
  const creature = combatantAt(context.state, spot);
  if ((creature.invigoratedTurns ?? 0) <= 0 || creature.currentHp <= 0) return;
  const amount = Math.min(
    Math.max(1, Math.floor(creature.stats.hp * INVIGORATED_HEAL)),
    creature.stats.hp - creature.currentHp,
  );
  if (amount <= 0) return;
  creature.currentHp += amount;
  context.events.push({
    type: 'status_heal',
    ...spot,
    status: 'invigorated',
    amount,
    hp: creature.currentHp,
  });
}

export function applyHeldHeal(context: TurnContext, spot: Spot): void {
  const creature = combatantAt(context.state, spot);
  const divisor = heldItem(context.catalog, creature)?.endTurnHeal ?? null;
  if (divisor === null || creature.currentHp <= 0) return;
  const amount = Math.min(
    Math.max(1, Math.floor(creature.stats.hp / divisor)),
    creature.stats.hp - creature.currentHp,
  );
  if (amount <= 0) return;
  creature.currentHp += amount;
  context.events.push({
    type: 'held_heal',
    ...spot,
    item_id: creature.heldItemId!,
    amount,
    hp: creature.currentHp,
  });
}

const COUNTED: readonly [
  'trappedTurns' | 'soakedTurns' | 'invigoratedTurns',
  string,
][] = [
  ['trappedTurns', 'trapped'],
  ['soakedTurns', 'soaked'],
  ['invigoratedTurns', 'invigorated'],
];

/** Fim da vez: os estados contados por vez perdem uma, e o que chega a 0 acaba. */
export function countVolatiles(context: TurnContext, spot: Spot): void {
  const creature = combatantAt(context.state, spot);
  for (const [field, status] of COUNTED) {
    const left = creature[field] ?? 0;
    creature[field] = Math.max(0, left - 1);
    if (left === 1) {
      context.events.push({ type: 'status_ended', ...spot, status });
    }
  }
  if (creature.provokedTurns) {
    creature.provokedTurns -= 1;
    if (creature.provokedTurns === 0) {
      endProvoked(creature);
      context.events.push({
        type: 'status_ended',
        ...spot,
        status: 'provoked',
      });
    }
  }
}

export function endProvoked(creature: Combatant): void {
  delete creature.provokedTurns;
  delete creature.provokedBy;
}
