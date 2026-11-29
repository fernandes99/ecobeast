import { describe, expect, it } from 'vitest';
import type { MapTile } from './map-generator.js';
import {
  countBiomes,
  cropShowcase,
  generateShowcase,
  inWindow,
  middleMinute,
  screenCell,
  SHOWCASE_COLS,
  SHOWCASE_CREATURES,
  SHOWCASE_MARGIN,
  SHOWCASE_ROWS,
  SHOWCASES,
  showcaseCreatures,
  showcaseScore,
  type ShowcaseSpecies,
  windowTiles,
} from './map-showcase.js';
import { seededRandom } from './seeded-random.js';

const PHASES = [
  { slug: 'morning', startMinute: 360 },
  { slug: 'afternoon', startMinute: 720 },
  { slug: 'dusk', startMinute: 1020 },
  { slug: 'night', startMinute: 1140 },
];

describe('as paisagens', () => {
  it('são 7, na ordem do README', () => {
    expect(SHOWCASES.map(({ slug }) => slug)).toEqual([
      'plains',
      'ocean',
      'forest',
      'desert',
      'mountain',
      'snow',
      'volcano',
    ]);
  });

  for (const showcase of SHOWCASES) {
    it(`${showcase.slug} mostra o assunto na janela, com a margem toda no mapa`, () => {
      const map = generateShowcase(showcase);
      const inner = windowTiles(map.tiles, showcase.window);
      expect(inner).toHaveLength(SHOWCASE_COLS * SHOWCASE_ROWS);
      expect(showcaseScore(showcase.slug, countBiomes(inner))).toBeGreaterThan(
        0,
      );
      const cropped = cropShowcase(map, showcase.window);
      expect(cropped.tiles).toHaveLength(
        (SHOWCASE_COLS + 2 * SHOWCASE_MARGIN) *
          (SHOWCASE_ROWS + 2 * SHOWCASE_MARGIN),
      );
    });
  }

  it('a mesma paisagem gera a mesma janela', () => {
    const showcase = SHOWCASES[0]!;
    const first = windowTiles(
      generateShowcase(showcase).tiles,
      showcase.window,
    );
    const second = windowTiles(
      generateShowcase(showcase).tiles,
      showcase.window,
    );
    expect(second).toEqual(first);
  });
});

describe('screenCell e inWindow', () => {
  it('as linhas ímpares ficam meio hexágono à direita', () => {
    expect(screenCell({ q: 3, r: 0 })).toEqual({ col: 3, row: 0 });
    expect(screenCell({ q: 3, r: 1 })).toEqual({ col: 3, row: 1 });
    expect(screenCell({ q: 2, r: 2 })).toEqual({ col: 3, row: 2 });
    expect(screenCell({ q: 0, r: -1 })).toEqual({ col: -1, row: -1 });
  });

  it('a margem conta só quando pedida', () => {
    const window = { col: 0, row: 0 };
    expect(inWindow({ q: -1, r: 0 }, window)).toBe(false);
    expect(inWindow({ q: -1, r: 0 }, window, 1)).toBe(true);
    expect(inWindow({ q: SHOWCASE_COLS - 1, r: 0 }, window)).toBe(true);
    expect(inWindow({ q: SHOWCASE_COLS, r: 0 }, window)).toBe(false);
  });
});

describe('cropShowcase', () => {
  it('põe a chegada no meio da janela', () => {
    const window = { col: 5, row: 10 };
    const tiles: MapTile[] = [];
    for (let row = 0; row < 80; row++) {
      for (let col = 0; col < 40; col++) {
        tiles.push({
          q: col - Math.floor(row / 2),
          r: row,
          biome: 'temperate',
          height: 1,
          variant: 0,
        });
      }
    }
    const map = cropShowcase(
      { start: { q: 0, r: 0 }, tiles, props: [], bridges: [] },
      window,
    );
    expect(inWindow(map.start, window)).toBe(true);
    expect(screenCell(map.start)).toEqual({
      col: 5 + SHOWCASE_COLS / 2,
      row: 10 + SHOWCASE_ROWS / 2,
    });
    expect(
      map.tiles.every((tile) => inWindow(tile, window, SHOWCASE_MARGIN)),
    ).toBe(true);
  });
});

describe('showcaseCreatures', () => {
  const window = { col: 0, row: 0 };
  const tiles: MapTile[] = [];
  for (let row = 0; row < SHOWCASE_ROWS; row++) {
    for (let col = 0; col < SHOWCASE_COLS; col++) {
      tiles.push({
        q: col - Math.floor(row / 2),
        r: row,
        biome: col < 10 ? 'temperate' : 'desert',
        height: 1,
        variant: 0,
      });
    }
  }
  const one = (
    speciesId: number,
    rare: boolean,
    biome: 'temperate' | 'desert' | 'snow',
  ): ShowcaseSpecies => ({
    speciesId,
    naturalLevel: 1,
    rates: { [biome]: 10 },
    rare,
  });
  const species = [
    one(1, false, 'temperate'),
    one(2, false, 'temperate'),
    one(3, false, 'desert'),
    one(4, false, 'desert'),
    one(5, false, 'temperate'),
    one(6, true, 'desert'),
    one(7, true, 'snow'),
  ];

  it('sorteia até 4 espécies diferentes, com uma rara, cada uma no bioma dela', () => {
    for (let seed = 1; seed <= 20; seed++) {
      const born = new Set([1, 2, 3, 4, 5, 6, 7]);
      const creatures = showcaseCreatures(
        { tiles, props: [] },
        window,
        species,
        born,
        seededRandom(seed),
      );
      expect(creatures).toHaveLength(SHOWCASE_CREATURES);
      const ids = creatures.map(({ speciesId }) => speciesId);
      expect(new Set(ids).size).toBe(ids.length);
      expect(ids).toContain(6);
      expect(ids).not.toContain(7);
      for (const creature of creatures) {
        const tile = tiles.find(
          ({ q, r }) => q === creature.q && r === creature.r,
        )!;
        const chosen = species.find(
          ({ speciesId }) => speciesId === creature.speciesId,
        )!;
        expect(chosen.rates[tile.biome]).toBeGreaterThan(0);
      }
    }
  });

  it('só quem nasce na parte do dia', () => {
    const creatures = showcaseCreatures(
      { tiles, props: [] },
      window,
      species,
      new Set([3]),
      seededRandom(1),
    );
    expect(creatures.map(({ speciesId }) => speciesId)).toEqual([3]);
  });
});

describe('middleMinute', () => {
  it('é o meio da parte, dando a volta no dia na Noite', () => {
    expect(middleMinute('morning', PHASES)).toBe(540);
    expect(middleMinute('afternoon', PHASES)).toBe(870);
    expect(middleMinute('dusk', PHASES)).toBe(1080);
    expect(middleMinute('night', PHASES)).toBe(30);
  });
});
