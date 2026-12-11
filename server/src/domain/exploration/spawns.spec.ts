import { generateMap, MapTile } from './map-generator.js';
import { seededRandom } from './seeded-random.js';
import type { SpawnConfig } from './spawn-config.js';
import { hexDistance, hexKey } from './hex.js';
import {
  bornIn,
  EvolutionLevel,
  naturalLevel,
  type MapSpawn,
  rollSpawns,
  spawnWeight,
  SpawnSpecies,
  wildLevel,
} from './spawns.js';

const FAR = { q: 100_000, r: 100_000 };

/** O sorteio de hoje sem afastamento nem área livre, para medir as taxas. */
const CONFIG: SpawnConfig & { count: number } = {
  count: 500,
  hexesPerCreature: 1,
  groupSpacing: 0,
  startClearRadius: -1,
  missingLevelFactor: 0.5,
  pullBelow: 0.25,
  pullAbove: 0.75,
  levelSpread: 5,
  unleveledEvolutionGap: 20,
};

/** `count` selvagens sobre os hexágonos do mapa, como no sorteio de antes de wild-herds. */
function roll(
  map: MapTile[],
  species: SpawnSpecies[],
  teamAverage: number,
  random: () => number,
  config: Partial<typeof CONFIG> = CONFIG,
) {
  const { count, ...rest } = { ...CONFIG, ...config };
  return rollSpawns(map, species, teamAverage, FAR, random, {
    ...rest,
    hexesPerCreature: map.length / count,
  });
}

const RUVO = 1;
const RUVAK = 2;
const RUVAROTH = 3;
const HUSHLING = 10;
const ECHOFROST = 11;
const EVOLUTIONS: EvolutionLevel[] = [
  { speciesId: RUVO, evolvedSpeciesId: RUVAK, minLevel: 16 },
  { speciesId: RUVAK, evolvedSpeciesId: RUVAROTH, minLevel: 36 },
  { speciesId: HUSHLING, evolvedSpeciesId: ECHOFROST, minLevel: null },
];

const ALWAYS_LOW = () => 0;
const ALWAYS_HIGH = () => 0.999999;

function tiles(biome: MapTile['biome'], count: number, r = 0): MapTile[] {
  return Array.from({ length: count }, (_, q) => ({
    q,
    r,
    biome,
    height: 1,
    variant: 1,
  }));
}

function count<T>(items: T[], matches: (item: T) => boolean): number {
  return items.filter(matches).length;
}

describe('bioma de encontro', () => {
  it('é o próprio bioma, em qualquer altura', () => {
    const spawns = roll(
      [
        ...tiles('hill', 20, 0).map((tile) => ({ ...tile, height: 0 })),
        ...tiles('wdeep', 20, 1).map((tile) => ({ ...tile, height: 4 })),
      ],
      [
        { speciesId: 1, naturalLevel: 1, rates: { hill: 1 } },
        { speciesId: 2, naturalLevel: 1, rates: { wdeep: 1 } },
      ],
      10,
      seededRandom(5),
      { ...CONFIG, count: 200 },
    );
    expect(spawns.every(({ speciesId, r }) => speciesId === r + 1)).toBe(true);
    expect(new Set(spawns.map(({ speciesId }) => speciesId)).size).toBe(2);
  });
});

describe('naturalLevel', () => {
  it.each([
    ['a base de uma linha', RUVO, 1],
    ['a primeira evolução', RUVAK, 16],
    ['a evolução final', RUVAROTH, 36],
    ['a base da linha por Vínculo', HUSHLING, 1],
    ['uma evolução sem nível mínimo', ECHOFROST, 21],
  ])('%s', (_label, speciesId, expected) => {
    expect(naturalLevel(speciesId, EVOLUTIONS, CONFIG)).toBe(expected);
  });

  it('soma o intervalo sobre o nível natural da espécie anterior', () => {
    const chain: EvolutionLevel[] = [
      ...EVOLUTIONS,
      { speciesId: RUVAK, evolvedSpeciesId: 50, minLevel: null },
    ];
    expect(naturalLevel(50, chain, CONFIG)).toBe(36);
  });

  it('um ciclo de evoluções editado no painel não trava o servidor', () => {
    const cycle: EvolutionLevel[] = [
      { speciesId: 1, evolvedSpeciesId: 2, minLevel: null },
      { speciesId: 2, evolvedSpeciesId: 1, minLevel: null },
    ];
    expect(naturalLevel(1, cycle, CONFIG)).toBeGreaterThanOrEqual(1);
  });
});

