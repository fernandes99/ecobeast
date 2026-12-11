import { seededRandom } from '../exploration/seeded-random.js';
import { hexKey } from '../exploration/hex.js';
import { DEFAULT_SPAWN_CONFIG } from '../exploration/spawn-config.js';
import { hexDistance } from '../exploration/hex.js';
import {
  areasBornIn,
  rollAreaSpawns,
  type SpawnArea,
  spawnAreas,
} from './area-spawns.js';
import { typeBlockKey } from './blocked-hexes.js';
import type { IslandDraft } from './island-draft.js';

const FAR = { q: 100_000, r: 100_000 };
const NO_HERDS = new Map();

/** O sorteio de antes de wild-herds: sem afastamento, sem área livre, todos sozinhos. */
function roll(areas: SpawnArea[], random: () => number) {
  return rollAreaSpawns(areas, NO_HERDS, FAR, random, {
    groupSpacing: 0,
    startClearRadius: -1,
  });
}

const RUVO = 1;
const NILU = 4;
const SEEDLET = 7;
const NO_BLOCKS = new Map();

function island(): IslandDraft {
  return {
    name: 'Ilha',
    start: { q: 0, r: 0 },
    tiles: [
      { q: 0, r: 0, biome: 'temperate', height: 1, variant: 1 },
      { q: 1, r: 0, biome: 'temperate', height: 1, variant: 1, area: 1 },
      { q: 2, r: 0, biome: 'hill', height: 2, variant: 1, area: 1 },
      { q: 0, r: 1, biome: 'wshallow', height: 0, variant: 1, area: 2 },
    ],
    actions: [{ actionTypeId: 1, tiles: [{ q: 2, r: 0 }] }],
    props: [],
    areas: [
      {
        key: 2,
        name: 'Lago',
        colorHex: '#2255AA',
        spawnCount: 3,
        species: [{ speciesId: NILU, weight: 1, minLevel: 4, maxLevel: 4 }],
      },
      {
        key: 1,
        name: 'Campo',
        colorHex: '#5B8C3A',
        spawnCount: 5,
        species: [{ speciesId: RUVO, weight: 1, minLevel: 2, maxLevel: 6 }],
      },
    ],
  };
}

function area(overrides: Partial<SpawnArea> = {}): SpawnArea {
  return {
    tiles: [{ q: 1, r: 0 }],
    spawnCount: 3,
    species: [{ speciesId: RUVO, weight: 1, minLevel: 2, maxLevel: 6 }],
    ...overrides,
  };
}

describe('spawnAreas', () => {
  it('dá a cada área os hexágonos dela, sem os de ação, na ordem da key', () => {
    const areas = spawnAreas(island(), NO_BLOCKS);
    expect(areas.map(({ tiles }) => tiles)).toEqual([
      [{ q: 1, r: 0 }],
      [{ q: 0, r: 1 }],
    ]);
    expect(areas.map(({ spawnCount }) => spawnCount)).toEqual([5, 3]);
    expect(areas[0]!.species[0]!.speciesId).toBe(RUVO);
  });

  it('deixa sem hexágonos a área que só tem ação', () => {
    const draft = island();
    draft.actions[0]!.tiles.push({ q: 1, r: 0 });
    expect(spawnAreas(draft, NO_BLOCKS)[0]!.tiles).toEqual([]);
  });
});

describe('spawnAreas com linhas de bloqueio (free-objects/01)', () => {
  it('tira os hexágonos tocados pela linha do tipo de uma peça e por uma parede', () => {
    const draft = island();
    draft.props.push({
      propTypeId: 3,
      q: 1,
      r: 0,
      dx: 0,
      dy: 0,
      variant: 1,
      mirrored: false,
    });
    const blocks = new Map([
      [typeBlockKey(3, 0), [{ closed: false, points: [-4, 0, 4, 0] }]],
    ]);
    expect(spawnAreas(draft, blocks)[0]!.tiles).toEqual([]);
    expect(spawnAreas(draft, NO_BLOCKS)[0]!.tiles).toEqual([{ q: 1, r: 0 }]);
    draft.props = [];
    draft.walls = [{ type: 'invisible_wall', points: [24, 42, 40, 42] }];
    expect(spawnAreas(draft, NO_BLOCKS)[1]!.tiles).toEqual([]);
  });
});

