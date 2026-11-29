import type { Random } from '../battle/types.js';
import { flatCenter } from '../islands/hex-pixels.js';
import { type HexCoord, hexKey } from './hex.js';
import { DEFAULT_MAP_CONFIG, type MapConfig } from './map-config.js';
import {
  type Biome,
  type GeneratedMap,
  generateMap,
  isLava,
  type MapTile,
} from './map-generator.js';
import { rockHexes } from './map-rocks.js';
import type { MapSpawn, SpawnSpecies } from './spawns.js';

/**
 * As paisagens da apresentação do mapa sorteado (explore-intro/01): mundos de verdade do
 * gerador, por seeds fixas, recortados numa janela que a câmera atravessa na diagonal.
 */

/** A janela de dentro, a que a câmera atravessa, em colunas e linhas da tela. */
export const SHOWCASE_COLS = 20;
export const SHOWCASE_ROWS = 48;
/** A borda do recorte vira cachoeira ou paredão no desenho, então fica longe da câmera. */
export const SHOWCASE_MARGIN = 6;
export const SHOWCASE_CREATURES = 4;
/** Os passeantes ficam perto da diagonal da janela, por onde a câmera passa. */
const DIAGONAL_REACH = 200;

const CLIMATE_TEMPERATE = 1;
const CLIMATE_COLD = 2;
const CLIMATE_HOT = 3;

export type ShowcaseSlug =
  'plains' | 'ocean' | 'forest' | 'desert' | 'mountain' | 'snow' | 'volcano';

/** O canto de cima à esquerda da janela de dentro, em coordenadas de tela. */
export interface ShowcaseWindow {
  col: number;
  row: number;
}

export interface Showcase {
  slug: ShowcaseSlug;
  title: string;
  seed: number;
  config: Partial<MapConfig>;
  /** O slug da parte do dia (`day_phases`). */
  dayPart: string;
  window: ShowcaseWindow;
}

/** Os ajustes do gerador de cada paisagem, que o script de busca também usa. */
export const SHOWCASE_CONFIGS: Record<ShowcaseSlug, Partial<MapConfig>> = {
  plains: {
    climate: CLIMATE_TEMPERATE,
    volcanoChance: 0,
    volcanoIslandChance: 0,
  },
  ocean: {
    climate: CLIMATE_TEMPERATE,
    volcanoChance: 0,
    volcanoIslandChance: 0,
  },
  forest: { climate: CLIMATE_COLD, glacierChance: 0 },
  desert: { climate: CLIMATE_HOT, volcanoChance: 0, volcanoIslandChance: 0 },
  mountain: {
    climate: CLIMATE_TEMPERATE,
    volcanoChance: 0,
    volcanoIslandChance: 0,
  },
  snow: { climate: CLIMATE_COLD, glacierChance: 1, glacierLakeChance: 1 },
  volcano: { climate: CLIMATE_TEMPERATE, volcanoIslandChance: 1 },
};

/** As seeds e as janelas saem do script `map-showcase-search.spec.ts`. */
export const SHOWCASES: Showcase[] = [
  {
    slug: 'plains',
    title: 'Planície',
    seed: 18,
    config: SHOWCASE_CONFIGS.plains,
    dayPart: 'morning',
    window: { col: -21, row: -24 },
  },
  {
    slug: 'ocean',
    title: 'Oceano e Praia',
    seed: 17,
    config: SHOWCASE_CONFIGS.ocean,
    dayPart: 'afternoon',
    window: { col: 9, row: 1 },
  },
  {
    slug: 'forest',
    title: 'Floresta',
    seed: 11,
    config: SHOWCASE_CONFIGS.forest,
    dayPart: 'night',
    window: { col: -14, row: -41 },
  },
  {
    slug: 'desert',
    title: 'Deserto',
    seed: 36,
    config: SHOWCASE_CONFIGS.desert,
    dayPart: 'afternoon',
    window: { col: -18, row: -52 },
  },
  {
    slug: 'mountain',
    title: 'Montanha',
    seed: 35,
    config: SHOWCASE_CONFIGS.mountain,
    dayPart: 'dusk',
    window: { col: -1, row: -15 },
  },
  {
    slug: 'snow',
    title: 'Neve e Geleira',
    seed: 27,
    config: SHOWCASE_CONFIGS.snow,
    dayPart: 'morning',
    window: { col: -29, row: -30 },
  },
  {
    slug: 'volcano',
    title: 'Vulcão',
    seed: 24,
    config: SHOWCASE_CONFIGS.volcano,
    dayPart: 'night',
    window: { col: -8, row: -42 },
  },
];

