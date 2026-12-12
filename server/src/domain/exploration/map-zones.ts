import { DEFAULT_MAP_CONFIG, type MapConfig } from './map-config.js';
import { hexKey, hexNeighbors, type HexCoord } from './hex.js';
import {
  isSnowcap,
  isWater,
  type Biome,
  type ClimateSlug,
  type MapTile,
} from './map-generator.js';
import { createNoise } from './noise.js';
import { seededRandom } from './seeded-random.js';

/** Uma linha de `biome_zones` (biome-zones/01). A Comum tem o slug do bioma. */
export interface MapZone {
  slug: string;
  biome: Biome;
  share: number;
  sortOrder: number;
}

/** As zonas vêm de um sorteio à parte, para o terreno da seed não mudar. */
const ZONE_SALT = 0x20ae5;
const ZONE_SCALE = 2;
const ROW_HEIGHT = Math.sqrt(3) / 2;

/** A água doce (os lagos e os rios) fica toda na zona Lago, sem algas (sea-life/07). */
const LAKE_ZONES: Partial<Record<Biome, string>> = {
  wshallow: 'wshallow_lake',
  wdeep: 'wdeep_lake',
};
/** O lago da Geleira fica no Lago gelado, com as placas de gelo (glacier/04). */
const ICE_LAKE_ZONES: Partial<Record<Biome, string>> = {
  wshallow: 'wshallow_ice_lake',
  wdeep: 'wdeep_ice_lake',
};
/**
 * As zonas de lixo não são faixas: são uma mancha no mar, quase toda na Água
 * profunda e encostada na rasa, e, bem raramente, uma pequena num lago ou num rio
 * (sea-life/06 e 07). A revisar.
 */
const PATCH_ZONES: Partial<Record<Biome, string>> = {
  wshallow: 'wshallow_trash',
  wdeep: 'wdeep_trash',
};
/** O miolo da Montanha, pela altura e pelo clima, e não por faixa (more-zones/01). */
export const SNOWCAP_ZONE = 'mountain_snowcap';
/**
 * O Brejo não é faixa: os hexágonos de Planície a até `MARSH_REACH` de um lago ou de
 * um rio de ruído mais baixo, até `MARSH_SHARE` deles (more-zones/04). A revisar.
 */
export const MARSH_ZONE = 'temperate_marsh';
const MARSH_REACH = 2;
const MARSH_SHARE = 0.5;
/** Os recifes ficam fora das faixas de um mapa de clima Frio (more-zones/04). */
const WARM_ONLY_ZONES: ReadonlySet<string> = new Set([
  'wshallow_reef',
  'wdeep_reef',
]);
/**
 * O Naufrágio não é faixa: com a chance `WRECK_CHANCE` por mapa, uma mancha de 3 a 5
 * hexágonos de Praia em volta de um encostado no mar (more-zones/05). A revisar.
 */
export const WRECK_ZONE = 'beach_wreck';
export const WRECK_CHANCE = 0.3;
const WRECK_SALT = 0x3e7c1;
const WRECK_MIN_TILES = 3;
const WRECK_MAX_TILES = 5;
/** Os Nenúfares, só nos lagos: até `LILY_SHARE` da Água rasa de cada um (more-zones/06). A revisar. */
export const LILY_ZONE = 'wshallow_lilies';
const LILY_SHARE = 0.4;
const PATCH_SALT = 0x7a54;
const SEA_PATCH_TILES = 10;
/** A chance de o próximo hexágono da mancha do mar ser de Água profunda, quando há. */
const SEA_PATCH_DEEP = 0.8;
/** A chance, por mapa, de uma mancha pequena num lago ou num rio. */
const LAKE_PATCH_CHANCE = 0.08;
const LAKE_PATCH_TILES = 3;

/**
 * Põe `zone` nos hexágonos fora da Comum: os de cada bioma, ordenados por um
 * ruído próprio, viram faixas na ordem das zonas, do tamanho do `share` de cada uma.
 * A água de `inland` (os lagos e os rios do gerador) fica no Lago, e o lixo vem em
 * manchas.
 */
