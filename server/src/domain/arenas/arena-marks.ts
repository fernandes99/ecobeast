import type { Random } from '../battle/types.js';
import { type HexCoord, hexKey, hexNeighbors } from '../exploration/hex.js';
import { protectedKeys, startCell } from '../board/board.js';
import type { Board, GroundMark } from '../board/types.js';

/** As marcas da regra da casa duram, na prática, a luta inteira. */
export const ARENA_MARK_TURNS = 99;

export interface ArenaMark {
  groundEffectId: number;
  count: number;
}

/**
 * Espalha as marcas da Arena fora do começo dos dois times (arenas-league/02). Prefere as
 * casas longe do começo de qualquer formato; num tabuleiro pequeno, usa as vizinhas do
 * começo desta luta, e só as casas de começo nunca recebem marca.
 */
export function arenaMarkCells(
  board: Board,
  marks: readonly ArenaMark[],
  random: Random,
  slots: { player: number; enemy: number } = { player: 1, enemy: 1 },
): GroundMark[] {
  const guarded = protectedKeys(board);
  const starts = new Set<string>();
  const near = new Set<string>();
  for (const side of ['player', 'enemy'] as const) {
    for (let position = 0; position < slots[side]; position++) {
      const start = startCell(side, position, slots[side], board);
      starts.add(hexKey(start));
      for (const cell of hexNeighbors(start)) near.add(hexKey(cell));
    }
  }
  const tier = (cell: HexCoord): number => {
    const key = hexKey(cell);
    if (starts.has(key)) return -1;
    if (!guarded.has(key)) return 0;
    return near.has(key) ? 2 : 1;
  };
  const pools: HexCoord[][] = [[], [], []];
  for (const cell of board.cells) {
    const index = tier(cell);
    if (index >= 0) pools[index]!.push(cell);
  }
  const placed: GroundMark[] = [];
  for (const { groundEffectId, count } of marks) {
    for (let index = 0; index < count; index++) {
      const pool = pools.find((cells) => cells.length > 0);
      if (!pool) return placed;
      const [cell] = pool.splice(Math.floor(random() * pool.length), 1);
      placed.push({ cell: cell!, groundEffectId, remaining: ARENA_MARK_TURNS });
    }
  }
  return placed;
}
