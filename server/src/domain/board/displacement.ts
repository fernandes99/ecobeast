import { combatantAt, rollChance } from '../battle/field.js';
import { faintIfDown } from '../battle/status.js';
import { breakShield, loseHp, shieldFields } from '../battle/shield.js';
import type {
  BattleSkill,
  BattleSkillEffect,
  Combatant,
  Spot,
} from '../battle/types.js';
import {
  type HexCoord,
  hexDistance,
  hexNeighbors,
} from '../exploration/hex.js';
import { cellOf, hasCell, isBlocked, spotAt } from './board.js';
import type { BoardContext, BoardState } from './types.js';

export const PUSH_EFFECT = 'push';
export const PULL_EFFECT = 'pull';

/** O Empurrar ou o Puxar da Técnica (creature-roles/05), ou nulo. */
export function displacementOf(skill: BattleSkill): BattleSkillEffect | null {
  return (
    skill.effects.find(
      (effect) =>
        effect.effectSlug === PUSH_EFFECT || effect.effectSlug === PULL_EFFECT,
    ) ?? null
  );
}

function columnOf(cell: HexCoord): number {
  return cell.q + Math.floor(cell.r / 2);
}

/** O próximo hexágono do RF-07, ou nulo quando o puxado já é vizinho de quem puxa. */
export function nextCell(
  state: BoardState,
  origin: HexCoord,
  current: HexCoord,
  pull: boolean,
): HexCoord | null {
  const distance = hexDistance(origin, current);
  if (distance === 0 || (pull && distance <= 1)) return null;
  const dq = current.q - origin.q;
  const dr = current.r - origin.r;
  const sign = pull ? -1 : 1;
  if (dq === 0 || dr === 0 || dq + dr === 0) {
    return {
      q: current.q + (sign * dq) / distance,
      r: current.r + (sign * dr) / distance,
    };
  }
  const wanted = distance + sign;
  const candidates = hexNeighbors(current).filter(
    (cell) => hexDistance(origin, cell) === wanted,
  );
  candidates.sort(
    (a, b) =>
      Number(hasCell(state, b)) - Number(hasCell(state, a)) ||
      a.r - b.r ||
      columnOf(a) - columnOf(b),
  );
  return candidates[0] ?? null;
}

export interface DisplacementPath {
  path: HexCoord[];
  /** Fora do tabuleiro (`edge`), o Ecobeast em que bateu, ou nulo sem batida. */
  blocker: 'edge' | Spot | null;
}

/** O caminho de quem está em `start` e o que o fez parar, sem mudar nada. */
export function displacementPath(
  state: BoardState,
  origin: HexCoord,
  start: HexCoord,
  distance: number,
  pull: boolean,
): DisplacementPath {
  const path: HexCoord[] = [];
  let current = start;
  for (let step = 0; step < distance; step++) {
    const next = nextCell(state, origin, current, pull);
    if (next === null) break;
    if (!hasCell(state, next) || isBlocked(state, next))
      return { path, blocker: 'edge' };
    const occupant = spotAt(state, next);
    if (occupant !== null) return { path, blocker: occupant };
    path.push(next);
    current = next;
  }
  return { path, blocker: null };
}

/** Move o atingido e aplica a batida (RF-05 a RF-09); devolve quem caiu na batida. */
export function displace(
  context: BoardContext,
  author: Spot,
  struck: Spot,
  effect: BattleSkillEffect,
): Spot[] {
  const { state, events, random } = context;
  const target = combatantAt(state, struck);
  if (target.currentHp <= 0) return [];
  if (!rollChance(effect.chance / 100, random)) return [];
  if (struck.side !== author.side && target.held?.immovable) {
    events.push({ type: 'held_firm', ...struck, item_id: target.heldItemId! });
    return [];
  }
  const pull = effect.effectSlug === PULL_EFFECT;
  const from = cellOf(state, struck)!;
  const { path, blocker } = displacementPath(
    state,
    cellOf(state, author)!,
    from,
    effect.value ?? 1,
    pull,
  );
  if (path.length > 0) {
    state.cells[struck.side][struck.position] = path.at(-1)!;
    events.push({
      type: 'displaced',
      ...struck,
      from,
      to: path.at(-1)!,
      path,
      pull,
    });
  }
  if (blocker === null) return [];

  const percent = effect.percent ?? 0;
  const against = blocker === 'edge' ? null : blocker;
  const bump = bumpDamage(target, percent);
  events.push({
    type: 'collided',
    ...struck,
    amount: bump.amount,
    hp: target.currentHp,
    against,
    ...shieldFields(target, bump.absorbed),
  });
  breakShield(events, struck, target, bump.absorbed);
  const hurt = [struck];
  if (against) {
    const other = combatantAt(state, against);
    if (other.isProtected) {
      events.push({ type: 'blocked', ...against });
    } else {
      const loss = bumpDamage(other, percent);
      events.push({
        type: 'collision_damage',
        ...against,
        amount: loss.amount,
        hp: other.currentHp,
        ...shieldFields(other, loss.absorbed),
      });
      breakShield(events, against, other, loss.absorbed);
      hurt.push(against);
    }
  }
  const fallen = hurt.filter(
    (spot) => combatantAt(state, spot).currentHp === 0,
  );
  for (const spot of hurt) faintIfDown(context, spot);
  return fallen;
}

function bumpDamage(creature: Combatant, percent: number) {
  return loseHp(
    creature,
    Math.max(1, Math.floor((creature.stats.hp * percent) / 100)),
  );
}
