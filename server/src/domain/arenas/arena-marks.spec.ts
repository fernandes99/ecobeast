import { hexKey } from '../exploration/hex.js';
import { seededRandom } from '../exploration/seeded-random.js';
import { makeBoard, protectedKeys, startCell } from '../board/board.js';
import { ARENA_MARK_TURNS, arenaMarkCells } from './arena-marks.js';

describe('arenaMarkCells', () => {
  const board = makeBoard({ columns: 8, rows: 8 });

  it('espalha as marcas fora das casas de começo, sem repetir casa', () => {
    const marks = arenaMarkCells(
      board,
      [
        { groundEffectId: 3, count: 4 },
        { groundEffectId: 5, count: 2 },
      ],
      seededRandom(7),
    );
    expect(marks).toHaveLength(6);
    const keys = marks.map(({ cell }) => hexKey(cell));
    expect(new Set(keys).size).toBe(6);
    const guarded = protectedKeys(board);
    expect(keys.some((key) => guarded.has(key))).toBe(false);
    expect(
      marks.filter(({ groundEffectId }) => groundEffectId === 3),
    ).toHaveLength(4);
    expect(marks.every(({ remaining }) => remaining === ARENA_MARK_TURNS)).toBe(
      true,
    );
  });

  it('num tabuleiro pequeno do 1×1, as marcas entram perto do começo, nunca nele', () => {
    const small = makeBoard({ columns: 4, rows: 4 });
    const starts = new Set(
      (['player', 'enemy'] as const).map((side) =>
        hexKey(startCell(side, 0, 1, small)),
      ),
    );
    for (let seed = 1; seed <= 20; seed++) {
      const marks = arenaMarkCells(
        small,
        [{ groundEffectId: 3, count: 3 }],
        seededRandom(seed),
        { player: 1, enemy: 1 },
      );
      expect(marks).toHaveLength(3);
      expect(marks.some(({ cell }) => starts.has(hexKey(cell)))).toBe(false);
    }
  });

  it('só as casas de começo ficam de fora quando nada mais cabe', () => {
    const small = makeBoard({ columns: 4, rows: 4 });
    const marks = arenaMarkCells(
      small,
      [{ groundEffectId: 3, count: 99 }],
      seededRandom(1),
      { player: 1, enemy: 1 },
    );
    expect(marks).toHaveLength(small.cells.length - 2);
  });
});
