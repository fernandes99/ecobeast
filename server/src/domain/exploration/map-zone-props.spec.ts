import { describe, expect, it } from 'vitest';
import { flatCenter } from '../islands/hex-pixels.js';
import { type HexCoord, hexKey, hexNeighbors } from './hex.js';
import { generateMap, isWater, type MapTile } from './map-generator.js';
import {
  bridgeLinks,
  reachable,
  rockHexes,
  type GeneratedProp,
} from './map-rocks.js';
import {
  BIG_BURROW_TYPES,
  placeZoneProps,
  SEA_ROCK_TYPES,
  WRECK_HULL_TYPE,
} from './map-zone-props.js';
import { assignZones, WRECK_ZONE, type MapZone } from './map-zones.js';

const ZONES: MapZone[] = [
  { slug: 'beach', biome: 'beach', share: 100, sortOrder: 1 },
  { slug: 'beach_palms', biome: 'beach', share: 25, sortOrder: 1 },
  { slug: WRECK_ZONE, biome: 'beach', share: 0, sortOrder: 5 },
  { slug: 'hill', biome: 'hill', share: 100, sortOrder: 1 },
  { slug: 'hill_burrows', biome: 'hill', share: 10, sortOrder: 6 },
];
const SEEDS = Array.from({ length: 200 }, (_, index) => index + 1);
const NO_MAP = { start: { q: 10, r: 6 }, bridges: [], props: [] };

/** Um litoral reto: o mar, uma faixa de Praia de 2 de largura e a Planície. */
function coast(side: 'left' | 'right' | 'top'): MapTile[] {
  const tiles: MapTile[] = [];
  for (let r = 0; r < 10; r++) {
    for (let q = -8; q < 24; q++) {
      const x = q + r / 2;
      const depth = side === 'left' ? x - 4 : side === 'right' ? 16 - x : r - 3;
      const biome = depth < 0 ? 'wshallow' : depth < 2 ? 'beach' : 'temperate';
      tiles.push({
        q,
        r,
        biome,
        height: biome === 'wshallow' ? 0 : 1,
        variant: 1,
      });
    }
  }
  return tiles;
}

const byKeyOf = (tiles: readonly MapTile[]) =>
  new Map(tiles.map((tile) => [hexKey(tile), tile]));
const wrecks = (tiles: readonly MapTile[]) =>
  tiles.filter((tile) => tile.zone === WRECK_ZONE);
const hullOf = (props: readonly GeneratedProp[]) =>
  props.find((prop) => prop.propTypeId === WRECK_HULL_TYPE);

