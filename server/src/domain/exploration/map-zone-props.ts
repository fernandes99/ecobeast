import { flatCenter } from '../islands/hex-pixels.js';
import { type HexCoord, hexDistance, hexKey } from './hex.js';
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
  const free = (tile: MapTile): boolean => !links.has(hexKey(tile));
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
  return props;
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
