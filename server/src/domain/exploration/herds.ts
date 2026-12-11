import type { Random } from '../battle/types.js';
import { type HexCoord, hexDistance, hexKey, hexNeighbors } from './hex.js';
import type { SpawnConfig } from './spawn-config.js';

/** Depois de tantos sorteios seguidos sem pôr um grupo, o mapa não tem mais espaço. */
const MAX_FAILED_ROLLS = 50;

export interface HerdRange {
  min: number;
  max: number;
}

/** Sem bando no catálogo, o selvagem nasce sozinho. */
export const SOLO_HERD: HerdRange = { min: 1, max: 1 };

export interface GroupPick<T> {
  item: T;
  herd: HerdRange;
}

/** Um sorteio de grupo: os hexágonos onde ele pode ficar e a escolha da espécie. */
export interface GroupRoll<T> {
  tiles: readonly HexCoord[];
  pick: () => GroupPick<T>;
}

export interface PlacedGroup<T> {
  item: T;
  tiles: HexCoord[];
}

/** O bando da espécie, com o teto da raridade (wild-herds/01 RF-05). */
export function herdRange(
  herdMin: number,
  herdMax: number,
  maxHerd: number,
): HerdRange {
  const max = Math.max(1, Math.min(herdMax, maxHerd));
  return { min: Math.max(1, Math.min(herdMin, max)), max };
}

function hexesWithin(center: HexCoord, radius: number): HexCoord[] {
  const hexes: HexCoord[] = [];
  for (let dq = -radius; dq <= radius; dq++) {
    const from = Math.max(-radius, -dq - radius);
    const to = Math.min(radius, -dq + radius);
    for (let dr = from; dr <= to; dr++) {
      hexes.push({ q: center.q + dq, r: center.r + dr });
    }
  }
  return hexes;
}

/**
 * Põe grupos até somar `target` selvagens (wild-herds/02). `taken` guarda os
 * hexágonos perto de grupos já postos e pode ser compartilhado entre chamadas.
 */
export function placeGroups<T>(
  roll: () => GroupRoll<T> | null,
  target: number,
  start: HexCoord,
  taken: Set<string>,
  random: Random,
  config: Pick<SpawnConfig, 'groupSpacing' | 'startClearRadius'>,
): PlacedGroup<T>[] {
  const keysOf = new Map<readonly HexCoord[], Set<string>>();
  const free = (tile: HexCoord): boolean =>
    hexDistance(tile, start) > config.startClearRadius &&
    !taken.has(hexKey(tile));
  const groups: PlacedGroup<T>[] = [];
  let placed = 0;
  let failed = 0;
  while (placed < target && failed < MAX_FAILED_ROLLS) {
    const next = roll();
    if (!next || next.tiles.length === 0) break;
    const anchor = next.tiles[Math.floor(random() * next.tiles.length)]!;
    if (!free(anchor)) {
      failed++;
      continue;
    }
    const { item, herd } = next.pick();
    const rolled = herd.min + Math.floor(random() * (herd.max - herd.min + 1));
    const size = Math.min(rolled, target - placed);
    let keys = keysOf.get(next.tiles);
    if (!keys) {
      keys = new Set(next.tiles.map(hexKey));
      keysOf.set(next.tiles, keys);
    }
    const members = [anchor];
    const inGroup = new Set([hexKey(anchor)]);
    for (
      let index = 0;
      index < members.length && members.length < size;
      index++
    ) {
      for (const neighbor of hexNeighbors(members[index]!)) {
        const key = hexKey(neighbor);
        if (members.length >= size) break;
        if (inGroup.has(key) || !keys.has(key) || !free(neighbor)) continue;
        inGroup.add(key);
        members.push(neighbor);
      }
    }
    if (config.groupSpacing > 0) {
      for (const member of members) {
        for (const near of hexesWithin(member, config.groupSpacing - 1)) {
          taken.add(hexKey(near));
        }
      }
    }
    groups.push({ item, tiles: members });
    placed += members.length;
    failed = 0;
  }
  return groups;
}
