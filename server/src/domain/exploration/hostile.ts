import { type HexCoord, hexDistance } from './hex.js';
import type { MapSpawn } from './spawns.js';

/** Até onde o hostil persegue a partir do hexágono de casa (hostile-creatures/01). */
export const HOSTILE_LEASH = 6;
/** A coleira mais o hexágono vizinho de onde ele encosta no Domador. */
export const HOSTILE_REACH = HOSTILE_LEASH + 1;

export function markHostile(
  spawns: MapSpawn[],
  hostileIds: ReadonlySet<number>,
): MapSpawn[] {
  return spawns.map((spawn) => ({
    ...spawn,
    hostile: hostileIds.has(spawn.speciesId),
  }));
}

export function canReachHostile(home: HexCoord, position: HexCoord): boolean {
  return hexDistance(home, position) <= HOSTILE_REACH;
}
