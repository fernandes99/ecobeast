import { describe, expect, it } from 'vitest';
import { makeBoard } from './board.js';
import {
  fieldBoard,
  fieldFits,
  fieldPixels,
  NO_ROOM_FIELD,
  roomFieldOf,
} from './room-field.js';

const ARENA_FIELD = { columns: 5, rows: 5, x: 64, y: 96, slab: 'stone' };

describe('o campo de luta da sala (arena-field/01)', () => {
  it('lê as cinco colunas, e a sala sem campo não tem campo', () => {
    expect(
      roomFieldOf({
        fieldColumns: 5,
        fieldRows: 5,
        fieldX: 64,
        fieldY: 96,
        fieldSlab: 'stone',
      }),
    ).toEqual(ARENA_FIELD);
    expect(roomFieldOf(NO_ROOM_FIELD)).toBeNull();
  });

  it('mede o tabuleiro em pixels da sala, com as lajes de 32×29', () => {
    expect(fieldPixels({ columns: 5, rows: 5 })).toEqual({
      width: 176,
      height: 113,
    });
  });

  it('confere que o tabuleiro cabe na sala', () => {
    expect(fieldFits(ARENA_FIELD, 19, 16)).toBe(true);
    expect(fieldFits(ARENA_FIELD, 14, 16)).toBe(false);
    expect(fieldFits(ARENA_FIELD, 19, 12)).toBe(false);
    expect(fieldFits({ ...ARENA_FIELD, x: -1 }, 19, 16)).toBe(false);
  });

  it('monta o tabuleiro inteiro do campo, sem mordidas, com a sala', () => {
    const board = fieldBoard(ARENA_FIELD, 1169);
    expect(board.size).toEqual({ columns: 5, rows: 5 });
    expect(board.cells).toEqual(makeBoard({ columns: 5, rows: 5 }).cells);
    expect(board.fieldInteriorId).toBe(1169);
  });
});
