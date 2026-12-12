import { readFileSync } from 'node:fs';
import { describe, expect, it, vi } from 'vitest';
import { SEED_DATA_DIR } from '../../catalog/catalog-tables.js';
import { hexDistance, hexKey } from './hex.js';
import { DEFAULT_MAP_CONFIG } from './map-config.js';
import {
  generateMap,
  MAX_HEIGHT,
  type GeneratedMap,
  type MapTile,
} from './map-generator.js';
import { assignZones, type MapZone } from './map-zones.js';

const biomeSlugs = new Map<number, string>(
  (
    JSON.parse(readFileSync(`${SEED_DATA_DIR}/biomes.json`, 'utf8')) as {
      id: number;
      slug: string;
    }[]
  ).map(({ id, slug }) => [id, slug]),
);
const SEED_ZONES: MapZone[] = (
  JSON.parse(readFileSync(`${SEED_DATA_DIR}/biome_zones.json`, 'utf8')) as {
    slug: string;
    biome_id: number;
    share: number;
    sort_order: number;
  }[]
).map(({ slug, biome_id, share, sort_order }) => ({
  slug,
  biome: biomeSlugs.get(biome_id) as MapZone['biome'],
  share,
  sortOrder: sort_order,
}));

vi.setConfig({ testTimeout: 20_000 });

const zoneOf = (tile: MapTile): string => tile.zone ?? tile.biome;

describe('assignZones', () => {
  it.each([1, 7, 42, 1234, 99_999])(
    'divide cada bioma nas partes das zonas, a até 1 hexágono (seed %i)',
    (seed) => {
      const tiles = assignZones(generateMap(seed).tiles, seed, SEED_ZONES);
      for (const biome of new Set(tiles.map(({ biome }) => biome))) {
        const inBiome = tiles.filter((tile) => tile.biome === biome);
        const zones = SEED_ZONES.filter((zone) => zone.biome === biome);
        const total = zones.reduce((sum, { share }) => sum + share, 0);
        for (const zone of zones) {
          const count = inBiome.filter(
            (tile) => zoneOf(tile) === zone.slug,
          ).length;
          expect(
            Math.abs(count - (zone.share / total) * inBiome.length),
          ).toBeLessThanOrEqual(1);
        }
      }
    },
  );

  it('deixa a Montanha, a Praia e as águas sem zona', () => {
    const tiles = assignZones(generateMap(5).tiles, 5, SEED_ZONES);
    const single = ['mountain', 'beach', 'wshallow', 'wdeep'];
    expect(
      tiles.filter(
        (tile) => single.includes(tile.biome) && tile.zone !== undefined,
      ),
    ).toEqual([]);
  });

  it('divide as águas nas zonas do mar, menos o lixo, sem mudar as zonas da terra (sea-life/02)', () => {
    const sea: MapZone[] = [
      { slug: 'wshallow_rocks', biome: 'wshallow', share: 21, sortOrder: 1 },
      { slug: 'wshallow_seagrass', biome: 'wshallow', share: 21, sortOrder: 3 },
      { slug: 'wshallow_trash', biome: 'wshallow', share: 8, sortOrder: 4 },
      { slug: 'wdeep_rocks', biome: 'wdeep', share: 21, sortOrder: 1 },
      { slug: 'wdeep_kelp', biome: 'wdeep', share: 21, sortOrder: 3 },
      { slug: 'wdeep_trash', biome: 'wdeep', share: 8, sortOrder: 4 },
    ];
    const zones = [
      ...SEED_ZONES.map((zone) =>
        zone.slug === 'wshallow' || zone.slug === 'wdeep'
          ? { ...zone, share: 50, sortOrder: 2 }
          : zone,
      ),
      ...sea,
    ];
    for (const seed of [2, 11, 345]) {
      const map = generateMap(seed).tiles;
      const before = assignZones(map, seed, SEED_ZONES);
      const after = assignZones(map, seed, zones);
      const water = (tile: MapTile): boolean =>
        tile.biome === 'wshallow' || tile.biome === 'wdeep';
      expect(after.filter((tile) => !water(tile))).toEqual(
        before.filter((tile) => !water(tile)),
      );
      for (const biome of ['wshallow', 'wdeep'] as const) {
        const inBiome = after.filter((tile) => tile.biome === biome);
        const trash = inBiome.filter((tile) => tile.zone?.endsWith('_trash'));
        expect(trash.length).toBeLessThanOrEqual(10);
        for (const zone of sea.filter(
          (zone) => zone.biome === biome && !zone.slug.endsWith('_trash'),
        )) {
          const count = inBiome.filter(
            (tile) => tile.zone === zone.slug,
          ).length;
          expect(
            Math.abs(count - (zone.share / 92) * inBiome.length),
          ).toBeLessThanOrEqual(1 + trash.length);
        }
      }
    }
  });

  it(
    'separa o Coqueiral da Praia sem mudar o resto (beach-life/02)',
    { timeout: 20_000 },
    () => {
      const beach: MapZone[] = [
        { slug: 'beach_palms', biome: 'beach', share: 25, sortOrder: 1 },
      ];
      const zones = [
        ...SEED_ZONES.map((zone) =>
          zone.slug === 'beach' ? { ...zone, share: 75, sortOrder: 2 } : zone,
        ),
        ...beach,
      ];
      let checked = 0;
      for (const seed of [2, 11, 345, 908]) {
        const map = generateMap(seed).tiles;
        const before = assignZones(map, seed, SEED_ZONES);
        const after = assignZones(map, seed, zones);
        expect(after.filter((tile) => tile.biome !== 'beach')).toEqual(
          before.filter((tile) => tile.biome !== 'beach'),
        );
        const inBiome = after.filter((tile) => tile.biome === 'beach');
        if (inBiome.length === 0) continue;
        checked += 1;
        for (const zone of beach) {
          const count = inBiome.filter(
            (tile) => tile.zone === zone.slug,
          ).length;
          expect(
            Math.abs(count - (zone.share / 100) * inBiome.length),
          ).toBeLessThanOrEqual(1);
        }
      }
      expect(checked).toBeGreaterThan(0);
    },
  );

  it('não muda o terreno e dá as mesmas zonas na mesma seed', () => {
    const map = generateMap(77);
    const first = assignZones(map.tiles, 77, SEED_ZONES);
    const second = assignZones(generateMap(77).tiles, 77, SEED_ZONES);
    expect(first).toEqual(second);
    expect(first.map(({ zone: _zone, ...tile }) => tile)).toEqual(map.tiles);
    expect(first.some((tile) => tile.zone !== undefined)).toBe(true);
  });

  it('deixa na Comum um bioma sem zonas e nunca usa zona de share 0', () => {
    const zones = SEED_ZONES.filter((zone) => zone.biome !== 'temperate').map(
      (zone) => (zone.slug === 'boreal_ferns' ? { ...zone, share: 0 } : zone),
    );
    const tiles = assignZones(generateMap(3).tiles, 3, zones);
    expect(
      tiles.filter((tile) => tile.biome === 'temperate' && tile.zone),
    ).toEqual([]);
    expect(tiles.some((tile) => tile.zone === 'boreal_ferns')).toBe(false);
  });

  it('aguenta um bioma de 1 hexágono', () => {
    const tiles: MapTile[] = [
      { q: 0, r: 0, biome: 'stone', height: 3, variant: 1 },
    ];
    expect(assignZones(tiles, 1, SEED_ZONES)).toHaveLength(1);
  });
});

