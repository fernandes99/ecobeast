import type { BattleCatalog, BattleSkill, Spot } from '../battle/types.js';
import {
  hexDistance,
  hexNeighbors,
  type HexCoord,
} from '../exploration/hex.js';
import { areaOf } from './areas.js';
import { cellOf, isFree, spotAt, standingOnBoard } from './board.js';
import type { BoardState } from './types.js';

/** O Obstáculo (creature-roles/09): uma marca que bloqueia o andar e a linha. */
export const OBSTACLE_ON_CREATURE =
  'Não dá para pôr um obstáculo em cima de um Ecobeast.';

export function blocksGround(
  catalog: BattleCatalog,
  groundEffectId: number | null,
): boolean {
  return (
    groundEffectId !== null &&
    catalog.groundEffects.get(groundEffectId)?.blocks === true
  );
}

export function isObstacle(
  skill: BattleSkill,
  catalog: BattleCatalog,
): boolean {
  return (
    skill.groundTurns !== null && blocksGround(catalog, skill.groundEffectId)
  );
}

/** Os hexágonos da área onde o obstáculo nasce: os sem Ecobeast. */
export function obstacleCells(
  state: BoardState,
  cells: HexCoord[],
): HexCoord[] {
  return cells.filter((cell) => spotAt(state, cell) === null);
}

export function obstacleRefusal(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
  aim: HexCoord | undefined,
  catalog: BattleCatalog,
): string | null {
  if (!aim || !isObstacle(skill, catalog)) return null;
  const area = areaOf(state, spot, from, skill, aim);
  if ('error' in area) return null;
  return obstacleCells(state, area.trail ?? area.cells).length === 0
    ? OBSTACLE_ON_CREATURE
    : null;
}

/**
 * A IA (RF-10): com um inimigo a 2 ou 3, o hexágono livre ao lado dele, ao alcance,
 * mais perto dos aliados de quem usa (contando com ele, em `from`).
 */
export function obstacleAim(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
): HexCoord | null {
  const allies = standingOnBoard(state, spot.side).map((ally) =>
    ally.position === spot.position ? from : cellOf(state, ally)!,
  );
  const toAllies = (cell: HexCoord) =>
    Math.min(...allies.map((ally) => hexDistance(cell, ally)));
  const foes = standingOnBoard(
    state,
    spot.side === 'player' ? 'enemy' : 'player',
  )
    .map((foe) => cellOf(state, foe)!)
    .filter((cell) => [2, 3].includes(hexDistance(from, cell)))
    .sort((a, b) => hexDistance(from, a) - hexDistance(from, b));
  for (const foe of foes) {
    const aims = hexNeighbors(foe)
      .filter((cell) => {
        const distance = hexDistance(from, cell);
        if (distance < 1 || distance > skill.range || !isFree(state, cell)) {
          return false;
        }
        const area = areaOf(state, spot, from, skill, cell);
        return (
          !('error' in area) &&
          obstacleCells(state, area.trail ?? area.cells).length > 0
        );
      })
      .sort((a, b) => toAllies(a) - toAllies(b));
    if (aims[0]) return aims[0];
  }
  return null;
}
