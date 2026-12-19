import { combatantAt, rollChance } from '../battle/field.js';
import { statusChanceFactor } from '../items/held-effects.js';
import { changeStage } from '../battle/effects.js';
import {
  applyStatus,
  faintIfDown,
  hasStatus,
  isImmune,
} from '../battle/status.js';
import { breakShield, loseHp, shieldFields } from '../battle/shield.js';
import type { Spot } from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';
import { cellOf, isBlocked, sameCell, standingOnBoard } from './board.js';
import { blocksGround, obstacleCells } from './obstacle.js';
import type { BoardContext, BoardState, GroundMark } from './types.js';

export const TOXIC_POOL = 8;
const TRAIL_TRAIT = 'toxic_trail';
const TRAIL_ROUNDS = 3;

/** O Rastro Tóxico: o caminho do passo vira Poça Tóxica, menos o hexágono de chegada. */
export function leaveTrail(
  context: BoardContext,
  spot: Spot,
  from: HexCoord,
  path: HexCoord[],
): void {
  if (combatantAt(context.state, spot).traitSlug !== TRAIL_TRAIT) return;
  const cells = [from, ...path.slice(0, -1)];
  placeMarks(context, cells, TOXIC_POOL, TRAIL_ROUNDS, true);
}

export function markAt(
  state: BoardState,
  cell: HexCoord,
): GroundMark | undefined {
  return state.marks.find((mark) => sameCell(mark.cell, cell));
}

export function placeMarks(
  context: BoardContext,
  cells: HexCoord[],
  groundEffectId: number,
  turns: number,
  byRound = false,
): void {
  const { state, events } = context;
  const blocks = blocksGround(context.catalog, groundEffectId);
  const placed = blocks
    ? obstacleCells(state, cells)
    : cells.filter((cell) => !isBlocked(state, cell));
  for (const cell of placed) {
    state.marks = state.marks.filter((mark) => !sameCell(mark.cell, cell));
    state.marks.push({
      cell,
      groundEffectId,
      remaining: turns,
      ...(byRound ? { byRound } : {}),
      ...(blocks ? { blocks } : {}),
    });
    events.push({
      type: 'mark_placed',
      cell,
      ground_effect_id: groundEffectId,
      remaining: turns,
    });
  }
}

/**
 * Depois de cada vez: a marca age em quem está de pé nela, dos dois lados,
 * primeiro o jogador, em ordem de vaga. Os atributos da marca só mudam em
 * quem acabou de jogar (`actor`).
 */
export function applyMarks(context: BoardContext, actor: Spot): void {
  const { state } = context;
  const spots = [
    ...standingOnBoard(state, 'player'),
    ...standingOnBoard(state, 'enemy'),
  ];
  for (const spot of spots) {
    const mark = markAt(state, cellOf(state, spot)!);
    if (mark) applyMark(context, spot, mark, sameSpot(spot, actor));
  }
}

function sameSpot(a: Spot, b: Spot): boolean {
  return a.side === b.side && a.position === b.position;
}

function applyMark(
  context: BoardContext,
  spot: Spot,
  mark: GroundMark,
  justPlayed: boolean,
): void {
  const { state, catalog, events } = context;
  const effect = catalog.groundEffects.get(mark.groundEffectId);
  if (!effect) return;
  const creature = combatantAt(state, spot);
  if (effect.damagePercent !== null) {
    const { amount, absorbed } = loseHp(
      creature,
      Math.max(1, Math.floor((creature.stats.hp * effect.damagePercent) / 100)),
    );
    events.push({
      type: 'ground_damage',
      ...spot,
      amount,
      hp: creature.currentHp,
      ground_effect_id: mark.groundEffectId,
      ...shieldFields(creature, absorbed),
    });
    breakShield(events, spot, creature, absorbed);
    faintIfDown(context, spot);
  }
  if (effect.healPercent !== null && creature.currentHp > 0) {
    const amount = Math.min(
      Math.max(1, Math.floor((creature.stats.hp * effect.healPercent) / 100)),
      creature.stats.hp - creature.currentHp,
    );
    if (amount > 0) {
      creature.currentHp += amount;
      events.push({
        type: 'ground_heal',
        ...spot,
        amount,
        hp: creature.currentHp,
        ground_effect_id: mark.groundEffectId,
      });
    }
  }
  // Sem tentar de novo quem já tem o status ou é imune: a marca age a cada vez da fila.
  if (
    effect.statusSlug !== null &&
    creature.currentHp > 0 &&
    !hasStatus(creature, effect.statusSlug) &&
    !isImmune(context, creature, effect.statusSlug) &&
    (statusChanceFactor(creature) >= 1 ||
      rollChance(statusChanceFactor(creature), context.random))
  ) {
    applyStatus(context, spot, effect.statusSlug);
  }
  if (!justPlayed || creature.currentHp <= 0) return;
  for (const { statSlug, stages } of effect.stats) {
    changeStage(context, spot, statSlug, stages);
  }
}

export function ageMarks(context: BoardContext, byRound = false): void {
  const { state, events } = context;
  const kept: GroundMark[] = [];
  for (const mark of state.marks) {
    if ((mark.byRound ?? false) !== byRound) {
      kept.push(mark);
      continue;
    }
    mark.remaining -= 1;
    if (mark.remaining > 0) kept.push(mark);
    else events.push({ type: 'mark_ended', cell: mark.cell });
  }
  state.marks = kept;
}