describe('o Pico nevado (more-zones/01)', () => {
  const MOUNTAIN_ZONES: MapZone[] = [
    ...SEED_ZONES.filter((zone) => zone.biome !== 'mountain'),
    { slug: 'mountain', biome: 'mountain', share: 50, sortOrder: 1 },
    { slug: 'mountain_lichen', biome: 'mountain', share: 30, sortOrder: 2 },
    { slug: 'mountain_snowcap', biome: 'mountain', share: 0, sortOrder: 3 },
  ];
  const SEEDS = [1, 7, 42, 1234, 99_999];
  const zonedMap = (seed: number, climate: number, zones = MOUNTAIN_ZONES) => {
    const map = generateMap(seed, { ...DEFAULT_MAP_CONFIG, climate });
    return assignZones(
      map.tiles,
      seed,
      zones,
      undefined,
      map.inland,
      map.iceLake,
      map.climate,
    );
  };
  const isPeak = (tile: MapTile): boolean =>
    tile.biome === 'mountain' && tile.height === MAX_HEIGHT;

  it.each(SEEDS)('põe o miolo da Montanha no Pico nevado (seed %i)', (seed) => {
    const tiles = zonedMap(seed, 2);
    for (const tile of tiles) {
      expect(tile.zone === 'mountain_snowcap').toBe(isPeak(tile));
    }
  });

  it('há Pico nevado em alguma das seeds', () => {
    const peaks = SEEDS.flatMap((seed) =>
      zonedMap(seed, 2).filter((tile) => tile.zone === 'mountain_snowcap'),
    );
    expect(peaks.length).toBeGreaterThan(0);
  });

  it('sem Pico nevado no clima Quente', () => {
    for (const seed of SEEDS) {
      expect(
        zonedMap(seed, 3).some((tile) => tile.zone === 'mountain_snowcap'),
      ).toBe(false);
    }
  });

  it('sem a zona no catálogo, o miolo fica nas faixas', () => {
    const zones = MOUNTAIN_ZONES.filter(
      (zone) => zone.slug !== 'mountain_snowcap',
    );
    for (const seed of SEEDS) {
      expect(
        zonedMap(seed, 2, zones).some(
          (tile) => tile.zone === 'mountain_snowcap',
        ),
      ).toBe(false);
    }
  });

  it.each(SEEDS)('as faixas da Montanha dividem o resto (seed %i)', (seed) => {
    const rest = zonedMap(seed, 2).filter(
      (tile) => tile.biome === 'mountain' && !isPeak(tile),
    );
    const lichen = rest.filter((tile) => tile.zone === 'mountain_lichen');
    expect(
      Math.abs(lichen.length - (30 / 80) * rest.length),
    ).toBeLessThanOrEqual(1);
  });
});