describe('rollAreaSpawns', () => {
  it('sorteia a quantidade de cada área, cada um num hexágono dela', () => {
    const draft = island();
    const areas = spawnAreas(draft, NO_BLOCKS);
    const spawns = roll(areas, seededRandom(7));
    expect(spawns).toHaveLength(8);
    const field = spawns.filter((spawn) => spawn.speciesId === RUVO);
    const lake = spawns.filter((spawn) => spawn.speciesId === NILU);
    expect(field).toHaveLength(5);
    expect(lake).toHaveLength(3);
    for (const spawn of field)
      expect(hexKey(spawn)).toBe(hexKey({ q: 1, r: 0 }));
    for (const spawn of lake)
      expect(hexKey(spawn)).toBe(hexKey({ q: 0, r: 1 }));
  });

  it('numera os Ecobeasts de 1 em diante', () => {
    const spawns = roll(spawnAreas(island(), NO_BLOCKS), seededRandom(3));
    expect(spawns.map(({ id }) => id)).toEqual([1, 2, 3, 4, 5, 6, 7, 8]);
  });

  it('nunca põe um Ecobeast em construção nem fora das áreas', () => {
    const allowed = new Set(['1,0', '0,1'].map((key) => key));
    const spawns = roll(spawnAreas(island(), NO_BLOCKS), seededRandom(11));
    for (const spawn of spawns) {
      expect(allowed.has(`${spawn.q},${spawn.r}`)).toBe(true);
    }
  });

  it('não sorteia na área sem espécie nem na área sem hexágonos', () => {
    expect(roll([area({ species: [] })], seededRandom(1))).toEqual([]);
    expect(roll([area({ tiles: [] })], seededRandom(1))).toEqual([]);
  });

  it('usa o nível mínimo e o máximo, com os dois inclusos', () => {
    const low = roll([area({ spawnCount: 1 })], () => 0);
    expect(low[0]!.level).toBe(2);
    const high = roll([area({ spawnCount: 1 })], () => 0.999_999);
    expect(high[0]!.level).toBe(6);
    const levels = new Set(
      roll([area({ spawnCount: 200 })], seededRandom(5)).map(
        ({ level }) => level,
      ),
    );
    expect([...levels].sort()).toEqual([2, 3, 4, 5, 6]);
  });

  it('sorteia a espécie pelo peso', () => {
    const spawns = roll(
      [
        area({
          spawnCount: 200,
          species: [
            { speciesId: RUVO, weight: 9, minLevel: 2, maxLevel: 2 },
            { speciesId: SEEDLET, weight: 1, minLevel: 2, maxLevel: 2 },
          ],
        }),
      ],
      seededRandom(9),
    );
    const seedlet = spawns.filter(
      ({ speciesId }) => speciesId === SEEDLET,
    ).length;
    expect(seedlet).toBeGreaterThan(5);
    expect(seedlet).toBeLessThan(45);
  });

  it('espalha os Ecobeasts pelos hexágonos da área', () => {
    const tiles = [
      { q: 0, r: 0 },
      { q: 1, r: 0 },
      { q: 2, r: 0 },
    ];
    const used = new Set(
      roll([area({ tiles, spawnCount: 60 })], seededRandom(2)).map(hexKey),
    );
    expect(used.size).toBe(3);
  });
});