describe('spawnWeight', () => {
  it.each([16, 20, 90])('com o time em %i, é a própria taxa', (average) => {
    expect(spawnWeight(40, 16, average, CONFIG)).toBe(40);
  });

  it.each([
    [15, 20],
    [14, 10],
    [10, 0.625],
  ])('com o time em %i, a taxa 40 vira %f', (average, weight) => {
    expect(spawnWeight(40, 16, average, CONFIG)).toBeCloseTo(weight);
  });

  it('funciona com uma média quebrada', () => {
    expect(spawnWeight(40, 16, 15.5, CONFIG)).toBeCloseTo(40 * 0.5 ** 0.5);
  });

  it('nunca chega a zero, por maior que seja a distância', () => {
    expect(spawnWeight(1, 100, 1, CONFIG)).toBeGreaterThan(0);
  });

  it('taxa 0 continua 0', () => {
    expect(spawnWeight(0, 16, 10, CONFIG)).toBe(0);
    expect(spawnWeight(0, 16, 20, CONFIG)).toBe(0);
  });
});

describe('wildLevel', () => {
  it.each([
    ['Ruvak, time 10', 16, 10, 10, 20],
    ['Ruvak, time 20', 16, 20, 14, 24],
    ['Ruvak, time 40', 16, 40, 29, 39],
    ['Ruvo, time 40', 1, 40, 25, 35],
    ['Ruvaroth, time 30', 36, 30, 30, 40],
    ['Ruvaroth, time 40', 36, 40, 34, 44],
  ])('%s', (_label, natural, average, lowest, highest) => {
    expect(wildLevel(natural, average, CONFIG, ALWAYS_LOW)).toBe(lowest);
    expect(wildLevel(natural, average, CONFIG, ALWAYS_HIGH)).toBe(highest);
  });

  it('não fica abaixo de 1: Ruvo com o time 5 vai de 1 a 9', () => {
    expect(wildLevel(1, 5, CONFIG, ALWAYS_LOW)).toBe(1);
    expect(wildLevel(1, 5, CONFIG, ALWAYS_HIGH)).toBe(9);
  });

  it('não passa de 100', () => {
    expect(wildLevel(90, 100, CONFIG, ALWAYS_HIGH)).toBe(100);
  });

  it('todo nível da faixa pode sair', () => {
    const random = seededRandom(1);
    const levels = new Set(
      Array.from({ length: 2000 }, () => wildLevel(16, 10, CONFIG, random)),
    );
    expect([...levels].sort((a, b) => a - b)).toEqual([
      10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
    ]);
  });
});