describe('o Brejo e os recifes (more-zones/04)', () => {
  const ZONES: MapZone[] = [
    ...SEED_ZONES,
    { slug: 'temperate_marsh', biome: 'temperate', share: 0, sortOrder: 7 },
    { slug: 'wshallow_reef', biome: 'wshallow', share: 15, sortOrder: 5 },
    { slug: 'wdeep_reef', biome: 'wdeep', share: 15, sortOrder: 5 },
  ];
  const SEEDS = [1, 7, 42, 1234, 99_999];
  const cache = new Map<string, { map: GeneratedMap; tiles: MapTile[] }>();
  const zonedMap = (seed: number, climate = 0) => {
    const key = `${seed}/${climate}`;
    const cached = cache.get(key);
    if (cached !== undefined) return cached;
    const map = generateMap(seed, { ...DEFAULT_MAP_CONFIG, climate });
    const tiles = assignZones(
      map.tiles,
      seed,
      ZONES,
      undefined,
      map.inland,
      map.iceLake,
      map.climate,
    );
    cache.set(key, { map, tiles });
    return { map, tiles };
  };

  it.each(SEEDS)(
    'o Brejo é Planície a até 2 hexágonos de um lago ou rio (seed %i)',
    (seed) => {
      const { map, tiles } = zonedMap(seed, 1);
      const water = map.inland.flat();
      const marsh = tiles.filter((tile) => tile.zone === 'temperate_marsh');
      for (const tile of marsh) {
        expect(tile.biome).toBe('temperate');
        expect(
          Math.min(...water.map((coord) => hexDistance(coord, tile))),
        ).toBeLessThanOrEqual(2);
      }
    },
  );

  it('há Brejo nos mapas com lago ou rio', () => {
    const marsh = SEEDS.flatMap((seed) =>
      zonedMap(seed, 1).tiles.filter((tile) => tile.zone === 'temperate_marsh'),
    );
    expect(marsh.length).toBeGreaterThan(0);
  });

  it('sem lago nem rio, não há Brejo', () => {
    const tiles = assignZones(generateMap(42).tiles, 42, ZONES);
    expect(tiles.some((tile) => tile.zone === 'temperate_marsh')).toBe(false);
  });

  it.each(SEEDS)('sem recife no clima Frio (seed %i)', (seed) => {
    const { tiles } = zonedMap(seed, 2);
    expect(
      tiles.filter(
        (tile) => tile.zone === 'wshallow_reef' || tile.zone === 'wdeep_reef',
      ),
    ).toEqual([]);
  });

  it.each(SEEDS.flatMap((seed) => [3, 4].map((climate) => [seed, climate])))(
    'com mar, os dois recifes aparecem fora do Frio (seed %i, clima %i)',
    (seed, climate) => {
      const { map, tiles } = zonedMap(seed, climate);
      const fresh = new Set(map.inland.flat().map(hexKey));
      const sea = tiles.filter((tile) => !fresh.has(hexKey(tile)));
      for (const [biome, zone] of [
        ['wshallow', 'wshallow_reef'],
        ['wdeep', 'wdeep_reef'],
      ]) {
        if (sea.filter((tile) => tile.biome === biome).length < 20) continue;
        expect(sea.some((tile) => tile.zone === zone)).toBe(true);
      }
    },
  );

  it.each(SEEDS)('nenhum lago nem rio tem recife (seed %i)', (seed) => {
    const { map, tiles } = zonedMap(seed, 4);
    const fresh = new Set(map.inland.flat().map(hexKey));
    expect(
      tiles.filter(
        (tile) =>
          fresh.has(hexKey(tile)) &&
          (tile.zone === 'wshallow_reef' || tile.zone === 'wdeep_reef'),
      ),
    ).toEqual([]);
  });

  it.each(SEEDS)('o terreno não muda (seed %i)', (seed) => {
    const { map, tiles } = zonedMap(seed);
    expect(tiles.map(({ zone: _zone, ...rest }) => rest)).toEqual(map.tiles);
  });
});