export function assignZones(
  tiles: readonly MapTile[],
  seed: number,
  zones: readonly MapZone[],
  config: MapConfig = DEFAULT_MAP_CONFIG,
  inland: readonly (readonly HexCoord[])[] = [],
  iceLake: readonly HexCoord[] = [],
  climate: ClimateSlug = 'temperate',
  lakes: readonly (readonly HexCoord[])[] = [],
): MapTile[] {
  const noise = createNoise(seededRandom(seed ^ ZONE_SALT));
  const scale = config.noiseScale * ZONE_SCALE;
  const value = ({ q, r }: MapTile): number =>
    noise((q + r / 2) * scale, r * ROW_HEIGHT * scale);
  const known = new Set(zones.map(({ slug }) => slug));
  const iceKeys = new Set(iceLake.map(hexKey));
  const freshKeys = new Set([...inland.flat().map(hexKey), ...iceKeys]);
  const isLake = (tile: MapTile): boolean =>
    isWater(tile.biome) && freshKeys.has(hexKey(tile));
  const isPeak = (tile: MapTile): boolean =>
    known.has(SNOWCAP_ZONE) &&
    tile.biome === 'mountain' &&
    isSnowcap(tile.height, climate);
  const zoneOf = new Map<MapTile, string>();
  for (const tile of tiles.filter(isPeak)) zoneOf.set(tile, SNOWCAP_ZONE);
  if (known.has(MARSH_ZONE)) {
    for (const tile of marshTiles(tiles, inland, value)) {
      zoneOf.set(tile, MARSH_ZONE);
    }
  }
  for (const biome of new Set(tiles.map((tile) => tile.biome))) {
    const bands = zones
      .filter(
        (zone) =>
          zone.biome === biome &&
          zone.share > 0 &&
          !(climate === 'cold' && WARM_ONLY_ZONES.has(zone.slug)) &&
          zone.slug !== PATCH_ZONES[zone.biome] &&
          zone.slug !== LAKE_ZONES[zone.biome],
      )
      .sort(
        (a, b) => a.sortOrder - b.sortOrder || a.slug.localeCompare(b.slug),
      );
    const total = bands.reduce((sum, { share }) => sum + share, 0);
    if (total === 0) continue;
    const ranked = tiles
      .filter(
        (tile) => tile.biome === biome && !isLake(tile) && !zoneOf.has(tile),
      )
      .map((tile) => ({ tile, value: value(tile) }))
      .sort(
        (a, b) =>
          a.value - b.value || a.tile.q - b.tile.q || a.tile.r - b.tile.r,
      );
    let start = 0;
    let shares = 0;
    for (const band of bands) {
      shares += band.share;
      const end = Math.round((shares * ranked.length) / total);
      for (const { tile } of ranked.slice(start, end)) {
        if (band.slug !== biome) zoneOf.set(tile, band.slug);
      }
      start = end;
    }
  }
  for (const tile of tiles.filter(isLake)) {
    const slug = (iceKeys.has(hexKey(tile)) ? ICE_LAKE_ZONES : LAKE_ZONES)[
      tile.biome
    ];
    if (slug !== undefined && known.has(slug)) zoneOf.set(tile, slug);
  }
  if (known.has(LILY_ZONE)) {
    for (const tile of lilyTiles(tiles, lakes, iceKeys, value)) {
      zoneOf.set(tile, LILY_ZONE);
    }
  }
  placePatches(tiles, seed, known, isLake, inland, zoneOf);
  if (known.has(WRECK_ZONE)) {
    for (const tile of wreckTiles(tiles, seed, isLake)) {
      zoneOf.set(tile, WRECK_ZONE);
    }
  }
  return tiles.map((tile) => {
    const zone = zoneOf.get(tile);
    return zone === undefined ? { ...tile } : { ...tile, zone };
  });
}

function lilyTiles(
  tiles: readonly MapTile[],
  lakes: readonly (readonly HexCoord[])[],
  iceKeys: ReadonlySet<string>,
  value: (tile: MapTile) => number,
): MapTile[] {
  const byKey = new Map(tiles.map((tile) => [hexKey(tile), tile]));
  return lakes.flatMap((lake) => {
    const shallow = lake
      .map((coord) => byKey.get(hexKey(coord)))
      .filter(
        (tile): tile is MapTile =>
          tile !== undefined &&
          tile.biome === 'wshallow' &&
          !iceKeys.has(hexKey(tile)),
      )
      .map((tile) => ({ tile, value: value(tile) }))
      .sort(
        (a, b) =>
          a.value - b.value || a.tile.q - b.tile.q || a.tile.r - b.tile.r,
      );
    return shallow
      .slice(0, Math.floor(shallow.length * LILY_SHARE))
      .map(({ tile }) => tile);
  });
}

function marshTiles(
  tiles: readonly MapTile[],
  inland: readonly (readonly HexCoord[])[],
  value: (tile: MapTile) => number,
): MapTile[] {
  const byKey = new Map(tiles.map((tile) => [hexKey(tile), tile]));
  let ring = inland.flat().filter((coord) => {
    const tile = byKey.get(hexKey(coord));
    return tile !== undefined && isWater(tile.biome);
  });
  const near = new Set(ring.map(hexKey));
  for (let step = 0; step < MARSH_REACH; step++) {
    const next = new Map<string, HexCoord>();
    for (const coord of ring.flatMap(hexNeighbors)) {
      const key = hexKey(coord);
      if (!near.has(key)) next.set(key, coord);
    }
    for (const key of next.keys()) near.add(key);
    ring = [...next.values()];
  }
  const candidates = tiles
    .filter((tile) => tile.biome === 'temperate' && near.has(hexKey(tile)))
    .map((tile) => ({ tile, value: value(tile) }))
    .sort(
      (a, b) => a.value - b.value || a.tile.q - b.tile.q || a.tile.r - b.tile.r,
    );
  return candidates
    .slice(0, Math.floor(candidates.length * MARSH_SHARE))
    .map(({ tile }) => tile);
}