describe('rollSpawns', () => {
  const SEEDLET: SpawnSpecies = {
    speciesId: 7,
    naturalLevel: 1,
    rates: { boreal: 100, mountain: 5 },
  };
  const NILU: SpawnSpecies = {
    speciesId: 4,
    naturalLevel: 1,
    rates: { wshallow: 100 },
  };

  it('devolve a quantidade da configuração, com ids de 1 em diante', () => {
    const spawns = roll(
      tiles('boreal', 50),
      [SEEDLET],
      10,
      seededRandom(1),
      CONFIG,
    );
    expect(spawns).toHaveLength(CONFIG.count);
    expect(spawns.map(({ id }) => id)).toEqual(
      Array.from({ length: CONFIG.count }, (_, index) => index + 1),
    );
  });

  describe('em grupos, com a configuração do jogo (wild-herds/02)', () => {
    const map = generateMap(4321);
    const everywhere: Partial<Record<MapTile['biome'], number>> = {
      temperate: 10,
      boreal: 10,
      stone: 10,
      hill: 10,
      mountain: 10,
      desert: 10,
      beach: 10,
      wshallow: 10,
    };
    const solo: SpawnSpecies = {
      speciesId: 1,
      naturalLevel: 1,
      rates: everywhere,
    };
    const flock: SpawnSpecies = {
      speciesId: 2,
      naturalLevel: 1,
      rates: everywhere,
      herd: { min: 3, max: 3 },
    };

    it('põe 1 selvagem a cada 30 hexágonos onde algum nasce, longe do início', () => {
      const spawns = rollSpawns(
        map.tiles,
        [solo],
        10,
        map.start,
        seededRandom(31),
      );
      const eligible = map.tiles.filter(
        (tile) => tile.biome !== 'wdeep' && hexDistance(tile, map.start) > 8,
      ).length;
      expect(spawns).toHaveLength(Math.round(eligible / 30));
      expect(spawns.length).toBeGreaterThan(150);
      expect(spawns.length).toBeLessThan(260);
      for (const spawn of spawns) {
        expect(hexDistance(spawn, map.start)).toBeGreaterThan(8);
      }
    });

    it('afasta quem anda sozinho em pelo menos 4 hexágonos', () => {
      const spawns = rollSpawns(
        map.tiles,
        [solo],
        10,
        map.start,
        seededRandom(32),
      );
      for (const [index, a] of spawns.entries()) {
        for (const b of spawns.slice(index + 1)) {
          expect(hexDistance(a, b)).toBeGreaterThanOrEqual(4);
        }
      }
    });

    it('junta o bando em hexágonos vizinhos da mesma zona, um por hexágono', () => {
      const spawns = rollSpawns(
        map.tiles,
        [flock],
        10,
        map.start,
        seededRandom(33),
      );
      const zoneOf = new Map(
        map.tiles.map((tile) => [hexKey(tile), tile.zone ?? tile.biome]),
      );
      expect(new Set(spawns.map(hexKey)).size).toBe(spawns.length);
      const near = (a: MapSpawn, b: MapSpawn) => hexDistance(a, b) < 4;
      const seen = new Set<number>();
      const sizes: number[] = [];
      for (const first of spawns) {
        if (seen.has(first.id)) continue;
        const group = [first];
        seen.add(first.id);
        for (let index = 0; index < group.length; index++) {
          for (const other of spawns) {
            if (!seen.has(other.id) && near(group[index]!, other)) {
              seen.add(other.id);
              group.push(other);
            }
          }
        }
        sizes.push(group.length);
        expect(new Set(group.map((one) => zoneOf.get(hexKey(one)))).size).toBe(
          1,
        );
      }
      expect(sizes.every((size) => size <= 3)).toBe(true);
      expect(sizes.filter((size) => size === 3).length).toBeGreaterThan(
        sizes.length / 2,
      );
    });

    it('com o afastamento do jogo, cada hexágono tem no máximo um selvagem', () => {
      const spawns = rollSpawns(
        tiles('boreal', 50),
        [SEEDLET],
        10,
        FAR,
        seededRandom(34),
      );
      expect(new Set(spawns.map(hexKey)).size).toBe(spawns.length);
    });
  });

  it('todo Ecobeast fica em um hexágono do mapa', () => {
    const map = tiles('boreal', 10, 3);
    const keys = new Set(map.map(({ q, r }) => `${q},${r}`));
    const spawns = roll(map, [SEEDLET], 10, seededRandom(2), CONFIG);
    expect(spawns.every(({ q, r }) => keys.has(`${q},${r}`))).toBe(true);
  });

  it('o nível sai da regra do selvagem, com o nível natural da espécie', () => {
    const ruvak: SpawnSpecies = {
      speciesId: RUVAK,
      naturalLevel: 16,
      rates: { temperate: 100 },
    };
    const spawns = roll(
      tiles('temperate', 20),
      [ruvak],
      10,
      seededRandom(3),
      CONFIG,
    );
    expect(spawns.every(({ level }) => level >= 10 && level <= 20)).toBe(true);
    expect(new Set(spawns.map(({ level }) => level)).size).toBe(11);
  });

  it('a chance por hexágono segue a taxa, entre biomas do mesmo tamanho', () => {
    const species: SpawnSpecies = {
      speciesId: 1,
      naturalLevel: 1,
      rates: { temperate: 100, stone: 10 },
    };
    const map = [...tiles('temperate', 100, 0), ...tiles('stone', 100, 1)];
    const spawns = roll(map, [species], 10, seededRandom(4), {
      ...CONFIG,
      count: 110_000,
    });
    const ratio =
      count(spawns, ({ r }) => r === 0) / count(spawns, ({ r }) => r === 1);
    expect(ratio).toBeGreaterThan(9.5);
    expect(ratio).toBeLessThan(10.5);
  });

  it('um bioma com o dobro de hexágonos recebe o dobro de Ecobeasts', () => {
    const species: SpawnSpecies = {
      speciesId: 1,
      naturalLevel: 1,
      rates: { temperate: 50, stone: 50 },
    };
    const map = [...tiles('temperate', 200, 0), ...tiles('stone', 100, 1)];
    const spawns = roll(map, [species], 10, seededRandom(5), {
      ...CONFIG,
      count: 60_000,
    });
    const ratio =
      count(spawns, ({ r }) => r === 0) / count(spawns, ({ r }) => r === 1);
    expect(ratio).toBeGreaterThan(1.9);
    expect(ratio).toBeLessThan(2.1);
  });

  it('a mesma espécie aparece na mesma proporção, com ou sem concorrente', () => {
    const seedlet: SpawnSpecies = {
      speciesId: 1,
      naturalLevel: 1,
      rates: { temperate: 100, stone: 10 },
    };
    const rival: SpawnSpecies = {
      speciesId: 2,
      naturalLevel: 1,
      rates: { stone: 90 },
    };
    const map = [...tiles('temperate', 100, 0), ...tiles('stone', 100, 1)];
    const spawns = roll(map, [seedlet, rival], 10, seededRandom(6), {
      ...CONFIG,
      count: 200_000,
    }).filter(({ speciesId }) => speciesId === 1);
    const ratio =
      count(spawns, ({ r }) => r === 0) / count(spawns, ({ r }) => r === 1);
    expect(ratio).toBeGreaterThan(9.5);
    expect(ratio).toBeLessThan(10.5);
  });

  it('dentro do bioma, a espécie sai pela parte dela na soma das taxas', () => {
    const strong: SpawnSpecies = {
      speciesId: 1,
      naturalLevel: 1,
      rates: { boreal: 100 },
    };
    const weak: SpawnSpecies = {
      speciesId: 2,
      naturalLevel: 1,
      rates: { boreal: 50 },
    };
    const spawns = roll(
      tiles('boreal', 30),
      [strong, weak],
      10,
      seededRandom(7),
      { ...CONFIG, count: 30_000 },
    );
    const share = count(spawns, ({ speciesId }) => speciesId === 1) / 30_000;
    expect(share).toBeGreaterThan(0.65);
    expect(share).toBeLessThan(0.68);
  });

  it('o nível do time abaixo do natural deixa a evolução rara', () => {
    const base: SpawnSpecies = {
      speciesId: RUVO,
      naturalLevel: 1,
      rates: { temperate: 40 },
    };
    const evolved: SpawnSpecies = {
      speciesId: RUVAK,
      naturalLevel: 16,
      rates: { temperate: 40 },
    };
    const share = (average: number) =>
      count(
        roll(
          tiles('temperate', 30),
          [base, evolved],
          average,
          seededRandom(8),
          { ...CONFIG, count: 64_000 },
        ),
        ({ speciesId }) => speciesId === RUVAK,
      ) / 64_000;
    expect(share(10)).toBeGreaterThan(0.01);
    expect(share(10)).toBeLessThan(0.02);
    expect(share(20)).toBeGreaterThan(0.48);
    expect(share(20)).toBeLessThan(0.52);
  });

  it('dois Ecobeasts podem cair no mesmo hexágono', () => {
    const spawns = roll(
      tiles('boreal', 5),
      [SEEDLET],
      10,
      seededRandom(9),
      CONFIG,
    );
    expect(new Set(spawns.map(({ q }) => q)).size).toBeLessThan(spawns.length);
  });

  it('ninguém nasce onde não tem taxa', () => {
    const spawns = roll(
      [...tiles('boreal', 50, 0), ...tiles('wshallow', 50, 1)],
      [SEEDLET, NILU],
      10,
      seededRandom(10),
      CONFIG,
    );
    const inWrongPlace = spawns.filter(
      ({ speciesId, r }) =>
        (speciesId === SEEDLET.speciesId && r === 1) ||
        (speciesId === NILU.speciesId && r === 0),
    );
    expect(inWrongPlace).toEqual([]);
  });

  describe('por zona (biome-zones/01)', () => {
    const woods = (r: number): MapTile[] =>
      tiles('temperate', 100, r).map((tile) => ({
        ...tile,
        zone: 'temperate_woods',
      }));
    const ratioOf = (spawns: { r: number }[]): number =>
      count(spawns, ({ r }) => r === 1) / count(spawns, ({ r }) => r === 0);

    it('sem exceção, a zona tem a mesma chance da Comum', () => {
      const species: SpawnSpecies = {
        speciesId: 1,
        naturalLevel: 1,
        rates: { temperate: 50 },
      };
      const spawns = roll(
        [...tiles('temperate', 100, 0), ...woods(1)],
        [species],
        10,
        seededRandom(21),
        { ...CONFIG, count: 60_000 },
      );
      expect(ratioOf(spawns)).toBeGreaterThan(0.95);
      expect(ratioOf(spawns)).toBeLessThan(1.05);
    });

    it('com 200%, a espécie nasce o dobro na zona', () => {
      const species: SpawnSpecies = {
        speciesId: 1,
        naturalLevel: 1,
        rates: { temperate: 50 },
        zoneRates: { temperate_woods: 200 },
      };
      const spawns = roll(
        [...tiles('temperate', 100, 0), ...woods(1)],
        [species],
        10,
        seededRandom(22),
        { ...CONFIG, count: 90_000 },
      );
      expect(ratioOf(spawns)).toBeGreaterThan(1.9);
      expect(ratioOf(spawns)).toBeLessThan(2.1);
    });

    it('com 0%, a espécie não nasce na zona', () => {
      const banned: SpawnSpecies = {
        speciesId: 1,
        naturalLevel: 1,
        rates: { temperate: 50 },
        zoneRates: { temperate_woods: 0 },
      };
      const other: SpawnSpecies = {
        speciesId: 2,
        naturalLevel: 1,
        rates: { temperate: 50 },
      };
      const spawns = roll(
        [...tiles('temperate', 50, 0), ...woods(1)],
        [banned, other],
        10,
        seededRandom(23),
        CONFIG,
      );
      expect(
        spawns.filter(({ speciesId, r }) => speciesId === 1 && r === 1),
      ).toEqual([]);
      expect(spawns.some(({ r }) => r === 1)).toBe(true);
    });
  });

  it('taxa 0 no banco é o mesmo que não ter linha', () => {
    const species: SpawnSpecies = {
      speciesId: 1,
      naturalLevel: 1,
      rates: { temperate: 0, stone: 10 },
    };
    const spawns = roll(
      [...tiles('temperate', 50, 0), ...tiles('stone', 50, 1)],
      [species],
      10,
      seededRandom(11),
      CONFIG,
    );
    expect(spawns.every(({ r }) => r === 1)).toBe(true);
  });

  it('nenhum Seedlet nasce na água de um mapa gerado, ilhas à parte', () => {
    const map = generateMap(1234);
    const spawns = roll(map.tiles, [SEEDLET, NILU], 10, seededRandom(12), {
      ...CONFIG,
      count: 5000,
    });
    const byKey = new Map(
      map.tiles.map((tile) => [`${tile.q},${tile.r}`, tile]),
    );
    const eluBiomes = new Set(
      spawns
        .filter(({ speciesId }) => speciesId === SEEDLET.speciesId)
        .map(({ q, r }) => byKey.get(`${q},${r}`)!.biome),
    );
    expect([...eluBiomes].sort()).toEqual(['boreal', 'mountain']);
  });

  it('sem nenhuma taxa, o mapa nasce vazio', () => {
    const none: SpawnSpecies = { speciesId: 1, naturalLevel: 1, rates: {} };
    expect(
      roll(tiles('boreal', 5), [none], 10, seededRandom(13), CONFIG),
    ).toEqual([]);
    expect(roll(tiles('boreal', 5), [], 10, ALWAYS_LOW, CONFIG)).toEqual([]);
  });

  it('sem hexágono do bioma da espécie, o mapa nasce vazio', () => {
    expect(
      roll(tiles('stone', 5), [SEEDLET], 10, seededRandom(14), CONFIG),
    ).toEqual([]);
  });

  it('não altera o que recebe', () => {
    const map = tiles('boreal', 5);
    const copy = structuredClone(map);
    roll(map, [SEEDLET], 10, seededRandom(15), CONFIG);
    expect(map).toEqual(copy);
  });

  describe('pela parte do dia (day-phase-spawns/01)', () => {
    it('quem não nasce na parte do dia some, e os outros nascem como antes', () => {
      const map = [...tiles('boreal', 20, 0), ...tiles('wshallow', 20, 1)];
      const spawns = roll(
        map,
        bornIn([SEEDLET, NILU], new Set([NILU.speciesId])),
        10,
        seededRandom(16),
        CONFIG,
      );
      // O alvo só conta os hexágonos onde alguém nasce: metade do mapa.
      expect(spawns).toHaveLength(CONFIG.count / 2);
      expect(new Set(spawns.map(({ speciesId }) => speciesId))).toEqual(
        new Set([NILU.speciesId]),
      );
      expect(new Set(spawns.map(({ r }) => r))).toEqual(new Set([1]));
    });

    it('um bioma só com quem não nasce na parte do dia fica vazio', () => {
      expect(
        roll(
          tiles('boreal', 5),
          bornIn([SEEDLET], new Set()),
          10,
          seededRandom(17),
          CONFIG,
        ),
      ).toEqual([]);
    });

    it('com todos nascendo, o sorteio é o mesmo de antes', () => {
      const map = [...tiles('boreal', 20, 0), ...tiles('wshallow', 20, 1)];
      expect(
        roll(
          map,
          bornIn([SEEDLET, NILU], new Set([SEEDLET.speciesId, NILU.speciesId])),
          10,
          seededRandom(18),
          CONFIG,
        ),
      ).toEqual(roll(map, [SEEDLET, NILU], 10, seededRandom(18), CONFIG));
    });
  });
});