describe('os Nenúfares (more-zones/06)', () => {
  const ZONES: MapZone[] = [
    ...SEED_ZONES,
    { slug: 'wshallow_lilies', biome: 'wshallow', share: 0, sortOrder: 7 },
  ];
  const lilies = (tiles: readonly MapTile[]) =>
    tiles.filter((tile) => tile.zone === 'wshallow_lilies');

  /** Um lago redondo, um rio reto, o mar e um lago gelado, com Planície em volta. */
  const waters = () => {
    const tiles: MapTile[] = [];
    const lake: { q: number; r: number }[] = [];
    const river: { q: number; r: number }[] = [];
    const ice: { q: number; r: number }[] = [];
    for (let r = 0; r < 16; r++) {
      for (let q = 0; q < 30; q++) {
        let biome: MapTile['biome'] = 'temperate';
        if (hexDistance({ q, r }, { q: 6, r: 6 }) <= 3) {
          biome =
            hexDistance({ q, r }, { q: 6, r: 6 }) <= 1 ? 'wdeep' : 'wshallow';
          lake.push({ q, r });
        } else if (r === 12) {
          biome = 'wshallow';
          river.push({ q, r });
        } else if (q >= 26) {
          biome = 'wshallow';
        } else if (hexDistance({ q, r }, { q: 18, r: 4 }) <= 2) {
          biome = 'wshallow';
          ice.push({ q, r });
        }
        tiles.push({
          q,
          r,
          biome,
          height: biome === 'temperate' ? 1 : 0,
          variant: 1,
        });
      }
    }
    return { tiles, lake, river, ice };
  };

  it('só em Água rasa de lago, até 40% dele, nunca no rio, no mar nem no lago gelado', () => {
    const { tiles, lake, river, ice } = waters();
    const lakeKeys = new Set(lake.map(hexKey));
    const shallow = tiles.filter(
      (tile) => lakeKeys.has(hexKey(tile)) && tile.biome === 'wshallow',
    );
    for (const seed of [1, 2, 3, 4, 5]) {
      const zoned = assignZones(
        tiles,
        seed,
        ZONES,
        undefined,
        [lake, river],
        ice,
        'temperate',
        [lake],
      );
      const found = lilies(zoned);
      expect(found.length).toBe(Math.floor(shallow.length * 0.4));
      for (const tile of found) {
        expect(tile.biome).toBe('wshallow');
        expect(lakeKeys.has(hexKey(tile))).toBe(true);
      }
    }
  });

  it('sem os lagos separados, não há Nenúfares', () => {
    const { tiles, lake, river, ice } = waters();
    expect(
      lilies(assignZones(tiles, 1, ZONES, undefined, [lake, river], ice)),
    ).toEqual([]);
  });

  it.each([2, 11, 345])(
    'no mapa sorteado, só nos lagos e com o mesmo terreno (seed %i)',
    { timeout: 20_000 },
    (seed) => {
      const map = generateMap(seed);
      const tiles = assignZones(
        map.tiles,
        seed,
        ZONES,
        undefined,
        map.inland,
        map.iceLake,
        map.climate,
        map.lakes,
      );
      expect(tiles.map(({ zone: _zone, ...rest }) => rest)).toEqual(map.tiles);
      const lakeKeys = new Set(map.lakes.flat().map(hexKey));
      const riverKeys = new Set(
        map.inland
          .flat()
          .map(hexKey)
          .filter((key) => !lakeKeys.has(key)),
      );
      for (const tile of lilies(tiles)) {
        expect(tile.biome).toBe('wshallow');
        expect(lakeKeys.has(hexKey(tile))).toBe(true);
        expect(riverKeys.has(hexKey(tile))).toBe(false);
      }
      if (map.lakes.flat().length > 0) {
        expect(lilies(tiles).length).toBeGreaterThan(0);
      }
    },
  );
});
