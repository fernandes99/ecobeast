import { combatantAt } from '../battle/field.js';
import type { BattleSkill, Spot } from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';
import { areaOf } from './areas.js';
import type { BoardContext, BoardState } from './types.js';

/** A Vez a mais (creature-roles/08): o aliado age de novo logo depois de quem usou. */
export const EXTRA_VEZ_EFFECT = 'extra_vez';
export const EXTRA_VEZ_SELF =
  'A vez a mais vai para um aliado, e não para quem usou.';
export const EXTRA_VEZ_TWICE =
  'Esse aliado já ganhou uma vez a mais nesta rodada.';
export const EXTRA_VEZ_CHAIN = 'Na vez a mais não dá para dar outra vez.';

export function isExtraVez(skill: BattleSkill): boolean {
  return skill.effects.some((effect) => effect.effectSlug === EXTRA_VEZ_EFFECT);
}

export function inExtraVez(state: BoardState): boolean {
  return state.queue[0]?.extra === true;
}

/** As travas do RF-05: sem a Técnica sair, o PP e o cooldown não são gastos. */
export function extraVezRefusal(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
  aim: HexCoord | undefined,
): string | null {
  if (!isExtraVez(skill)) return null;
  if (inExtraVez(state)) return EXTRA_VEZ_CHAIN;
  if (!aim) return null;
  const area = areaOf(state, spot, from, skill, aim);
  if ('error' in area) return null;
  const ally = area.foes[0];
  if (!ally) return null;
  if (ally.side === spot.side && ally.position === spot.position) {
    return EXTRA_VEZ_SELF;
  }
  return combatantAt(state, ally).extraVezRound === state.round
    ? EXTRA_VEZ_TWICE
    : null;
}

/** Põe a vez a mais logo depois de quem está na vez; a vez de sempre fica na fila. */
export function grantExtraVez(context: BoardContext, ally: Spot): void {
  const { state, events } = context;
  combatantAt(state, ally).extraVezRound = state.round;
  state.queue.splice(1, 0, {
    side: ally.side,
    position: ally.position,
    teamIndex: state[ally.side].activeIndices[ally.position]!,
    extra: true,
  });
  events.push({ type: 'extra_vez', side: ally.side, position: ally.position });
}