export function showcaseConfig(config: Partial<MapConfig>): MapConfig {
  return { ...DEFAULT_MAP_CONFIG, ...config };
}

/** A coluna e a linha na tela: as linhas ímpares ficam meio hexágono à direita. */
export function screenCell({ q, r }: HexCoord): ShowcaseWindow {
  return { col: q + Math.floor(r / 2), row: r };
}

export function inWindow(
  coord: HexCoord,
  window: ShowcaseWindow,
  margin = 0,
): boolean {
  const { col, row } = screenCell(coord);
  return (
    col >= window.col - margin &&
    col < window.col + SHOWCASE_COLS + margin &&
    row >= window.row - margin &&
    row < window.row + SHOWCASE_ROWS + margin
  );
}

/** Quantos hexágonos de cada bioma há na janela de dentro. */
export type BiomeCounts = Partial<Record<Biome, number>>;

export function countBiomes(tiles: readonly MapTile[]): BiomeCounts {
  const counts: BiomeCounts = {};
  for (const { biome } of tiles) counts[biome] = (counts[biome] ?? 0) + 1;
  return counts;
}

const AREA = SHOWCASE_COLS * SHOWCASE_ROWS;

function share(counts: BiomeCounts, ...biomes: Biome[]): number {
  return biomes.reduce((sum, biome) => sum + (counts[biome] ?? 0), 0) / AREA;
}

/**
 * A nota de uma janela para a paisagem: 0 quando ela não mostra o assunto (explore-intro/01
 * RF-02), e quanto maior, melhor. O teste e o script de busca usam a mesma conta.
 */
export function showcaseScore(slug: ShowcaseSlug, counts: BiomeCounts): number {
  switch (slug) {
    case 'plains':
      return gate(share(counts, 'temperate'), 0.45);
    case 'forest':
      return gate(share(counts, 'boreal'), 0.45);
    case 'desert':
      return gate(share(counts, 'desert'), 0.4);
    case 'mountain': {
      const peaks = share(counts, 'mountain');
      const high = share(counts, 'mountain', 'hill', 'stone');
      return peaks >= 0.08 && high >= 0.3 ? peaks * 2 + high : 0;
    }
    case 'ocean': {
      const deep = share(counts, 'wdeep');
      const shallow = share(counts, 'wshallow');
      const beach = share(counts, 'beach');
      const ok = deep >= 0.2 && shallow >= 0.05 && beach >= 0.05 && deep <= 0.6;
      return ok ? beach + shallow + Math.min(deep, 0.4) : 0;
    }
    case 'snow': {
      const glacier = counts.glacier ?? 0;
      const snow = share(counts, 'snow');
      return glacier >= 20 && snow >= 0.25 ? glacier / AREA + snow : 0;
    }
    case 'volcano': {
      const lava = share(counts, 'lshallow', 'ldeep');
      const cone = share(counts, 'volcano');
      const sea = share(counts, 'beach', 'wshallow', 'wdeep');
      return lava >= 0.05 && cone >= 0.25 && sea >= 0.1
        ? lava * 4 + Math.min(cone, 0.5) + Math.min(sea, 0.3)
        : 0;
    }
  }
}

function gate(value: number, minimum: number): number {
  return value >= minimum ? value : 0;
}

export function generateShowcase(showcase: Showcase): GeneratedMap {
  return generateMap(showcase.seed, showcaseConfig(showcase.config));
}

/** Os hexágonos da janela de dentro. */
export function windowTiles<T extends HexCoord>(
  tiles: readonly T[],
  window: ShowcaseWindow,
): T[] {
  return tiles.filter((tile) => inWindow(tile, window));
}

/**
 * O mapa recortado na janela com a margem: os hexágonos, as peças e as pontes dela, e a
 * chegada no meio da janela.
 */
export function cropShowcase<
  M extends Pick<GeneratedMap, 'start' | 'props' | 'bridges' | 'tiles'>,
