import { hexKey } from '../exploration/hex.js';
import { musicOfTiles } from './area-music.js';
import type { DraftTile, IslandDraft } from './island-draft.js';

const SLUGS = new Map([
  [1, 'explore'],
  [2, 'town_1'],
  [3, 'town_2'],
  [6, 'danger_1'],
]);

function tile(q: number, r: number, extra: Partial<DraftTile> = {}): DraftTile {
  return { q, r, biome: 'temperate', height: 1, variant: 1, ...extra };
}

function island(tiles: DraftTile[], tracks: number[] = [6]): IslandDraft {
  return {
    name: 'Ilha',
    start: { q: 0, r: 0 },
    tiles,
    actions: [],
    props: [],
    areas: [
      {
        key: 1,
        name: 'Mato',
        colorHex: '#5B8C3A',
        spawnCount: 10,
        species: [],
        tracks,
      },
    ],
    soundAreas: [{ key: 5, name: 'Vila', colorHex: '#C08040', tracks: [2, 3] }],
  };
}

describe('musicOfTiles (area-music/01)', () => {
  it('a área de música vale mais que a área de Ecobeasts', () => {
    const { lists, byTile } = musicOfTiles(
      island([tile(0, 0, { area: 1, sound: 5 }), tile(1, 0, { area: 1 })]),
      SLUGS,
    );
    expect(lists).toEqual([
      { id: 1, tracks: ['town_1', 'town_2'] },
      { id: 2, tracks: ['danger_1'] },
    ]);
    expect(byTile.get(hexKey({ q: 0, r: 0 }))).toBe(1);
    expect(byTile.get(hexKey({ q: 1, r: 0 }))).toBe(2);
  });

  it('o hexágono sem área ou com a área de lista vazia fica sem música', () => {
    const { lists, byTile } = musicOfTiles(
      island([tile(0, 0, { area: 1 }), tile(1, 0)], []),
      SLUGS,
    );
    expect(lists).toEqual([]);
    expect(byTile.size).toBe(0);
  });

  it('listas iguais dividem o id', () => {
    const draft = island([tile(0, 0, { sound: 5 }), tile(1, 0, { area: 1 })]);
    draft.areas[0]!.tracks = [2, 3];
    const { lists, byTile } = musicOfTiles(draft, SLUGS);
    expect(lists).toEqual([{ id: 1, tracks: ['town_1', 'town_2'] }]);
    expect(byTile.get(hexKey({ q: 1, r: 0 }))).toBe(1);
  });

  it('numera as listas na ordem dos hexágonos, por linha e coluna', () => {
    const { lists } = musicOfTiles(
      island([tile(0, 1, { sound: 5 }), tile(3, 0, { area: 1 })]),
      SLUGS,
    );
    expect(lists.map(({ tracks }) => tracks[0])).toEqual([
      'danger_1',
      'town_1',
    ]);
  });
});
