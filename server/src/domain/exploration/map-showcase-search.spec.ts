import { describe, it } from 'vitest';
import { generateMap } from './map-generator.js';
import {
  type BiomeCounts,
  screenCell,
  SHOWCASE_COLS,
  SHOWCASE_CONFIGS,
  SHOWCASE_MARGIN,
  SHOWCASE_ROWS,
  type ShowcaseSlug,
  type ShowcaseWindow,
  showcaseConfig,
  showcaseScore,
} from './map-showcase.js';

/**
 * A busca das seeds das paisagens (explore-intro/01 RF-04), só para quem desenvolve:
 * `SHOWCASE_SEARCH=1 npx vitest run src/domain/exploration/map-showcase-search`.
 * `SHOWCASE_ONLY=volcano,snow` limita as paisagens e `SHOWCASE_SEEDS=80` o número de seeds.
 */
const SEARCH = process.env.SHOWCASE_SEARCH === '1';
const SEEDS = Number(process.env.SHOWCASE_SEEDS ?? 60);
const ONLY = process.env.SHOWCASE_ONLY?.split(',') ?? [];
const SLUGS = (Object.keys(SHOWCASE_CONFIGS) as ShowcaseSlug[]).filter(
  (slug) => ONLY.length === 0 || ONLY.includes(slug),
);

interface Best {
  seed: number;
  window: ShowcaseWindow;
  score: number;
}

describe.skipIf(!SEARCH)('busca das seeds das paisagens', () => {
  for (const slug of SLUGS) {
    it(slug, { timeout: 0 }, () => {
      let best: Best | null = null;
      for (let seed = 1; seed <= SEEDS; seed++) {
        const map = generateMap(seed, showcaseConfig(SHOWCASE_CONFIGS[slug]));
        const found = bestWindow(slug, map.tiles);
        if (found && (!best || found.score > best.score))
          best = { seed, ...found };
      }
      console.log(slug, best ? JSON.stringify(best) : 'nenhuma');
    });
  }
});

/** A melhor janela de um mapa, com a margem toda dentro do mapa. */
function bestWindow(
  slug: ShowcaseSlug,
  tiles: readonly { q: number; r: number; biome: string }[],
): { window: ShowcaseWindow; score: number } | null {
  const cells = tiles.map((tile) => ({
    ...screenCell(tile),
    biome: tile.biome,
  }));
  const minCol = Math.min(...cells.map(({ col }) => col));
  const minRow = Math.min(...cells.map(({ row }) => row));
  const width = Math.max(...cells.map(({ col }) => col)) - minCol + 1;
  const height = Math.max(...cells.map(({ row }) => row)) - minRow + 1;
  const biomes = [...new Set(cells.map(({ biome }) => biome))];
  const index = new Map(biomes.map((biome, i) => [biome, i]));
  // As somas acumuladas: a última camada conta os hexágonos que existem.
  const layers = biomes.length + 1;
  const sums = new Int32Array((width + 1) * (height + 1) * layers);
  const at = (x: number, y: number, layer: number): number =>
    (y * (width + 1) + x) * layers + layer;
  for (const { col, row, biome } of cells) {
    const x = col - minCol + 1;
    const y = row - minRow + 1;
    sums[at(x, y, index.get(biome)!)]! += 1;
    sums[at(x, y, biomes.length)]! += 1;
  }
  for (let y = 1; y <= height; y++) {
    for (let x = 1; x <= width; x++) {
      for (let layer = 0; layer < layers; layer++) {
        sums[at(x, y, layer)] =
          sums[at(x, y, layer)]! +
          sums[at(x - 1, y, layer)]! +
          sums[at(x, y - 1, layer)]! -
          sums[at(x - 1, y - 1, layer)]!;
      }
    }
  }
  const box = (x: number, y: number, w: number, h: number, layer: number) =>
    sums[at(x + w, y + h, layer)]! -
    sums[at(x, y + h, layer)]! -
    sums[at(x + w, y, layer)]! +
    sums[at(x, y, layer)]!;
  const outerW = SHOWCASE_COLS + 2 * SHOWCASE_MARGIN;
  const outerH = SHOWCASE_ROWS + 2 * SHOWCASE_MARGIN;
  let best: { window: ShowcaseWindow; score: number } | null = null;
  for (let y = 0; y + outerH <= height; y++) {
    for (let x = 0; x + outerW <= width; x++) {
      if (box(x, y, outerW, outerH, biomes.length) < outerW * outerH) continue;
      const ix = x + SHOWCASE_MARGIN;
      const iy = y + SHOWCASE_MARGIN;
      const counts: BiomeCounts = {};
      for (const biome of biomes) {
        counts[biome as keyof BiomeCounts] = box(
          ix,
          iy,
          SHOWCASE_COLS,
          SHOWCASE_ROWS,
          index.get(biome)!,
        );
      }
      const score = showcaseScore(slug, counts);
      if (score > 0 && (!best || score > best.score)) {
        best = { window: { col: ix + minCol, row: iy + minRow }, score };
      }
    }
  }
  return best;
}