describe('areasBornIn (day-phase-spawns/01)', () => {
  const both = area({
    spawnCount: 40,
    species: [
      { speciesId: RUVO, weight: 1, minLevel: 2, maxLevel: 6 },
      { speciesId: SEEDLET, weight: 1, minLevel: 2, maxLevel: 6 },
    ],
  });

  it('cada área só sorteia quem nasce na parte do dia', () => {
    const spawns = roll(
      areasBornIn([both], new Set([SEEDLET])),
      seededRandom(3),
    );
    expect(spawns).toHaveLength(40);
    expect(new Set(spawns.map(({ speciesId }) => speciesId))).toEqual(
      new Set([SEEDLET]),
    );
  });

  it('a área sem ninguém da parte do dia fica vazia', () => {
    expect(
      roll(areasBornIn([area()], new Set([SEEDLET])), seededRandom(4)),
    ).toEqual([]);
  });

  it('com todos nascendo, o sorteio é o mesmo de antes', () => {
    expect(
      roll(areasBornIn([both], new Set([RUVO, SEEDLET])), seededRandom(5)),
    ).toEqual(roll([both], seededRandom(5)));
  });
});

describe('rollAreaSpawns em grupos (wild-herds/02)', () => {
  const START = { q: 0, r: 0 };
  const field = (center: { q: number; r: number }, radius: number) => {
    const tiles = [];
    for (let q = -radius; q <= radius; q++) {
      for (let r = -radius; r <= radius; r++) {
        const tile = { q: center.q + q, r: center.r + r };
        if (hexDistance(tile, center) <= radius) tiles.push(tile);
      }
    }
    return tiles;
  };
  const herds = new Map([[RUVO, { min: 3, max: 3 }]]);

  it('chega no spawnCount de cada área, com o último bando cortado', () => {
    const spawns = rollAreaSpawns(
      [area({ tiles: field({ q: 30, r: 0 }, 12), spawnCount: 7 })],
      herds,
      START,
      seededRandom(41),
    );
    expect(spawns).toHaveLength(7);
    expect(spawns.every(({ speciesId }) => speciesId === RUVO)).toBe(true);
  });

  it('não põe ninguém a 8 hexágonos ou menos do início', () => {
    const spawns = rollAreaSpawns(
      [area({ tiles: field(START, 14), spawnCount: 12 })],
      herds,
      START,
      seededRandom(42),
    );
    expect(spawns.length).toBeGreaterThan(0);
    for (const spawn of spawns) {
      expect(hexDistance(spawn, START)).toBeGreaterThan(
        DEFAULT_SPAWN_CONFIG.startClearRadius,
      );
    }
  });

  it('afasta grupos de áreas diferentes em pelo menos 4 hexágonos', () => {
    const left = field({ q: 30, r: 0 }, 6);
    const right = left.map(({ q, r }) => ({ q: q + 1, r }));
    const spawns = rollAreaSpawns(
      [
        area({ tiles: left, spawnCount: 6 }),
        area({
          tiles: right,
          spawnCount: 6,
          species: [{ speciesId: NILU, weight: 1, minLevel: 2, maxLevel: 2 }],
        }),
      ],
      herds,
      START,
      seededRandom(43),
    );
    const ruvos = spawns.filter(({ speciesId }) => speciesId === RUVO);
    const nilus = spawns.filter(({ speciesId }) => speciesId === NILU);
    expect(nilus.length).toBeGreaterThan(0);
    for (const a of ruvos) {
      for (const b of nilus) {
        expect(hexDistance(a, b)).toBeGreaterThanOrEqual(4);
      }
    }
  });

  it('a espécie sem bando no catálogo nasce sozinha, sem erro', () => {
    const spawns = rollAreaSpawns(
      [
        area({
          tiles: field({ q: 30, r: 0 }, 12),
          spawnCount: 5,
          species: [{ speciesId: NILU, weight: 1, minLevel: 2, maxLevel: 2 }],
        }),
      ],
      herds,
      START,
      seededRandom(44),
    );
    expect(spawns).toHaveLength(5);
    for (const [index, a] of spawns.entries()) {
      for (const b of spawns.slice(index + 1)) {
        expect(hexDistance(a, b)).toBeGreaterThanOrEqual(4);
      }
    }
  });
});