describe('o Naufrágio (more-zones/05)', () => {
  it('cerca de 30% dos mapas com mar e Praia têm o Naufrágio', () => {
    const tiles = coast('left');
    const count = SEEDS.filter(
      (seed) => wrecks(assignZones(tiles, seed, ZONES)).length > 0,
    ).length;
    expect(count).toBeGreaterThanOrEqual(45);
    expect(count).toBeLessThanOrEqual(75);
  });

  it('a mancha tem de 3 a 5 hexágonos de Praia juntos, encostada no mar', () => {
    const tiles = coast('top');
    for (const seed of SEEDS) {
      const zoned = assignZones(tiles, seed, ZONES);
      const patch = wrecks(zoned);
      if (patch.length === 0) continue;
      expect(patch.length).toBeGreaterThanOrEqual(3);
      expect(patch.length).toBeLessThanOrEqual(5);
      expect(patch.every((tile) => tile.biome === 'beach')).toBe(true);
      const byKey = byKeyOf(zoned);
      expect(
        patch.some((tile) =>
          hexNeighbors(tile).some((coord) => {
            const other = byKey.get(hexKey(coord));
            return other !== undefined && isWater(other.biome);
          }),
        ),
      ).toBe(true);
      const keys = new Set(patch.map(hexKey));
      const seen = new Set([hexKey(patch[0]!)]);
      const pending: HexCoord[] = [patch[0]!];
      while (pending.length > 0) {
        for (const next of hexNeighbors(pending.pop()!)) {
          const key = hexKey(next);
          if (keys.has(key) && !seen.has(key)) {
            seen.add(key);
            pending.push(next);
          }
        }
      }
      expect(seen.size).toBe(patch.length);
    }
  });

  it('nenhum Naufrágio fica num lago ou num rio', () => {
    const tiles = coast('left');
    const lake = tiles.filter((tile) => isWater(tile.biome));
    for (const seed of SEEDS) {
      expect(
        wrecks(assignZones(tiles, seed, ZONES, undefined, [lake])),
      ).toEqual([]);
    }
  });

  it('sem a zona no catálogo, não há Naufrágio', () => {
    const zones = ZONES.filter(({ slug }) => slug !== WRECK_ZONE);
    for (const seed of SEEDS.slice(0, 50)) {
      expect(wrecks(assignZones(coast('left'), seed, zones))).toEqual([]);
    }
  });

  it.each(['left', 'right', 'top'] as const)(
    'o casco fica na mancha, encostado no mar (mar em %s)',
    (side) => {
      let hulls = 0;
      let maps = 0;
      for (const seed of SEEDS.slice(0, 80)) {
        const tiles = assignZones(coast(side), seed, ZONES);
        if (wrecks(tiles).length === 0) continue;
        maps += 1;
        const hull = hullOf(placeZoneProps(tiles, seed, NO_MAP));
        if (hull === undefined) continue;
        hulls += 1;
        const byKey = byKeyOf(tiles);
        expect(byKey.get(hexKey(hull))!.zone).toBe(WRECK_ZONE);
        for (const key of rockHexes(hull)) {
          const tile = byKey.get(key)!;
          expect(tile.biome === 'beach' || isWater(tile.biome)).toBe(true);
        }
      }
      expect(hulls).toBeGreaterThanOrEqual(Math.ceil(maps * 0.8));
    },
  );

  it('com o mar à esquerda o casco não é espelhado, e à direita é', () => {
    for (const [side, mirrored] of [
      ['left', false],
      ['right', true],
    ] as const) {
      for (const seed of SEEDS.slice(0, 60)) {
        const tiles = assignZones(coast(side), seed, ZONES);
        const hull = hullOf(placeZoneProps(tiles, seed, NO_MAP));
        if (hull !== undefined) expect(hull.mirrored).toBe(mirrored);
      }
    }
  });

  it('o casco não cai em cima de outra peça nem da ponta de uma ponte', () => {
    for (const seed of SEEDS.slice(0, 60)) {
      const tiles = assignZones(coast('top'), seed, ZONES);
      const patch = wrecks(tiles);
      if (patch.length === 0) continue;
      const [first, second] = patch;
      const rock: GeneratedProp = {
        q: first!.q,
        r: first!.r,
        propTypeId: 131,
        dx: 0,
        dy: 0,
        variant: 1,
        mirrored: false,
        block: [{ closed: true, points: [-8, -4, 8, -4, 0, 4] }],
      };
      const origin = flatCenter({ q: 0, r: 0 });
      const end = flatCenter(second!);
      const bridge = {
        points: [end.x - origin.x, end.y - origin.y, end.x - origin.x, -400],
      };
      const hull = hullOf(
        placeZoneProps(tiles, seed, {
          start: NO_MAP.start,
          bridges: [bridge],
          props: [rock],
        }),
      );
      if (hull === undefined) continue;
      const hexes = rockHexes(hull);
      const taken = rockHexes(rock);
      for (const key of taken) {
        expect(hexes.has(key)).toBe(false);
        const neighbors = hexNeighbors(
          tiles.find((tile) => hexKey(tile) === key)!,
        );
        expect(neighbors.some((coord) => hexes.has(hexKey(coord)))).toBe(false);
      }
      expect(hexes.has(hexKey(second!))).toBe(false);
    }
  });
});

describe('as tocas grandes (more-zones/05)', () => {
  const field = (): MapTile[] => {
    const tiles: MapTile[] = [];
    for (let r = 0; r < 12; r++) {
      for (let q = 0; q < 12; q++) {
        tiles.push({
          q,
          r,
          biome: 'hill',
          height: 1,
          variant: 1,
          ...(q >= 2 && q < 10 ? { zone: 'hill_burrows' } : {}),
        });
      }
    }
    return tiles;
  };

  it('só nas Tocas, uma por hexágono, sem encostar uma na outra', () => {
    const tiles = field();
    const byKey = byKeyOf(tiles);
    for (const seed of SEEDS.slice(0, 40)) {
      const props = placeZoneProps(tiles, seed, NO_MAP);
      const blocked = new Set<string>();
      for (const prop of props) {
        expect(BIG_BURROW_TYPES).toContain(prop.propTypeId);
        const hexes = rockHexes(prop);
        for (const key of hexes) {
          expect(byKey.get(key)!.zone).toBe('hill_burrows');
          expect(blocked.has(key)).toBe(false);
        }
        for (const key of hexes) blocked.add(key);
      }
    }
  });

  it('cerca de 1 em cada 5 hexágonos das Tocas ganha uma, menos as que encostariam', () => {
    const tiles = field();
    const burrows = tiles.filter((tile) => tile.zone === 'hill_burrows').length;
    let total = 0;
    for (const seed of SEEDS.slice(0, 40)) {
      total += placeZoneProps(tiles, seed, NO_MAP).length;
    }
    const share = total / (40 * burrows);
    expect(share).toBeGreaterThan(0.08);
    expect(share).toBeLessThan(0.2);
  });

  it('sem as zonas, sem peças', () => {
    const tiles = field().map(({ zone: _zone, ...tile }) => tile);
    expect(placeZoneProps(tiles, 3, NO_MAP)).toEqual([]);
  });
});

