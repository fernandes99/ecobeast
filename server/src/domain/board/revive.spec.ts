import { faintIfDown } from '../battle/status.js';
import { always, makeEffect, makeSkill } from '../battle/testing.js';
import type { BattleEvent, Combatant } from '../battle/types.js';
import { hexDistance } from '../exploration/hex.js';
import {
  CHOOSE_REVIVED,
  NOBODY_DOWN,
  NOT_IN_TEAM,
  REVIVE_STANDING,
  applyBoardVez,
} from './board-engine.js';
import { makeBoard } from './board.js';
import {
  at,
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';
import type { BoardState } from './types.js';

const REVIVE = makeSkill({
  id: 151,
  category: 'support',
  power: 0,
  accuracy: 0,
  maxPp: 3,
  cooldown: 5,
  targetSlug: 'ally',
  effects: [makeEffect({ effectSlug: 'revive', percent: 25 })],
});
const catalog = boardCatalog([REVIVE]);
const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };

const healer = () =>
  fighter(30, { skills: [{ skillId: REVIVE.id, currentPp: 3 }] });
const fallen = () =>
  fighter(10, {
    currentHp: 0,
    fainted: true,
    stages: {
      atk: -2,
      def: 0,
      sp_atk: 0,
      sp_def: 0,
      spd: 0,
      accuracy: 0,
      evasion: 0,
    },
  });

/** Um 2×2 com a vaga 1 vazia: o aliado caiu sem reserva. */
function vacantField(): BoardState {
  const state = makeBoardState([healer(), fallen()], [wild(5, ASLEEP)], {
    slots: { player: 2, enemy: 1 },
    cells: { player: [at(1, 4)], enemy: [at(1, 0)] },
  });
  state.player.activeIndices[1] = null;
  state.cells.player[1] = null;
  return state;
}

function singleField(): BoardState {
  return makeBoardState([healer(), fallen()], [wild(5, ASLEEP)], {
    cells: { player: [at(1, 4)], enemy: [at(1, 0)] },
  });
}

const revive = (team_index?: number) => ({
  position: 0,
  action: {
    type: 'skill',
    slot: 1,
    ...(team_index !== undefined ? { team_index } : {}),
  } as const,
});

function types(events: BattleEvent[]): string[] {
  return events.map((event) => event.type);
}

