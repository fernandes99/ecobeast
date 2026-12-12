import { flatCenter, gridCoord } from '../islands/hex-pixels.js';
import { type HexCoord, hexDistance, hexKey, hexNeighbors } from './hex.js';
import { isWater, type MapTile } from './map-generator.js';
import {
  bridgeLinks,
  fits,
  type GeneratedProp,
  reachable,
  type RockKind,
  type RockTile,
  rockAt,
  rockHexes,
  staysConnected,
} from './map-rocks.js';
import { WRECK_ZONE } from './map-zones.js';
import { seededRandom } from './seeded-random.js';

/** O casco do Naufrágio, com as linhas do pé da migration zone_landmarks (more-zones/05). */
export const WRECK_HULL_TYPE = 237;
const HULLS: RockKind[] = [
  {
    propTypeId: WRECK_HULL_TYPE,
    variants: [1],
    points: [-78, -20, -66, -8, 44, -18, 56, -30, 44, -38, -62, -30],
  },
  {
    propTypeId: WRECK_HULL_TYPE,
    variants: [2],
    points: [-70, -22, -60, -10, 4, -22, 14, -32, 2, -42, -58, -32],
  },
];
/** A toca grande e o montículo grande das Tocas, com as linhas da mesma migration. */
export const BIG_BURROW_TYPES = [238, 239];
const BIG_BURROWS: RockKind[] = [
  {
    propTypeId: 238,
    variants: [1],
    points: [-30, -22, -15, -6, 15, -6, 30, -22, 15, -38, -15, -38],
  },
  {
    propTypeId: 239,
    variants: [1],
    points: [-38, -20, -19, -6, 19, -6, 38, -20, 19, -34, -19, -34],
  },
];
const SEA_COLUMN = [-30, -20, -15, -8, 15, -8, 30, -20, 15, -32, -15, -32];
const ARCH_LEFT = [-55, -22, -48, -14, -34, -14, -27, -22, -34, -30, -48, -30];
const ARCH_RIGHT = [29, -22, 36, -14, 50, -14, 57, -22, 50, -30, 36, -30];
/** As pedras gigantes do mar, com as linhas da migration sea_landmarks; no arco, só as pernas. */
const SEA_ROCKS: RockKind[] = [
  { propTypeId: 240, variants: [1, 2], points: SEA_COLUMN },
  {
    propTypeId: 241,
    variants: [1],
    points: [...ARCH_LEFT, ...ARCH_RIGHT],
    lines: [ARCH_LEFT, ARCH_RIGHT],
  },
  {
    propTypeId: 242,
    variants: [1],
    points: [-52, -30, -26, -16, 26, -16, 52, -30, 26, -44, -26, -44],
  },
];
export const SEA_ROCK_TYPES = SEA_ROCKS.map(({ propTypeId }) => propTypeId);
export const SEA_ROCKS_ZONE = 'wdeep_rocks';
/** A chance de um hexágono do Rochedo da Água profunda ganhar uma pedra gigante. A revisar. */
export const SEA_ROCK_CHANCE = 0.4;
const SEA_ROCKS_SALT = 0x5e4c0;
/** De quantos em quantos pixels se olha a linha de uma ponte. */
const BRIDGE_STEP = 8;
export const BURROWS_ZONE = 'hill_burrows';
/** A chance de um hexágono das Tocas ganhar uma toca grande. A revisar. */
export const BURROW_CHANCE = 0.2;
const ZONE_PROPS_SALT = 0x2b07e;
/** Com o mar mais perto do que isto do meio, em pixels, o lado do casco é sorteado. */
const SIDE_MARGIN = 8;

type ZoneTile = RockTile & MapTile;

export interface ZonePropsMap {
  start: HexCoord;
  bridges: readonly { points: readonly number[] }[];
  props: readonly GeneratedProp[];
}

/**
 * As peças das zonas, que se somam às do gerador (more-zones/05): o casco no
 * Naufrágio, com a popa virada para o mar, e as tocas grandes nas Tocas, pelas
 * regras das pedras gigantes. `fresh` é a água dos lagos e dos rios.
 */
