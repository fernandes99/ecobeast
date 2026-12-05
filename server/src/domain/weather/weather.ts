import { seededRandom } from '../exploration/seeded-random.js';
import { EPOCH_MS } from '../world-clock/world-clock.js';

/** A semente do tempo do mundo (.specs/weather/architecture.md). */
export const WEATHER_SEED = 0x7e3a_51c9;
/** O tempo do primeiro segmento, na EPOCH_MS: Limpo. */
export const FIRST_WEATHER_ID = 1;
/** A troca de um tempo para o outro, centrada na fronteira. */
export const FADE_MS = 120_000;

export interface WeatherRow {
  id: number;
  slug: string;
  elementId: number | null;
  bonusPercent: number;
  nightWeatherId: number | null;
  minSeconds: number;
  maxSeconds: number;
}

export interface WeatherTransition {
  fromWeatherId: number;
  toWeatherId: number;
  weight: number;
}

export interface WeatherBiomeVariant {
  weatherId: number;
  biomeSlug: string;
  shownWeatherId: number;
}

export interface WeatherTable {
  weathers: Map<number, WeatherRow>;
  transitions: Map<number, WeatherTransition[]>;
  variants: Map<string, number>;
}

export interface WeatherSegment {
  index: number;
  weatherId: number;
  startMs: number;
  durationMs: number;
}

export function weatherTable(
  weathers: readonly WeatherRow[],
  transitions: readonly WeatherTransition[],
  variants: readonly WeatherBiomeVariant[],
): WeatherTable {
  const byFrom = new Map<number, WeatherTransition[]>();
  const sorted = [...transitions].sort(
    (a, b) =>
      a.fromWeatherId - b.fromWeatherId || a.toWeatherId - b.toWeatherId,
  );
  for (const transition of sorted) {
    const list = byFrom.get(transition.fromWeatherId) ?? [];
    list.push(transition);
    byFrom.set(transition.fromWeatherId, list);
  }
  return {
    weathers: new Map(weathers.map((weather) => [weather.id, weather])),
    transitions: byFrom,
    variants: new Map(
      variants.map((variant) => [
        variantKey(variant.weatherId, variant.biomeSlug),
        variant.shownWeatherId,
      ]),
    ),
  };
}

const variantKey = (weatherId: number, biomeSlug: string) =>
  `${weatherId}:${biomeSlug}`;

function roll(index: number, salt: number): number {
  return seededRandom(
    WEATHER_SEED ^
      Math.imul(index + 1, 0x9e37_79b1) ^
      Math.imul(salt, 0x85eb_ca6b),
  )();
}

function durationOf(
  index: number,
  weatherId: number,
  table: WeatherTable,
): number {
  const weather = table.weathers.get(weatherId);
  const min = weather?.minSeconds ?? 300;
  const max = Math.max(min, weather?.maxSeconds ?? min);
  return (min + Math.floor(roll(index, 0) * (max - min + 1))) * 1000;
}

function firstSegment(table: WeatherTable): WeatherSegment {
  return {
    index: 0,
    weatherId: FIRST_WEATHER_ID,
    startMs: EPOCH_MS,
    durationMs: durationOf(0, FIRST_WEATHER_ID, table),
  };
}

/** O segmento depois de `segment`: o tempo sorteado pelo peso entre as transições dele. */
export function nextSegment(
  segment: WeatherSegment,
  table: WeatherTable,
): WeatherSegment {
  const options = table.transitions.get(segment.weatherId) ?? [];
  const total = options.reduce((sum, { weight }) => sum + weight, 0);
  let weatherId = segment.weatherId;
  let pick = roll(segment.index, 1) * total;
  for (const option of options) {
    pick -= option.weight;
    if (pick < 0) {
      weatherId = option.toWeatherId;
      break;
    }
  }
  const index = segment.index + 1;
  return {
    index,
    weatherId,
    startMs: segment.startMs + segment.durationMs,
    durationMs: durationOf(index, weatherId, table),
  };
}

export interface WeatherWindow {
  /** O segmento de antes; no segmento 0, ele mesmo. */
  previous: WeatherSegment;
  current: WeatherSegment;
}

/**
 * O segmento do tempo do mundo que contém `nowMs` e o de antes, andando desde a
 * EPOCH_MS ou desde `from`, achado antes deste instante com a mesma tabela.
 */
export function worldWindowAt(
  nowMs: number,
  table: WeatherTable,
  from?: WeatherWindow,
): WeatherWindow {
  let window: WeatherWindow;
  if (from && from.current.startMs <= nowMs) {
    window = from;
  } else {
    const first = firstSegment(table);
    window = { previous: first, current: first };
  }
  while (window.current.startMs + window.current.durationMs <= nowMs) {
    window = {
      previous: window.current,
      current: nextSegment(window.current, table),
    };
  }
  return window;
}

/** O segmento do tempo do mundo que contém `nowMs`. */
export function worldSegmentAt(
  nowMs: number,
  table: WeatherTable,
  from?: WeatherSegment,
): WeatherSegment {
  const window = from ? { previous: from, current: from } : undefined;
  return worldWindowAt(nowMs, table, window).current;
}

const MAP_BIOME_ALIASES: Record<string, string> = {
  glacier: 'snow',
  lshallow: 'wshallow',
  ldeep: 'wdeep',
};

/** O bioma de `biomes` que traduz o tempo num bioma do mapa. */
export function weatherBiomeOf(mapBiome: string): string {
  return MAP_BIOME_ALIASES[mapBiome] ?? mapBiome;
}

/** O tempo que aparece: primeiro a variante do bioma, depois a da noite. */
export function shownWeatherId(
  worldWeatherId: number,
  mapBiome: string,
  phaseSlug: string,
  table: WeatherTable,
): number {
  const byBiome =
    table.variants.get(variantKey(worldWeatherId, weatherBiomeOf(mapBiome))) ??
    worldWeatherId;
  if (phaseSlug !== 'night') return byBiome;
  return table.weathers.get(byBiome)?.nightWeatherId ?? byBiome;
}

/** Os biomas de `biomes` que traduzem algum tempo. */
export function variantBiomeSlugs(table: WeatherTable): Set<string> {
  return new Set(
    [...table.variants.keys()].map((key) => key.slice(key.indexOf(':') + 1)),
  );
}

/**
 * Os hexágonos cujo bioma traduz algum tempo, pela chave `q,r`, com o bioma do mapa.
 * Os outros não mudam o tempo e ficam de fora, para a exploração guardar pouco.
 */
export function weatherBiomeHexes(
  tiles: readonly { q: number; r: number; biome: string }[],
  table: WeatherTable,
  key: (tile: { q: number; r: number }) => string,
): Map<string, string> {
  const slugs = variantBiomeSlugs(table);
  return new Map(
    tiles
      .filter(({ biome }) => slugs.has(weatherBiomeOf(biome)))
      .map((tile) => [key(tile), tile.biome]),
  );
}