>(map: M, window: ShowcaseWindow): M {
  const tiles = map.tiles.filter((tile) =>
    inWindow(tile, window, SHOWCASE_MARGIN),
  );
  const center = {
    col: window.col + Math.floor(SHOWCASE_COLS / 2),
    row: window.row + Math.floor(SHOWCASE_ROWS / 2),
  };
  const start = {
    q: center.col - Math.floor(center.row / 2),
    r: center.row,
  };
  const origin = flatCenter({ q: 0, r: 0 });
  const inside = (x: number, y: number): boolean => {
    const point = { x: x + origin.x, y: y + origin.y };
    return tiles.some((tile) => {
      const c = flatCenter(tile);
      return Math.abs(c.x - point.x) <= 32 && Math.abs(c.y - point.y) <= 21;
    });
  };
  return {
    ...map,
    start,
    tiles,
    props: map.props.filter((prop) => inWindow(prop, window, SHOWCASE_MARGIN)),
    bridges: map.bridges.filter(
      ({ points }) =>
        inside(points[0]!, points[1]!) && inside(points[2]!, points[3]!),
    ),
  };
}

export interface ShowcaseSpecies extends SpawnSpecies {
  /** A raridade é acima de Comum. */
  rare: boolean;
}

/**
 * Até `SHOWCASE_CREATURES` Ecobeasts passeando (explore-intro/01 RF-06), só enfeite:
 * espécies diferentes que nascem nos biomas da janela, na parte do dia dela (`born`),
 * com pelo menos uma rara quando houver, cada uma num hexágono do bioma dela perto da
 * diagonal da janela.
 */
export function showcaseCreatures(
  map: Pick<GeneratedMap, 'props'> & { tiles: readonly MapTile[] },
  window: ShowcaseWindow,
  species: readonly ShowcaseSpecies[],
  born: ReadonlySet<number>,
  random: Random,
): MapSpawn[] {
  const rocks = new Set(map.props.flatMap((prop) => [...rockHexes(prop)]));
  const open = windowTiles(map.tiles, window).filter(
    (tile) =>
      !rocks.has(hexKey(tile)) &&
      !isLava(tile.biome) &&
      nearDiagonal(tile, window),
  );
  const tilesOf = (one: ShowcaseSpecies): MapTile[] =>
    open.filter((tile) => (one.rates[tile.biome] ?? 0) > 0);
  const candidates = species.filter(
    (one) => born.has(one.speciesId) && tilesOf(one).length > 0,
  );
  const picked: ShowcaseSpecies[] = [];
  const rare = candidates.filter((one) => one.rare);
  if (rare.length > 0) picked.push(pickOne(rare, random));
  const rest = candidates.filter((one) => !picked.includes(one));
  while (picked.length < SHOWCASE_CREATURES && rest.length > 0) {
    picked.push(rest.splice(Math.floor(random() * rest.length), 1)[0]!);
  }
  const used = new Set<string>();
  return picked.flatMap((one, index) => {
    const free = tilesOf(one).filter((tile) => !used.has(hexKey(tile)));
    if (free.length === 0) return [];
    const tile = pickOne(free, random);
    used.add(hexKey(tile));
    return [
      {
        id: index + 1,
        speciesId: one.speciesId,
        level: 1,
        q: tile.q,
        r: tile.r,
      },
    ];
  });
}

function pickOne<T>(items: readonly T[], random: Random): T {
  return items[Math.floor(random() * items.length)]!;
}

function nearDiagonal(tile: HexCoord, window: ShowcaseWindow): boolean {
  const a = flatCenter({
    q: window.col - Math.floor(window.row / 2),
    r: window.row,
  });
  const lastRow = window.row + SHOWCASE_ROWS - 1;
  const b = flatCenter({
    q: window.col + SHOWCASE_COLS - 1 - Math.floor(lastRow / 2),
    r: lastRow,
  });
  const p = flatCenter(tile);
  const dx = b.x - a.x;
  const dy = b.y - a.y;
  const distance =
    Math.abs(dy * (p.x - a.x) - dx * (p.y - a.y)) / Math.hypot(dx, dy);
  return distance <= DIAGONAL_REACH;
}

const DAY_MINUTES = 1440;

/** O meio da parte do dia: entre o começo dela e o da seguinte, dando a volta no dia. */
export function middleMinute(
  slug: string,
  phases: readonly { slug: string; startMinute: number }[],
): number {
  const sorted = [...phases].sort((a, b) => a.startMinute - b.startMinute);
  const index = sorted.findIndex((phase) => phase.slug === slug);
  if (index < 0) return 0;
  const start = sorted[index]!.startMinute;
  const next = sorted[(index + 1) % sorted.length]!.startMinute;
  const length = (next - start + DAY_MINUTES) % DAY_MINUTES || DAY_MINUTES;
  return (start + length / 2) % DAY_MINUTES;
}
