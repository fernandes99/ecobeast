import { makeBoard } from './board.js';
import type { Board } from './types.js';

/** O campo de luta de uma sala (arena-field/01): o tabuleiro fixo, o canto dele e a laje. */
export interface RoomField {
  columns: number;
  rows: number;
  x: number;
  y: number;
  slab: string;
}

export interface RoomFieldColumns {
  fieldColumns: number | null;
  fieldRows: number | null;
  fieldX: number | null;
  fieldY: number | null;
  fieldSlab: string | null;
}

export const ROOM_CELL = 16;
/** A laje é o hexágono da luta (96×87) dividido por 3. */
export const SLAB_STEP_X = 32;
export const SLAB_STEP_Y = 21;
export const SLAB_HEIGHT = 29;
export const SLAB_ROW_SHIFT = 16;

export const NO_ROOM_FIELD: RoomFieldColumns = {
  fieldColumns: null,
  fieldRows: null,
  fieldX: null,
  fieldY: null,
  fieldSlab: null,
};

export function roomFieldOf(row: RoomFieldColumns): RoomField | null {
  const { fieldColumns, fieldRows, fieldX, fieldY, fieldSlab } = row;
  if (
    fieldColumns === null ||
    fieldRows === null ||
    fieldX === null ||
    fieldY === null ||
    fieldSlab === null
  ) {
    return null;
  }
  return {
    columns: fieldColumns,
    rows: fieldRows,
    x: fieldX,
    y: fieldY,
    slab: fieldSlab,
  };
}

/** A largura e a altura do tabuleiro em pixels da sala. */
export function fieldPixels(field: Pick<RoomField, 'columns' | 'rows'>): {
  width: number;
  height: number;
} {
  return {
    width: field.columns * SLAB_STEP_X + SLAB_ROW_SHIFT,
    height: (field.rows - 1) * SLAB_STEP_Y + SLAB_HEIGHT,
  };
}

/** A mesma conta do CHECK interiors_field_check. */
export function fieldFits(
  field: RoomField,
  roomWidth: number,
  roomHeight: number,
): boolean {
  const { width, height } = fieldPixels(field);
  return (
    field.x >= 0 &&
    field.y >= 0 &&
    field.x + width <= roomWidth * ROOM_CELL &&
    field.y + height <= roomHeight * ROOM_CELL
  );
}

/** O tabuleiro de uma luta na sala: o do campo, sem sorteio nem mordidas. */
export function fieldBoard(field: RoomField, interiorId: number): Board {
  return {
    ...makeBoard({ columns: field.columns, rows: field.rows }),
    fieldInteriorId: interiorId,
  };
}