export function placeZoneProps(
  tiles: readonly MapTile[],
  seed: number,
  map: ZonePropsMap,
  fresh: readonly HexCoord[] = [],
): GeneratedProp[] {
  const random = seededRandom(seed ^ ZONE_PROPS_SALT);
  const byKey = new Map<string, ZoneTile>(
    tiles.map((tile) => [hexKey(tile), { ...tile, shape: '' }]),
  );
  const links = bridgeLinks(map.bridges);
  const startKey = hexKey(map.start);
  const blocked = new Set(map.props.flatMap((prop) => [...rockHexes(prop)]));
  const reach = reachable(byKey, links, startKey, blocked);
  const freshKeys = new Set(fresh.map(hexKey));
  const isSea = (tile: MapTile): boolean =>
    isWater(tile.biome) && !freshKeys.has(hexKey(tile));
  const overBridge = bridgeHexes(map.bridges);
  const free = (tile: MapTile): boolean => !overBridge.has(hexKey(tile));
  const props: GeneratedProp[] = [];
  const tryPlace = (
    prop: GeneratedProp,
    allowed: (tile: ZoneTile) => boolean,
  ): boolean => {
    const hexes = rockHexes(prop);
    if (!fits(hexes, byKey, blocked, startKey, allowed)) return false;
    if (!staysConnected(hexes, byKey, links, blocked, reach)) return false;
    for (const key of hexes) blocked.add(key);
    props.push(prop);
    return true;
  };

  const sea = tiles.filter(isSea);
  const wreck = tiles.filter((tile) => tile.zone === WRECK_ZONE);
  if (wreck.length > 0 && sea.length > 0) {
    const order = wreck
      .map((tile) => ({
        tile,
        near: Math.min(...sea.map((other) => hexDistance(tile, other))),
        roll: random(),
      }))
      .sort((a, b) => a.near - b.near || a.roll - b.roll);
    const first = Math.floor(random() * HULLS.length);
    const kinds = [HULLS[first]!, HULLS[1 - first]!];
    const hullFits = (tile: ZoneTile): boolean =>
      free(tile) && (tile.biome === 'beach' || isSea(tile));
    placing: for (const { tile, near } of order) {
      const coast = sea.filter((other) => hexDistance(tile, other) === near);
      const mirrored = seaToTheRight(tile, coast, random);
      for (const kind of kinds) {
        if (
          tryPlace(rockAt(tile, kind, kind.variants[0]!, mirrored), hullFits)
        ) {
          break placing;
        }
      }
    }
  }

  const burrowFits = (tile: ZoneTile): boolean =>
    free(tile) && tile.zone === BURROWS_ZONE;
  const burrows = tiles
    .filter((tile) => tile.zone === BURROWS_ZONE)
    .map((tile) => ({ tile, roll: random() }))
    .sort((a, b) => a.roll - b.roll);
  for (const { tile } of burrows) {
    if (random() >= BURROW_CHANCE) continue;
    const kind = BIG_BURROWS[Math.floor(random() * BIG_BURROWS.length)]!;
    tryPlace(rockAt(tile, kind, 1, random() < 0.5), burrowFits);
  }

  const rockRandom = seededRandom(seed ^ SEA_ROCKS_SALT);
  const rockFits = (tile: ZoneTile): boolean =>
    tile.zone === SEA_ROCKS_ZONE &&
    free(tile) &&
    hexNeighbors(tile).every((next) => !overBridge.has(hexKey(next)));
  const rocks = tiles
    .filter((tile) => tile.zone === SEA_ROCKS_ZONE)
    .map((tile) => ({ tile, roll: rockRandom() }))
    .sort((a, b) => a.roll - b.roll);
  for (const { tile } of rocks) {
    if (rockRandom() >= SEA_ROCK_CHANCE) continue;
    const kind = SEA_ROCKS[Math.floor(rockRandom() * SEA_ROCKS.length)]!;
    const variant =
      kind.variants[Math.floor(rockRandom() * kind.variants.length)]!;
    tryPlace(rockAt(tile, kind, variant, rockRandom() < 0.5), rockFits);
  }
  return props;
}

/** Os hexágonos por onde passa cada ponte, com as duas pontas. */
function bridgeHexes(
  bridges: readonly { points: readonly number[] }[],
): Set<string> {
  const origin = flatCenter({ q: 0, r: 0 });
  const keys = new Set<string>();
  for (const { points } of bridges) {
    const [x1, y1, x2, y2] = points as [number, number, number, number];
    const steps = Math.max(
      1,
      Math.ceil(Math.hypot(x2 - x1, y2 - y1) / BRIDGE_STEP),
    );
    for (let step = 0; step <= steps; step++) {
      const t = step / steps;
      keys.add(
        hexKey(
          gridCoord({
            x: origin.x + x1 + (x2 - x1) * t,
            y: origin.y + y1 + (y2 - y1) * t,
          }),
        ),
      );
    }
  }
  return keys;
}

/** A popa fica do lado do mar: espelhado com o mar à direita, sorteado em cima ou embaixo. */
function seaToTheRight(
  tile: HexCoord,
  coast: readonly HexCoord[],
  random: () => number,
): boolean {
  const center = flatCenter(tile);
  const side = coast.reduce(
    (sum, other) => sum + flatCenter(other).x - center.x,
    0,
  );
  if (Math.abs(side) <= SIDE_MARGIN) return random() < 0.5;
  return side > 0;
}