function wreckTiles(
  tiles: readonly MapTile[],
  seed: number,
  isLake: (tile: MapTile) => boolean,
): MapTile[] {
  const random = seededRandom(seed ^ WRECK_SALT);
  if (random() >= WRECK_CHANCE) return [];
  const byKey = new Map(tiles.map((tile) => [hexKey(tile), tile]));
  const around = (tile: MapTile): MapTile[] =>
    hexNeighbors(tile)
      .map((coord) => byKey.get(hexKey(coord)))
      .filter((other): other is MapTile => other !== undefined);
  const shore = tiles.filter(
    (tile) =>
      tile.biome === 'beach' &&
      around(tile).some((other) => isWater(other.biome) && !isLake(other)),
  );
  if (shore.length === 0) return [];
  const size =
    WRECK_MIN_TILES +
    Math.floor(random() * (WRECK_MAX_TILES - WRECK_MIN_TILES + 1));
  const patch = [shore[Math.floor(random() * shore.length)]!];
  const taken = new Set(patch);
  while (patch.length < size) {
    const frontier = patch
      .flatMap(around)
      .filter((other) => other.biome === 'beach' && !taken.has(other));
    if (frontier.length === 0) break;
    const next = frontier[Math.floor(random() * frontier.length)]!;
    taken.add(next);
    patch.push(next);
  }
  return patch.length >= WRECK_MIN_TILES ? patch : [];
}

function placePatches(
  tiles: readonly MapTile[],
  seed: number,
  known: ReadonlySet<string>,
  isLake: (tile: MapTile) => boolean,
  inland: readonly (readonly HexCoord[])[],
  zoneOf: Map<MapTile, string>,
): void {
  const patchOf = (tile: MapTile): string | undefined => {
    const slug = PATCH_ZONES[tile.biome];
    return slug !== undefined && known.has(slug) ? slug : undefined;
  };
  if (!tiles.some((tile) => patchOf(tile) !== undefined)) return;
  const random = seededRandom(seed ^ PATCH_SALT);
  const byKey = new Map(tiles.map((tile) => [hexKey(tile), tile]));
  const wetNeighbors = (tile: MapTile): MapTile[] =>
    hexNeighbors(tile)
      .map((coord) => byKey.get(hexKey(coord)))
      .filter(
        (other): other is MapTile =>
          other !== undefined && isWater(other.biome),
      );
  const pick = <T>(list: readonly T[]): T =>
    list[Math.floor(random() * list.length)];
  const grow = (
    center: MapTile,
    size: number,
    within: (tile: MapTile) => boolean,
    deep: number,
  ): MapTile[] => {
    const patch = [center];
    const taken = new Set([center]);
    while (patch.length < size) {
      const frontier = patch
        .flatMap(wetNeighbors)
        .filter((other) => within(other) && !taken.has(other));
      if (frontier.length === 0) break;
      const deepOnes = frontier.filter((other) => other.biome === 'wdeep');
      const next =
        deepOnes.length > 0 && random() < deep
          ? pick(deepOnes)
          : pick(frontier);
      taken.add(next);
      patch.push(next);
    }
    return patch;
  };
  const mark = (patch: readonly MapTile[]): void => {
    for (const tile of patch) {
      const slug = patchOf(tile);
      if (slug !== undefined) zoneOf.set(tile, slug);
    }
  };

  const sea = tiles.filter((tile) => isWater(tile.biome) && !isLake(tile));
  const coast = sea.filter(
    (tile) =>
      tile.biome === 'wdeep' &&
      wetNeighbors(tile).some(
        (other) => other.biome === 'wshallow' && !isLake(other),
      ),
  );
  const seaDeep = sea.filter((tile) => tile.biome === 'wdeep');
  const centers = coast.length > 0 ? coast : seaDeep.length > 0 ? seaDeep : sea;
  if (centers.length > 0) {
    const inSea = (tile: MapTile): boolean => !isLake(tile);
    mark(grow(pick(centers), SEA_PATCH_TILES, inSea, SEA_PATCH_DEEP));
  }

  const bodies = inland
    .map((body) =>
      body
        .map((coord) => byKey.get(hexKey(coord)))
        .filter(
          (tile): tile is MapTile => tile !== undefined && isWater(tile.biome),
        ),
    )
    .filter((water) => water.length > 0);
  if (bodies.length === 0 || random() >= LAKE_PATCH_CHANCE) return;
  const water = pick(bodies);
  const inBody = new Set(water);
  mark(grow(pick(water), LAKE_PATCH_TILES, (tile) => inBody.has(tile), 0));
}