describe('as pedras gigantes do mar (more-zones/06)', () => {
  const sea = (): MapTile[] => {
    const tiles: MapTile[] = [];
    for (let r = 0; r < 14; r++) {
      for (let q = 0; q < 24; q++) {
        const land = q < 3;
        tiles.push({
          q,
          r,
          biome: land ? 'temperate' : 'wdeep',
          height: land ? 1 : 0,
          variant: 1,
          ...(q >= 5 && q < 20 ? { zone: 'wdeep_rocks' } : {}),
        });
      }
    }
    return tiles;
  };
  const MAP = { start: { q: 1, r: 6 }, bridges: [], props: [] };

  it('só no Rochedo da Água profunda, sem encostar uma na outra', () => {
    const tiles = sea();
    const byKey = byKeyOf(tiles);
    for (const seed of SEEDS.slice(0, 40)) {
      const blocked = new Set<string>();
      for (const prop of placeZoneProps(tiles, seed, MAP)) {
        expect(SEA_ROCK_TYPES).toContain(prop.propTypeId);
        expect(byKey.get(hexKey(prop))!.zone).toBe('wdeep_rocks');
        for (const key of rockHexes(prop)) {
          expect(byKey.get(key)!.zone).toBe('wdeep_rocks');
          expect(blocked.has(key)).toBe(false);
          blocked.add(key);
        }
      }
    }
  });

  it('perto da chance pedida, menos as que encostariam', () => {
    const tiles = sea();
    const zone = tiles.filter((tile) => tile.zone === 'wdeep_rocks').length;
    let total = 0;
    for (const seed of SEEDS.slice(0, 40)) {
      total += placeZoneProps(tiles, seed, MAP).length;
    }
    const share = total / (40 * zone);
    expect(share).toBeGreaterThan(0.12);
    expect(share).toBeLessThan(0.4);
  });

  it('nenhuma pedra cai na ponte nem ao lado dela', () => {
    const tiles = sea();
    const origin = flatCenter({ q: 0, r: 0 });
    const from = flatCenter({ q: 2, r: 6 });
    const to = flatCenter({ q: 23, r: 6 });
    const bridge = {
      points: [
        from.x - origin.x,
        from.y - origin.y,
        to.x - origin.x,
        to.y - origin.y,
      ],
    };
    for (const seed of SEEDS.slice(0, 40)) {
      const props = placeZoneProps(tiles, seed, { ...MAP, bridges: [bridge] });
      for (const prop of props) {
        for (const key of rockHexes(prop)) {
          const [, r] = key.split(',').map(Number);
          expect(Math.abs(r! - 6)).toBeGreaterThan(1);
        }
      }
    }
  });
});

describe('placeZoneProps no mapa sorteado', () => {
  const REAL_ZONES: MapZone[] = [
    ...ZONES,
    { slug: 'wdeep', biome: 'wdeep', share: 100, sortOrder: 1 },
    { slug: 'wdeep_rocks', biome: 'wdeep', share: 25, sortOrder: 2 },
    { slug: 'temperate', biome: 'temperate', share: 100, sortOrder: 1 },
  ];
  const maps = [3, 11, 27, 58].map((seed) => {
    const map = generateMap(seed);
    const tiles = assignZones(
      map.tiles,
      seed,
      REAL_ZONES,
      undefined,
      map.inland,
      map.iceLake,
      map.climate,
    );
    return { seed, map, tiles };
  });

  it.each(maps.map(({ seed }) => seed))(
    'não muda o terreno nem tira terra do alcance da chegada (seed %i)',
    { timeout: 20_000 },
    (seed) => {
      const { map, tiles } = maps.find((entry) => entry.seed === seed)!;
      expect(tiles.map(({ zone: _zone, ...rest }) => rest)).toEqual(map.tiles);
      const props = placeZoneProps(tiles, seed, map);
      expect(placeZoneProps(tiles, seed, map)).toEqual(props);
      const byKey = new Map(
        tiles.map((tile) => [hexKey(tile), { ...tile, shape: '' }]),
      );
      const rocks = new Set(map.props.flatMap((prop) => [...rockHexes(prop)]));
      const links = bridgeLinks(map.bridges);
      const before = reachable(byKey, links, hexKey(map.start), rocks);
      const closed = new Set([
        ...rocks,
        ...props.flatMap((prop) => [...rockHexes(prop)]),
      ]);
      const after = reachable(byKey, links, hexKey(map.start), closed);
      for (const key of before) {
        if (!closed.has(key)) expect(after.has(key)).toBe(true);
      }
    },
  );
});
