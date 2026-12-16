import { dealsDamage } from '../battle/ai.js';
import { EMERGENCY_SKILL } from '../battle/emergency.js';
import { combatantAt, occupiedSpots } from '../battle/field.js';
import { endProvoked } from '../battle/status.js';
import type { BattleSkill, Combatant, Spot } from '../battle/types.js';
import { type HexCoord, hexDistance } from '../exploration/hex.js';
import { areaOf, isDash, isTeleport } from './areas.js';
import { cellOf, sameCell, standingAt } from './board.js';
import type { BoardContext, BoardState } from './types.js';

export const PROVOKED_ATTACK_ONLY = 'Provocado: só dá para atacar.';
export const PROVOKED_AIM = 'Provocado: mire em quem provocou.';
export const GUARD_ALLY = 'Escolha um aliado ao lado.';
export const GUARDED_STATUS = 'guarded';
export const PROVOKED_STATUS = 'provoked';

/** Uma Técnica que põe o Guardado (creature-roles/04). */
export function isGuard(skill: BattleSkill): boolean {
  return appliesStatus(skill, GUARDED_STATUS);
}

export function appliesStatus(skill: BattleSkill, statusSlug: string): boolean {
  return skill.effects.some(
    (effect) =>
      effect.effectSlug === 'apply_status' && effect.statusSlug === statusSlug,
  );
}

function linkedSpot(
  state: BoardState,
  link: Spot & { teamIndex: number },
): Spot | null {
  const spot = { side: link.side, position: link.position };
  return state[link.side].activeIndices[link.position] === link.teamIndex &&
    standingAt(state, spot)
    ? spot
    : null;
}

/** Quem provocou, se ainda está na mesma posição e de pé. */
export function provokerOf(
  state: BoardState,
  creature: Combatant,
): Spot | null {
  if (!creature.provokedTurns || !creature.provokedBy) return null;
  return linkedSpot(state, creature.provokedBy);
}

/** O guarda-costas de quem está em `spot`, se ainda está na mesma posição e de pé. */
export function guardOf(state: BoardState, spot: Spot): Spot | null {
  const link = combatantAt(state, spot).guardedBy;
  return link ? linkedSpot(state, { side: spot.side, ...link }) : null;
}

/** Alguma mira da Técnica, de `from`, pega quem está em `wanted`. */
export function canHit(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
  wanted: Spot,
): boolean {
  return state.board.cells.some((cell) => {
    const area = areaOf(state, spot, from, skill, cell);
    return !('error' in area) && area.foes.some((foe) => isSpot(foe, wanted));
  });
}

function isSpot(a: Spot, b: Spot): boolean {
  return a.side === b.side && a.position === b.position;
}

/** As recusas do Provocado (RF-09) e do Escudo Vivo em si mesmo (RF-11), depois da área. */
export function linkedRefusal(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
  aim: HexCoord | undefined,
): string | null {
  if (isGuard(skill) && aim && sameCell(aim, from)) return GUARD_ALLY;
  const provoker = provokerOf(state, combatantAt(state, spot));
  if (!provoker) return null;
  if (!dealsDamage(skill)) return PROVOKED_ATTACK_ONLY;
  if (
    skill.targetSlug === 'self' ||
    !canHit(state, spot, from, skill, provoker)
  ) {
    return null;
  }
  const area = aim ? areaOf(state, spot, from, skill, aim) : null;
  return area &&
    !('error' in area) &&
    area.foes.some((foe) => isSpot(foe, provoker))
    ? null
    : PROVOKED_AIM;
}

/** No começo da vez: acabam o Guardado que ela dava e o Provocado e o Guardado sem quem aplicou (RF-08 e RF-12). */
export function startVezLinks(context: BoardContext, spot: Spot): void {
  const { state, events } = context;
  const teamIndex = state[spot.side].activeIndices[spot.position];
  for (const ally of occupiedSpots(state, spot.side)) {
    const creature = combatantAt(state, ally);
    const link = creature.guardedBy;
    const byMe =
      link?.position === spot.position && link.teamIndex === teamIndex;
    const lost =
      ally.position === spot.position && link && !guardOf(state, ally);
    if (byMe || lost) {
      delete creature.guardedBy;
      events.push({ type: 'status_ended', ...ally, status: GUARDED_STATUS });
    }
  }
  const creature = combatantAt(state, spot);
  if (creature.provokedTurns && !provokerOf(state, creature)) {
    endProvoked(creature);
    events.push({ type: 'status_ended', ...spot, status: PROVOKED_STATUS });
  }
}

function isSingleStrike(skill: BattleSkill): boolean {
  return (
    skill === EMERGENCY_SKILL ||
    (skill.targetSlug === 'enemy' &&
      skill.areaShape === 'single' &&
      !isTeleport(skill) &&
      !isDash(skill))
  );
}

/** Quem toma o golpe de um alvo em `foe`: ele mesmo ou o guarda-costas ao lado (RF-13). */
export function struckSpot(
  context: BoardContext,
  spot: Spot,
  skill: BattleSkill,
  foe: Spot,
): Spot {
  const { state, events } = context;
  const target = combatantAt(state, foe);
  if (
    foe.side === spot.side ||
    !target.guardedBy ||
    !isSingleStrike(skill) ||
    target.isProtected
  ) {
    return foe;
  }
  const guard = guardOf(state, foe);
  if (!guard || hexDistance(cellOf(state, guard)!, cellOf(state, foe)!) !== 1) {
    delete target.guardedBy;
    events.push({ type: 'status_ended', ...foe, status: GUARDED_STATUS });
    return foe;
  }
  events.push({
    type: 'guarded_hit',
    ...foe,
    guard_position: guard.position,
  });
  return guard;
}