describe('o Reviver (creature-roles/03)', () => {
  it('no 2×2 sem reserva, entra na vaga, perto de quem usou', () => {
    const { state, events } = playVez(vacantField(), revive(1), catalog);
    const back = state.player.team[1]!;
    expect(back.currentHp).toBe(50);
    expect(back.statusSlug).toBeNull();
    expect(back.stages.atk).toBe(0);
    expect(back.fainted).toBe(true);
    expect(state.player.activeIndices[1]).toBe(1);
    expect(hexDistance(state.cells.player[1]!, at(1, 4))).toBe(1);
    expect(events).toContainEqual({
      type: 'revived',
      side: 'player',
      position: 0,
      team_index: 1,
      species_id: back.speciesId,
      hp: 50,
      max_hp: 200,
      entered: true,
    });
    const order = types(events);
    expect(order.indexOf('skill_used')).toBeLessThan(order.indexOf('revived'));
    expect(order.indexOf('revived')).toBeLessThan(
      order.indexOf('creature_entered'),
    );
  });

  it('gasta o PP e começa o countdown', () => {
    const { state } = playVez(vacantField(), revive(1), catalog);
    const learned = state.player.team[0]!.skills[0]!;
    expect(learned.currentPp).toBe(2);
    expect(learned.readyRound).toBeGreaterThan(state.round);
  });

  it('no 1×1, fica na reserva, e a troca o põe no tabuleiro', () => {
    const { state, events } = playVez(singleField(), revive(1), catalog);
    expect(state.player.team[1]!.currentHp).toBe(50);
    expect(state.player.activeIndices).toEqual([0]);
    expect(events).toContainEqual(
      expect.objectContaining({ type: 'revived', entered: false }),
    );
    expect(types(events)).not.toContain('creature_entered');

    state.phase = 'choose_action';
    state.queue = [{ side: 'player', position: 0, teamIndex: 0 }];
    const swapped = playVez(
      state,
      { position: 0, action: { type: 'switch', team_index: 1 } },
      catalog,
    );
    expect(swapped.state.player.activeIndices).toEqual([1]);
  });

  it('com vaga mas sem hexágono livre, fica na reserva', () => {
    const state = vacantField();
    state.board = makeBoard({ columns: 1, rows: 2 });
    state.cells.player[0] = at(0, 1);
    state.cells.enemy[0] = at(0, 0);
    const outcome = playVez(state, revive(1), catalog);
    expect(outcome.state.player.activeIndices[1]).toBeNull();
    expect(outcome.events).toContainEqual(
      expect.objectContaining({ type: 'revived', entered: false }),
    );
  });

  it('não age na mesma rodada e entra na fila da próxima', () => {
    const state = vacantField();
    state.queue = [
      { side: 'player', position: 0, teamIndex: 0 },
      { side: 'enemy', position: 0, teamIndex: 0 },
    ];
    const { events } = playVez(state, revive(1), catalog);
    const nextRound = events.findIndex(
      (event) => event.type === 'round_started',
    );
    const revivedVez = (event: BattleEvent) =>
      event.type === 'vez_started' &&
      event.side === 'player' &&
      event.position === 1;
    expect(events.slice(0, nextRound).some(revivedVez)).toBe(false);
    expect(events[nextRound]).toEqual(
      expect.objectContaining({
        queue: expect.arrayContaining([{ side: 'player', position: 1 }]),
      }),
    );
  });

  it('recusa sem caído, sem escolha, de pé e fora da equipe', () => {
    const refusal = (state: BoardState, team_index?: number) =>
      applyBoardVez(state, revive(team_index), catalog, always(0.5));
    const nobody = vacantField();
    nobody.player.team[1]!.currentHp = 10;
    expect(refusal(nobody, 1)).toEqual({ error: NOBODY_DOWN });
    expect(refusal(vacantField())).toEqual({ error: CHOOSE_REVIVED });
    expect(refusal(vacantField(), 0)).toEqual({ error: REVIVE_STANDING });
    expect(refusal(vacantField(), 9)).toEqual({ error: NOT_IN_TEAM });
  });

  it('o inimigo revivido que cai de novo não dá XP outra vez', () => {
    const state = makeBoardState([fighter(30)], [wild(5)]);
    const xpCatalog = boardCatalog();
    xpCatalog.xpYields.set(7, 60);
    const context = {
      state,
      catalog: xpCatalog,
      random: always(0.5),
      events: [],
    };
    state.enemy.team[0]!.currentHp = 0;
    faintIfDown(context, { side: 'enemy', position: 0 });
    const firstXp = state.rawEnemyXp;
    expect(firstXp).toBeGreaterThan(0);

    state.enemy.team[0]!.currentHp = 0;
    faintIfDown(context, { side: 'enemy', position: 0 });
    expect(state.rawEnemyXp).toBe(firstXp);
    expect(state.enemy.team[0]!.fainted).toBe(true);
  });
});

describe('o Chá de Ervas no tabuleiro (creature-roles/03)', () => {
  const TEA = makeSkill({
    id: 152,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    range: 2,
    effects: [makeEffect({ effectSlug: 'cleanse' })],
  });

  it('limpa o aliado a 2 hexágonos, mesmo Protegido', () => {
    const state = makeBoardState(
      [
        fighter(30, { skills: [{ skillId: TEA.id, currentPp: 10 }] }),
        fighter(10, { statusSlug: 'poison', isProtected: true }),
      ],
      [wild(5, ASLEEP)],
      {
        slots: { player: 2, enemy: 1 },
        cells: { player: [at(1, 4), at(1, 2)], enemy: [at(1, 0)] },
      },
    );
    const { state: after, events } = playVez(
      state,
      { position: 0, action: { type: 'skill', slot: 1, target: at(1, 2) } },
      boardCatalog([TEA]),
    );
    expect(after.player.team[1]!.statusSlug).toBeNull();
    expect(events).toContainEqual({
      type: 'status_cleansed',
      side: 'player',
      position: 1,
      statuses: ['poison'],
    });
  });
});
