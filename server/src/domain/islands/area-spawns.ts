import type { Random } from '../battle/types.js';
import {
  type HerdRange,
  placeGroups,
  SOLO_HERD,
} from '../exploration/herds.js';
import { type HexCoord, hexKey } from '../exploration/hex.js';
import {
  DEFAULT_SPAWN_CONFIG,
  type SpawnConfig,
} from '../exploration/spawn-config.js';
import { bornIn, type MapSpawn, pickWeighted } from '../exploration/spawns.js';
import type { TypeBlocks } from './blocked-hexes.js';
import {
  blockedKeys,
  type DraftAreaSpecies,
  type IslandDraft,
} from './island-draft.js';

export interface SpawnArea {
  tiles: HexCoord[];
  spawnCount: number;
  species: DraftAreaSpecies[];
}

export function spawnAreas(
  draft: Pick<IslandDraft, 'tiles' | 'actions' | 'props' | 'walls' | 'areas'>,
  typeBlocks: TypeBlocks,
): SpawnArea[] {
  const blocked = blockedKeys(draft, typeBlocks);
  const built = new Set([
    ...draft.actions.flatMap(({ tiles }) => tiles.map(hexKey)),
    ...blocked,
  ]);
  return [...draft.areas]
    .sort((a, b) => a.key - b.key)
    .map(({ key, spawnCount, species }) => ({
      tiles: draft.tiles
        .filter((tile) => tile.area === key && !built.has(hexKey(tile)))
        .map(({ q, r }) => ({ q, r })),
      spawnCount,
      species,
    }));
}

/** Cada área só com os Ecobeasts da lista dela que nascem na parte do dia. */
export function areasBornIn(
  areas: readonly SpawnArea[],
  born: ReadonlySet<number>,
): SpawnArea[] {
  return areas.map((area) => ({
    ...area,
    species: bornIn(area.species, born),
  }));
}

/**
 * Cada área sorteia grupos até o `spawnCount` dela (wild-herds/02 RF-07); o
 * afastamento entre grupos vale também entre áreas.
 */
export function rollAreaSpawns(
  areas: SpawnArea[],
  herds: ReadonlyMap<number, HerdRange>,
  start: HexCoord,
  random: Random,
  config: Pick<
    SpawnConfig,
    'groupSpacing' | 'startClearRadius'
  > = DEFAULT_SPAWN_CONFIG,
): MapSpawn[] {
  const spawns: MapSpawn[] = [];
  const taken = new Set<string>();
  for (const { tiles, spawnCount, species } of areas) {
    if (tiles.length === 0 || species.length === 0) continue;
    const groups = placeGroups(
      () => ({
        tiles,
        pick: () => {
          const one = pickWeighted(species, random);
          return { item: one, herd: herds.get(one.speciesId) ?? SOLO_HERD };
        },
      }),
      spawnCount,
      start,
      taken,
      random,
      config,
    );
    for (const { item, tiles: members } of groups) {
      const { speciesId, minLevel, maxLevel } = item;
      for (const { q, r } of members) {
        const level =
          minLevel + Math.floor(random() * (maxLevel - minLevel + 1));
        spawns.push({ id: spawns.length + 1, speciesId, level, q, r });
      }
    }
  }
  return spawns;
}
