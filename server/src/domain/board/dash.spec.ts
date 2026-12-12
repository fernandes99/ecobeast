import { describe, expect, it } from 'vitest';
import { always, makeEffect, makeSkill } from '../battle/testing.js';
import type { Combatant } from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';
import { CELL_NOT_FREE, OUT_OF_RANGE, STRAIGHT_LINE } from './areas.js';
import { chooseEnemyVez } from './board-ai.js';
import {
  applyBoardVez,
  DAZED_NO_DASH,
  TRAPPED_NO_DASH,
} from './board-engine.js';
import { CHOOSE_TARGET } from '../battle/engine.js';
import {
  boardCatalog,
  fighter,
  FIRE_GROUND,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';
import type { BoardState } from './types.js';

const DASH = makeSkill({
  id: 150,
  power: 55,
  areaShape: 'line',
  range: 2,
  pierces: true,
  groundEffectId: FIRE_GROUND,
  groundTurns: 4,
  cooldown: 2,
  effects: [makeEffect({ effectSlug: 'dash', targetSlug: 'self' })],
});
const catalog = boardCatalog([DASH]);
const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };

const cell = (q: number, r: number): HexCoord => ({ q, r });
const dasher = (overrides: Partial<Combatant> = {}) =>
  fighter(30, { skills: [{ skillId: DASH.id, currentPp: 15 }], ...overrides });

function field(
  enemy: HexCoord,
  author = dasher(),
  ally?: HexCoord,
): BoardState {
  const player = ally ? [author, fighter(10)] : [author];
  return makeBoardState(player, [wild(5, ASLEEP)], {
    slots: { player: player.length, enemy: 1 },
    cells: { player: ally ? [cell(0, 4), ally] : [cell(0, 4)], enemy: [enemy] },
  });
}

const dash = (target?: HexCoord, move?: HexCoord) => ({
  position: 0,
  ...(move ? { move } : {}),
  action: { type: 'skill', slot: 1, ...(target ? { target } : {}) } as const,
});

const refusal = (state: BoardState, input: ReturnType<typeof dash>) =>
  applyBoardVez(state, input, catalog, always(0.5));

describe('a Arrancada Flamejante (starter-skills/07)', () => {
  it('avança 2 hexágonos, atravessa o inimigo e fica na chegada', () => {
    const { state, events } = playVez(
      field(cell(0, 3)),
      dash(cell(0, 2)),
      catalog,
    );
    expect(state.cells.player[0]).toEqual(cell(0, 2));
    const types = events.map((event) => event.type);
    expect(types.indexOf('skill_used')).toBeLessThan(types.indexOf('dashed'));
    expect(types.indexOf('dashed')).toBeLessThan(types.indexOf('damage'));
    expect(events).toContainEqual({
      type: 'dashed',
      side: 'player',
      position: 0,
      from: cell(0, 4),
      to: cell(0, 2),
      path: [cell(0, 3), cell(0, 2)],
    });
    expect(events).toContainEqual(
      expect.objectContaining({
        type: 'skill_used',
        cells: [cell(0, 3), cell(0, 2)],
      }),
    );
    expect(state.enemy.team[0]!.currentHp).toBeLessThan(200);
    expect(state.player.team[0]!.skills[0]!.currentPp).toBe(14);
  });

  it('põe o fogo na saída e no caminho, e não na chegada', () => {
    const { state, events } = playVez(
      field(cell(0, 3)),
      dash(cell(0, 2)),
      catalog,
    );
    expect(state.marks.map((mark) => mark.cell)).toEqual([
      cell(0, 4),
      cell(0, 3),
    ]);
    expect(
      state.marks.every((mark) => mark.groundEffectId === FIRE_GROUND),
    ).toBe(true);
    expect(events).toContainEqual(
      expect.objectContaining({
        type: 'ground_damage',
        side: 'enemy',
        position: 0,
      }),
    );
  });

  it('avança 1 hexágono, sem caminho, e só a saída pega fogo', () => {
    const { state, events } = playVez(
      field(cell(1, 0)),
      dash(cell(0, 3)),
      catalog,
    );
    expect(state.cells.player[0]).toEqual(cell(0, 3));
    expect(state.marks.map((mark) => mark.cell)).toEqual([cell(0, 4)]);
    expect(events.some((event) => event.type === 'damage')).toBe(false);
  });

  it('atravessa o aliado sem acertá-lo nem pôr fogo embaixo dele', () => {
    const { state } = playVez(
      field(cell(1, 0), dasher(), cell(0, 3)),
      dash(cell(0, 2)),
      catalog,
    );
    expect(state.cells.player[0]).toEqual(cell(0, 2));
    expect(state.player.team[1]!.currentHp).toBe(200);
    expect(state.marks.map((mark) => mark.cell)).toEqual([cell(0, 4)]);
  });

  it('recusa a chegada ocupada, fora da reta, fora do alcance ou do tabuleiro', () => {
    expect(refusal(field(cell(0, 2)), dash(cell(0, 2)))).toEqual({
      error: CELL_NOT_FREE,
    });
    expect(refusal(field(cell(1, 0)), dash(cell(1, 2)))).toEqual({
      error: STRAIGHT_LINE,
    });
    expect(refusal(field(cell(1, 0)), dash(cell(0, 1)))).toEqual({
      error: OUT_OF_RANGE,
    });
    expect(refusal(field(cell(1, 0)), dash(cell(2, 2)))).toEqual({
      error: OUT_OF_RANGE,
    });
  });

  it('pede o alvo mesmo com um inimigo só', () => {
    expect(refusal(field(cell(0, 3)), dash())).toEqual({
      error: CHOOSE_TARGET,
    });
  });

  it('recusa quem está Atordoado ou Preso', () => {
    expect(
      refusal(field(cell(0, 3), dasher({ isDazed: true })), dash(cell(0, 2))),
    ).toEqual({ error: DAZED_NO_DASH });
    expect(
      refusal(field(cell(0, 3), dasher({ trappedTurns: 2 })), dash(cell(0, 2))),
    ).toEqual({ error: TRAPPED_NO_DASH });
  });

  it('passa pelo hexágono de onde saiu ao andar nesta vez', () => {
    const { state, events } = playVez(
      field(cell(1, 0)),
      dash(cell(0, 5), cell(0, 3)),
      catalog,
    );
    expect(state.cells.player[0]).toEqual(cell(0, 5));
    expect(events).toContainEqual(
      expect.objectContaining({
        type: 'dashed',
        from: cell(0, 3),
        path: [cell(0, 4), cell(0, 5)],
      }),
    );
    expect(state.marks.map((mark) => mark.cell)).toEqual([
      cell(0, 3),
      cell(0, 4),
    ]);
  });

  it('a IA avança por cima de um Ecobeast do jogador', () => {
    const state = makeBoardState([fighter(10, ASLEEP)], [dasher()], {
      cells: { player: [cell(0, 2)], enemy: [cell(0, 1)] },
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), {
      side: 'enemy',
      position: 0,
    });
    expect(vez).toEqual({
      position: 0,
      action: { type: 'skill', slot: 1, target: cell(0, 3) },
    });
  });

  it('a IA presa não avança', () => {
    const state = makeBoardState(
      [fighter(10, ASLEEP)],
      [dasher({ trappedTurns: 2 })],
      { cells: { player: [cell(0, 2)], enemy: [cell(0, 1)] } },
    );
    const vez = chooseEnemyVez(state, catalog, always(0.5), {
      side: 'enemy',
      position: 0,
    });
    expect(vez.action).toEqual({ type: 'wait' });
  });
});
