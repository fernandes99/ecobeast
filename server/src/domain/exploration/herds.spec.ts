import { type HexCoord, hexDistance, hexKey, hexNeighbors } from './hex.js';
import {
  type GroupRoll,
  herdRange,
  type PlacedGroup,
  placeGroups,
} from './herds.js';
import { seededRandom } from './seeded-random.js';

const SPACING = { groupSpacing: 4, startClearRadius: 8 };
const START = { q: 0, r: 0 };

function grid(radius: number, center: HexCoord = START): HexCoord[] {
  const tiles: HexCoord[] = [];
  for (let q = -radius; q <= radius; q++) {
    for (let r = -radius; r <= radius; r++) {
      const tile = { q: center.q + q, r: center.r + r };
      if (hexDistance(tile, center) <= radius) tiles.push(tile);
    }
  }
  return tiles;
}

function rollOf(
  tiles: HexCoord[],
  herd: { min: number; max: number },
  item = 'bando',
): () => GroupRoll<string> {
  return () => ({ tiles, pick: () => ({ item, herd }) });
}

function connected(members: HexCoord[]): boolean {
  const keys = new Set(members.map(hexKey));
  const seen = new Set([hexKey(members[0]!)]);
  const queue = [members[0]!];
  while (queue.length > 0) {
    for (const next of hexNeighbors(queue.shift()!)) {
      const key = hexKey(next);
      if (keys.has(key) && !seen.has(key)) {
        seen.add(key);
        queue.push(next);
      }
    }
  }
  return seen.size === keys.size;
}

function total(groups: PlacedGroup<unknown>[]): number {
  return groups.reduce((sum, { tiles }) => sum + tiles.length, 0);
}

describe('herdRange', () => {
  it('corta o máximo no teto da raridade', () => {
    expect(herdRange(3, 5, 3)).toEqual({ min: 3, max: 3 });
  });

  it('corta o mínimo quando o teto fica abaixo dele', () => {
    expect(herdRange(2, 4, 1)).toEqual({ min: 1, max: 1 });
  });

  it('não muda um bando dentro do teto', () => {
    expect(herdRange(1, 2, 5)).toEqual({ min: 1, max: 2 });
  });
});

describe('placeGroups', () => {
  const tiles = grid(40);

  function place(
    herd = { min: 2, max: 4 },
    target = 120,
    seed = 1,
  ): PlacedGroup<string>[] {
    return placeGroups(
      rollOf(tiles, herd),
      target,
      START,
      new Set(),
      seededRandom(seed),
      SPACING,
    );
  }

  it('não põe ninguém a 8 hexágonos ou menos do início', () => {
    const members = place().flatMap(({ tiles: group }) => group);
    expect(members.length).toBeGreaterThan(0);
    for (const member of members) {
      expect(hexDistance(member, START)).toBeGreaterThan(8);
    }
  });

  it('afasta os membros de grupos diferentes em pelo menos 4 hexágonos', () => {
    const groups = place();
    for (const [index, group] of groups.entries()) {
      for (const other of groups.slice(index + 1)) {
        for (const a of group.tiles) {
          for (const b of other.tiles) {
            expect(hexDistance(a, b)).toBeGreaterThanOrEqual(4);
          }
        }
      }
    }
  });

  it('põe os membros de um grupo ligados por vizinhança, um por hexágono', () => {
    for (const { tiles: group } of place()) {
      expect(new Set(group.map(hexKey)).size).toBe(group.length);
      expect(connected(group)).toBe(true);
    }
  });

  it('sorteia o tamanho dentro do bando, menos o último, cortado no alvo', () => {
    const groups = place({ min: 2, max: 4 }, 61);
    expect(total(groups)).toBe(61);
    for (const { tiles: group } of groups.slice(0, -1)) {
      expect(group.length).toBeGreaterThanOrEqual(2);
      expect(group.length).toBeLessThanOrEqual(4);
    }
    expect(groups.at(-1)!.tiles.length).toBeLessThanOrEqual(4);
  });

  it('deixa sozinha a espécie de bando 1', () => {
    for (const { tiles: group } of place({ min: 1, max: 1 })) {
      expect(group).toHaveLength(1);
    }
  });

  it('não sai dos hexágonos do sorteio, mesmo sem espaço para o bando todo', () => {
    const strip = Array.from({ length: 2 }, (_, q) => ({ q: q + 20, r: 0 }));
    const keys = new Set(strip.map(hexKey));
    const groups = placeGroups(
      rollOf(strip, { min: 5, max: 5 }),
      5,
      START,
      new Set(),
      seededRandom(3),
      SPACING,
    );
    expect(groups).toHaveLength(1);
    expect(groups[0]!.tiles).toHaveLength(2);
    for (const member of groups[0]!.tiles) {
      expect(keys.has(hexKey(member))).toBe(true);
    }
  });

  it('para sem travar quando não cabe mais nenhum grupo', () => {
    const groups = placeGroups(
      rollOf(grid(10), { min: 1, max: 1 }),
      1000,
      START,
      new Set(),
      seededRandom(4),
      SPACING,
    );
    expect(total(groups)).toBeLessThan(1000);
  });

  it('não põe nada quando todos os hexágonos ficam perto do início', () => {
    const groups = placeGroups(
      rollOf(grid(8), { min: 1, max: 3 }),
      10,
      START,
      new Set(),
      seededRandom(5),
      SPACING,
    );
    expect(groups).toEqual([]);
  });

  it('respeita os hexágonos já tomados, compartilhados entre chamadas', () => {
    const taken = new Set<string>();
    const first = placeGroups(
      rollOf(tiles, { min: 1, max: 3 }),
      30,
      START,
      taken,
      seededRandom(6),
      SPACING,
    );
    const second = placeGroups(
      rollOf(tiles, { min: 1, max: 3 }),
      30,
      START,
      taken,
      seededRandom(7),
      SPACING,
    );
    for (const a of first.flatMap(({ tiles: group }) => group)) {
      for (const b of second.flatMap(({ tiles: group }) => group)) {
        expect(hexDistance(a, b)).toBeGreaterThanOrEqual(4);
      }
    }
  });

  it('sem afastamento, deixa grupos dividirem o hexágono, como antes', () => {
    const groups = placeGroups(
      rollOf([{ q: 20, r: 0 }], { min: 1, max: 1 }),
      5,
      START,
      new Set(),
      seededRandom(8),
      { groupSpacing: 0, startClearRadius: -1 },
    );
    expect(total(groups)).toBe(5);
  });

  it('para quando o sorteio não tem mais candidatos', () => {
    const groups = placeGroups(
      () => null,
      5,
      START,
      new Set(),
      seededRandom(9),
      SPACING,
    );
    expect(groups).toEqual([]);
  });
});
