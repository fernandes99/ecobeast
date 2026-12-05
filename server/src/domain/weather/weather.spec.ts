import { EPOCH_MS } from '../world-clock/world-clock.js';
import {
  FADE_MS,
  type WeatherTable,
  nextSegment,
  shownWeatherId,
  weatherBiomeHexes,
  weatherBiomeOf,
  weatherTable,
  worldSegmentAt,
  worldWindowAt,
} from './weather.js';

const CLEAR = 1;
const CLOUDY = 2;
const SUNNY = 3;
const RAIN = 4;
const STORM = 5;
const SNOW = 6;
const FOG = 7;
const GALE = 8;
const SANDSTORM = 9;

const row = (
  id: number,
  slug: string,
  min = 300,
  max = 1200,
  nightWeatherId: number | null = null,
) => ({
  id,
  slug,
  elementId: null,
  bonusPercent: 0,
  nightWeatherId,
  minSeconds: min,
  maxSeconds: max,
});

const TABLE: WeatherTable = weatherTable(
  [
    row(CLEAR, 'clear'),
    row(CLOUDY, 'cloudy'),
    row(SUNNY, 'sunny', 300, 1200, CLEAR),
    row(RAIN, 'rain'),
    row(STORM, 'storm', 300, 900),
    row(SNOW, 'snow'),
    row(FOG, 'fog', 300, 900),
    row(GALE, 'gale', 300, 900),
    row(SANDSTORM, 'sandstorm'),
  ],
  [
    [CLEAR, CLOUDY, 40],
    [CLEAR, SUNNY, 35],
    [CLEAR, GALE, 15],
    [CLEAR, FOG, 10],
    [CLOUDY, CLEAR, 35],
    [CLOUDY, RAIN, 40],
    [CLOUDY, FOG, 15],
    [CLOUDY, GALE, 10],
    [SUNNY, CLEAR, 100],
    [RAIN, CLOUDY, 70],
    [RAIN, STORM, 30],
    [STORM, RAIN, 100],
    [FOG, CLEAR, 50],
    [FOG, CLOUDY, 50],
    [GALE, CLEAR, 60],
    [GALE, CLOUDY, 40],
  ].map(([fromWeatherId, toWeatherId, weight]) => ({
    fromWeatherId: fromWeatherId!,
    toWeatherId: toWeatherId!,
    weight: weight!,
  })),
  [
    { weatherId: RAIN, biomeSlug: 'snow', shownWeatherId: SNOW },
    { weatherId: STORM, biomeSlug: 'snow', shownWeatherId: SNOW },
    { weatherId: RAIN, biomeSlug: 'desert', shownWeatherId: CLOUDY },
    { weatherId: STORM, biomeSlug: 'desert', shownWeatherId: SANDSTORM },
    { weatherId: GALE, biomeSlug: 'desert', shownWeatherId: SANDSTORM },
  ],
);

const DAY_MS = 24 * 60 * 60 * 1000;

function segmentsOver(ms: number) {
  const segments = [worldSegmentAt(EPOCH_MS, TABLE)];
  while (segments.at(-1)!.startMs < EPOCH_MS + ms) {
    segments.push(nextSegment(segments.at(-1)!, TABLE));
  }
  return segments;
}

describe('worldSegmentAt', () => {
  it('começa em Limpo na EPOCH_MS', () => {
    const first = worldSegmentAt(EPOCH_MS, TABLE);
    expect(first).toMatchObject({
      index: 0,
      weatherId: CLEAR,
      startMs: EPOCH_MS,
    });
  });

  it('o mesmo instante dá sempre o mesmo segmento, com ou sem o atalho', () => {
    const now = EPOCH_MS + 200 * DAY_MS + 12_345;
    const cold = worldSegmentAt(now, TABLE);
    const hint = worldSegmentAt(now - 3 * DAY_MS, TABLE);
    expect(worldSegmentAt(now, TABLE)).toEqual(cold);
    expect(worldSegmentAt(now, TABLE, hint)).toEqual(cold);
    expect(cold.startMs).toBeLessThanOrEqual(now);
    expect(cold.startMs + cold.durationMs).toBeGreaterThan(now);
  });

  it('um atalho depois do instante é ignorado', () => {
    const now = EPOCH_MS + 10 * DAY_MS;
    const later = worldSegmentAt(now + DAY_MS, TABLE);
    expect(worldSegmentAt(now, TABLE, later)).toEqual(
      worldSegmentAt(now, TABLE),
    );
  });

  it('antes da EPOCH_MS devolve o primeiro segmento', () => {
    expect(worldSegmentAt(EPOCH_MS - 5000, TABLE).index).toBe(0);
  });
});

describe('a escada em 30 dias de jogo reais', () => {
  const segments = segmentsOver(30 * DAY_MS);

  it('a Chuva só vem do Nublado e a Tempestade só da Chuva', () => {
    for (let i = 1; i < segments.length; i++) {
      const [before, after] = [segments[i - 1]!, segments[i]!];
      if (after.weatherId === RAIN) {
        expect([CLOUDY, STORM]).toContain(before.weatherId);
      }
      if (after.weatherId === STORM) expect(before.weatherId).toBe(RAIN);
      expect(after.weatherId).not.toBe(before.weatherId);
      expect(after.startMs).toBe(before.startMs + before.durationMs);
    }
  });

  it('cada duração fica entre o mínimo e o máximo do tempo', () => {
    for (const segment of segments) {
      const weather = TABLE.weathers.get(segment.weatherId)!;
      expect(segment.durationMs).toBeGreaterThanOrEqual(
        weather.minSeconds * 1000,
      );
      expect(segment.durationMs).toBeLessThanOrEqual(weather.maxSeconds * 1000);
      expect(segment.durationMs % 1000).toBe(0);
    }
  });

  it('todos os tempos do mundo aparecem, e nenhum só de bioma', () => {
    const seen = new Set(segments.map(({ weatherId }) => weatherId));
    for (const id of [CLEAR, CLOUDY, SUNNY, RAIN, STORM, FOG, GALE]) {
      expect(seen).toContain(id);
    }
    expect(seen).not.toContain(SNOW);
    expect(seen).not.toContain(SANDSTORM);
  });

  it('a troca cabe na menor duração', () => {
    expect(FADE_MS).toBe(120_000);
    expect(
      Math.min(...segments.map(({ durationMs }) => durationMs)),
    ).toBeGreaterThanOrEqual(FADE_MS);
  });
});

describe('worldWindowAt', () => {
  it('traz o segmento de antes, e no 0 o próprio', () => {
    const first = worldWindowAt(EPOCH_MS, TABLE);
    expect(first.previous).toEqual(first.current);
    const now = EPOCH_MS + 3 * DAY_MS;
    const window = worldWindowAt(now, TABLE);
    expect(window.current.index).toBe(window.previous.index + 1);
    expect(window.previous.startMs + window.previous.durationMs).toBe(
      window.current.startMs,
    );
    expect(worldWindowAt(now + 1, TABLE, window)).toEqual(
      worldWindowAt(now + 1, TABLE),
    );
  });
});

describe('nextSegment', () => {
  it('um tempo sem transição fica nele mesmo', () => {
    const lonely = weatherTable([row(CLEAR, 'clear')], [], []);
    const first = worldSegmentAt(EPOCH_MS, lonely);
    expect(nextSegment(first, lonely).weatherId).toBe(CLEAR);
  });
});

describe('shownWeatherId', () => {
  it('a Chuva vira Neve na Neve e na Geleira, e Nublado no Deserto', () => {
    expect(shownWeatherId(RAIN, 'snow', 'afternoon', TABLE)).toBe(SNOW);
    expect(shownWeatherId(RAIN, 'glacier', 'afternoon', TABLE)).toBe(SNOW);
    expect(shownWeatherId(RAIN, 'desert', 'afternoon', TABLE)).toBe(CLOUDY);
    expect(shownWeatherId(RAIN, 'temperate', 'afternoon', TABLE)).toBe(RAIN);
  });

  it('a Ventania e a Tempestade viram Tempestade de areia no Deserto', () => {
    expect(shownWeatherId(GALE, 'desert', 'morning', TABLE)).toBe(SANDSTORM);
    expect(shownWeatherId(STORM, 'desert', 'morning', TABLE)).toBe(SANDSTORM);
    expect(shownWeatherId(GALE, 'volcano', 'morning', TABLE)).toBe(GALE);
  });

  it('o Ensolarado vira Limpo só à noite', () => {
    expect(shownWeatherId(SUNNY, 'temperate', 'night', TABLE)).toBe(CLEAR);
    expect(shownWeatherId(SUNNY, 'temperate', 'dusk', TABLE)).toBe(SUNNY);
  });

  it('um tempo que não existe no catálogo fica como está', () => {
    expect(shownWeatherId(99, 'snow', 'night', TABLE)).toBe(99);
  });
});

describe('weatherBiomeOf', () => {
  it('leva os biomas que não estão em `biomes` para um que está', () => {
    expect(weatherBiomeOf('glacier')).toBe('snow');
    expect(weatherBiomeOf('lshallow')).toBe('wshallow');
    expect(weatherBiomeOf('ldeep')).toBe('wdeep');
    expect(weatherBiomeOf('desert')).toBe('desert');
  });
});

describe('weatherBiomeHexes', () => {
  it('guarda só os hexágonos que traduzem algum tempo', () => {
    const tiles = [
      { q: 0, r: 0, biome: 'temperate' },
      { q: 1, r: 0, biome: 'glacier' },
      { q: 2, r: 0, biome: 'desert' },
      { q: 3, r: 0, biome: 'volcano' },
    ];
    const hexes = weatherBiomeHexes(tiles, TABLE, ({ q, r }) => `${q},${r}`);
    expect([...hexes]).toEqual([
      ['1,0', 'glacier'],
      ['2,0', 'desert'],
    ]);
  });
});
