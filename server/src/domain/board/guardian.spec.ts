import { always, eventsOf, makeEffect, makeSkill } from '../battle/testing.js';
import type { BattleItem, Combatant } from '../battle/types.js';
import { applyBoardVez } from './board-engine.js';
import { GUARD_ALLY, PROVOKED_AIM, PROVOKED_ATTACK_ONLY } from './guardian.js';
import {
  at,
  boardCatalog,
  fighter,
  GROWL,
  makeBoardState,
  playVez,
  SCRATCH,
  wild,
} from './testing.js';
import type { BoardInput, BoardState } from './types.js';

const provokes = [
  makeEffect({ effectSlug: 'apply_status', statusSlug: 'provoked' }),
];
const PROVOKE = makeSkill({
  id: 153,
  category: 'support',
  power: 0,
  range: 3,
  effects: provokes,
});
const ROAR = makeSkill({
  id: 154,
  category: 'support',
  power: 0,
  accuracy: 90,
  areaShape: 'triangle',
  range: 2,
  effects: provokes,
});
const GUARD = makeSkill({
  id: 155,
  category: 'support',
  power: 0,
  accuracy: 0,
  targetSlug: 'ally',
  effects: [makeEffect({ effectSlug: 'apply_status', statusSlug: 'guarded' })],
});
const STING = makeSkill({
  id: 60,
  effects: [makeEffect({ effectSlug: 'apply_status', statusSlug: 'burn' })],
});
const LANCE = makeSkill({
  id: 61,
  areaShape: 'line',
  range: 3,
  pierces: true,
});
const POTION = 80;
const catalog = boardCatalog([PROVOKE, ROAR, GUARD, STING, LANCE]);
catalog.items.set(POTION, {
  healAmount: 20,
  curesStatus: false,
  captureBonus: null,
} satisfies BattleItem);

const knows = (...ids: number[]) =>
  ids.map((skillId) => ({ skillId, currentPp: 10 }));
const skill = (slot: number, target?: ReturnType<typeof at>): BoardInput => ({
  position: 0,
  action: { type: 'skill', slot, ...(target && { target }) },
});
const WAIT: BoardInput = { position: 0, action: { type: 'wait' } };
const PROVOKED_BY_PLAYER: Partial<Combatant> = {
  provokedTurns: 2,
  provokedBy: { side: 'player', position: 0, teamIndex: 0 },
};

describe('o Provocado (creature-roles/04)', () => {
  it('o Provocar põe o Provocado com o provocador, e acaba depois de 2 vezes dele', () => {
    const state = makeBoardState(
      [fighter(30, { skills: knows(PROVOKE.id) })],
      [wild(10, { skills: knows(SCRATCH.id) })],
      {
        cells: { player: [at(1, 4)], enemy: [at(1, 1)] },
        queue: [
          { side: 'player', position: 0 },
          { side: 'enemy', position: 0 },
        ],
      },
    );
    const first = playVez(state, skill(1, at(1, 1)), catalog);
    const enemy = first.state.enemy.team[0]!;
    expect(first.events).toContainEqual({
      type: 'status_applied',
      side: 'enemy',
      position: 0,
      status: 'provoked',
    });
    expect(enemy.provokedBy).toEqual({
      side: 'player',
      position: 0,
      teamIndex: 0,
    });
    expect(enemy.provokedTurns).toBe(1);

    const second = playVez(first.state, WAIT, catalog);
    expect(second.events).toContainEqual({
      type: 'status_ended',
      side: 'enemy',
      position: 0,
      status: 'provoked',
    });
    expect(second.state.enemy.team[0]!.provokedBy).toBeUndefined();
  });

  it('o Grito de Guerra provoca todos os inimigos do Triângulo', () => {
    const state = makeBoardState(
      [fighter(30, { skills: knows(ROAR.id) })],
      [wild(10), wild(10)],
      {
        slots: { player: 1, enemy: 2 },
        cells: { player: [at(1, 4)], enemy: [at(2, 2), at(2, 1)] },
      },
      { idleEnemies: true },
    );
    const { state: after, events } = playVez(
      state,
      skill(1, at(2, 2)),
      catalog,
    );
    expect(
      eventsOf(events, 'status_applied').map((event) => event.position),
    ).toEqual([0, 1]);
    for (const enemy of after.enemy.team) {
      expect(enemy.provokedBy?.position).toBe(0);
    }
  });

  it('provocar de novo troca o provocador e recomeça as 2 vezes', () => {
    const state = makeBoardState(
      [fighter(30), fighter(30, { skills: knows(PROVOKE.id) })],
      [wild(10, PROVOKED_BY_PLAYER)],
      {
        slots: { player: 2, enemy: 1 },
        cells: { player: [at(0, 4), at(1, 4)], enemy: [at(1, 2)] },
        queue: [{ side: 'player', position: 1 }],
      },
      { idleEnemies: true },
    );
    state.enemy.team[0]!.provokedTurns = 1;
    const { state: after, events } = playVez(
      state,
      { position: 1, action: { type: 'skill', slot: 1, target: at(1, 2) } },
      catalog,
    );
    expect(eventsOf(events, 'effect_failed')).toEqual([]);
    expect(after.enemy.team[0]!.provokedBy).toEqual({
      side: 'player',
      position: 1,
      teamIndex: 1,
    });
    expect(after.enemy.team[0]!.provokedTurns).toBe(2);
  });

  it('acaba no começo da vez dele se o provocador saiu do tabuleiro', () => {
    const state = makeBoardState(
      [fighter(30), fighter(30)],
      [wild(10, PROVOKED_BY_PLAYER)],
      {
        cells: { player: [at(1, 4)], enemy: [at(1, 1)] },
        queue: [
          { side: 'player', position: 0 },
          { side: 'enemy', position: 0 },
        ],
      },
      { idleEnemies: true },
    );
    state.player.activeIndices[0] = 1;
    state.queue[0]!.teamIndex = 1;
    const { state: after, events } = playVez(state, WAIT, catalog);
    const started = events.findIndex(
      (event) => event.type === 'vez_started' && event.side === 'enemy',
    );
    const ended = events.findIndex(
      (event) => event.type === 'status_ended' && event.status === 'provoked',
    );
    expect(ended).toBeGreaterThan(started);
    expect(after.enemy.team[0]!.provokedTurns).toBeUndefined();
  });

  it('acaba no começo da vez dele se o provocador caiu', () => {
    const state = makeBoardState(
      [fighter(30, { currentHp: 0 }), fighter(20)],
      [wild(10, PROVOKED_BY_PLAYER)],
      {
        slots: { player: 2, enemy: 1 },
        cells: { player: [at(0, 4), at(1, 4)], enemy: [at(1, 1)] },
        queue: [
          { side: 'player', position: 1 },
          { side: 'enemy', position: 0 },
        ],
      },
      { idleEnemies: true },
    );
    const { events } = playVez(
      state,
      { position: 1, action: { type: 'wait' } },
      catalog,
    );
    expect(events).toContainEqual({
      type: 'status_ended',
      side: 'enemy',
      position: 0,
      status: 'provoked',
    });
  });

  describe('as recusas do jogador Provocado', () => {
    const provokedPlayer = (provokerCell: ReturnType<typeof at>): BoardState =>
      makeBoardState(
        [
          fighter(30, {
            currentHp: 100,
            skills: knows(SCRATCH.id, GROWL.id),
            provokedTurns: 2,
            provokedBy: { side: 'enemy', position: 0, teamIndex: 0 },
          }),
          fighter(10),
        ],
        [wild(10), wild(10)],
        {
          slots: { player: 1, enemy: 2 },
          cells: { player: [at(1, 4)], enemy: [provokerCell, at(1, 3)] },
        },
        {
          idleEnemies: true,
          bag: [{ itemId: POTION, quantity: 1, used: 0 }],
        },
      );
    const refusal = (state: BoardState, input: BoardInput) => {
      const outcome = applyBoardVez(state, input, catalog, always(0.5));
      return 'error' in outcome ? outcome.error : null;
    };

    it('recusa a Técnica sem dano', () => {
      expect(refusal(provokedPlayer(at(0, 3)), skill(2))).toBe(
        PROVOKED_ATTACK_ONLY,
      );
    });

    it('recusa a mira que não pega o provocador quando dá para pegar', () => {
      const state = provokedPlayer(at(0, 3));
      expect(refusal(state, skill(1, at(1, 3)))).toBe(PROVOKED_AIM);
      expect(refusal(state, skill(1, at(0, 3)))).toBeNull();
    });

    it('sem como pegar o provocador, mira em qualquer inimigo', () => {
      expect(refusal(provokedPlayer(at(1, 0)), skill(1, at(1, 3)))).toBeNull();
    });

    it('deixa livres a espera, o item, a troca e a fuga', () => {
      const state = provokedPlayer(at(0, 3));
      expect(refusal(state, WAIT)).toBeNull();
      expect(
        refusal(state, {
          position: 0,
          action: { type: 'item', item_id: POTION, team_index: 0 },
        }),
      ).toBeNull();
      expect(
        refusal(state, {
          position: 0,
          action: { type: 'switch', team_index: 1 },
        }),
      ).toBeNull();
      expect(
        refusal(state, { position: 0, action: { type: 'flee' } }),
      ).toBeNull();
    });
  });
});

describe('o Guardado (creature-roles/04)', () => {
  const guarded = (guardPosition: number): Partial<Combatant> => ({
    guardedBy: { position: guardPosition, teamIndex: guardPosition },
  });

  it('o Escudo Vivo recusa a mira em si mesmo e guarda o aliado ao lado', () => {
    const state = makeBoardState(
      [fighter(30, { skills: knows(GUARD.id) }), fighter(10)],
      [wild(5)],
      {
        slots: { player: 2, enemy: 1 },
        cells: { player: [at(1, 4), at(2, 4)], enemy: [at(1, 0)] },
        queue: [
          { side: 'player', position: 0 },
          { side: 'player', position: 1 },
          { side: 'enemy', position: 0 },
        ],
      },
      { idleEnemies: true },
    );
    const outcome = applyBoardVez(
      state,
      skill(1, at(1, 4)),
      catalog,
      always(0.5),
    );
    expect(outcome).toEqual({ error: GUARD_ALLY });
    const { state: after } = playVez(state, skill(1, at(2, 4)), catalog);
    expect(after.player.team[1]!.guardedBy).toEqual({
      position: 0,
      teamIndex: 0,
    });
  });

  /** O jogador em (1,4) bate no inimigo 0 em (1,3); o guarda-costas é o inimigo 1. */
  function guardedEnemy(
    guardCell: ReturnType<typeof at>,
    overrides: Partial<Combatant> = {},
    targetCell = at(1, 3),
  ): BoardState {
    return makeBoardState(
      [fighter(30, { skills: knows(SCRATCH.id, STING.id, LANCE.id) })],
      [wild(10, { ...guarded(1), ...overrides }), wild(10)],
      {
        slots: { player: 1, enemy: 2 },
        cells: { player: [at(1, 4)], enemy: [targetCell, guardCell] },
      },
      { idleEnemies: true },
    );
  }

  it('o golpe de um alvo vai para o guarda-costas ao lado, com o dano e os estados', () => {
    const { state, events } = playVez(
      guardedEnemy(at(0, 3)),
      skill(2, at(1, 3)),
      catalog,
    );
    expect(events).toContainEqual({
      type: 'guarded_hit',
      side: 'enemy',
      position: 0,
      guard_position: 1,
    });
    expect(eventsOf(events, 'skill_used')[0]!.cells).toEqual([at(1, 3)]);
    const [ally, guard] = state.enemy.team;
    expect(ally!.currentHp).toBe(200);
    expect(ally!.statusSlug).toBeNull();
    expect(guard!.currentHp).toBeLessThan(200);
    expect(guard!.statusSlug).toBe('burn');
  });

  it('o golpe em área pega os dois, sem desvio', () => {
    const { state, events } = playVez(
      guardedEnemy(at(0, 3), {}, at(0, 2)),
      skill(3, at(0, 2)),
      catalog,
    );
    expect(eventsOf(events, 'guarded_hit')).toEqual([]);
    for (const enemy of state.enemy.team) {
      expect(enemy.currentHp).toBeLessThan(200);
    }
  });

  it('o aliado Protegido bloqueia o golpe, sem desvio', () => {
    const { state, events } = playVez(
      guardedEnemy(at(0, 3), { isProtected: true }),
      skill(1, at(1, 3)),
      catalog,
    );
    expect(events).toContainEqual({
      type: 'blocked',
      side: 'enemy',
      position: 0,
    });
    expect(eventsOf(events, 'guarded_hit')).toEqual([]);
    expect(state.enemy.team[1]!.currentHp).toBe(200);
  });

  it('com o guarda-costas longe, o Guardado acaba e o golpe fica no aliado', () => {
    const { state, events } = playVez(
      guardedEnemy(at(1, 0)),
      skill(1, at(1, 3)),
      catalog,
    );
    expect(events).toContainEqual({
      type: 'status_ended',
      side: 'enemy',
      position: 0,
      status: 'guarded',
    });
    expect(state.enemy.team[0]!.currentHp).toBeLessThan(200);
    expect(state.enemy.team[0]!.guardedBy).toBeUndefined();
    expect(state.enemy.team[1]!.currentHp).toBe(200);
  });

  it('acaba no começo da vez do guarda-costas', () => {
    const state = makeBoardState(
      [fighter(30), fighter(10, guarded(0))],
      [wild(5)],
      {
        slots: { player: 2, enemy: 1 },
        cells: { player: [at(1, 4), at(2, 4)], enemy: [at(1, 0)] },
        queue: [{ side: 'player', position: 1 }],
      },
      { idleEnemies: true },
    );
    const { state: after, events } = playVez(
      state,
      { position: 1, action: { type: 'wait' } },
      catalog,
    );
    const started = events.findIndex(
      (event) =>
        event.type === 'vez_started' &&
        event.side === 'player' &&
        event.position === 0,
    );
    expect(events.slice(started)).toContainEqual({
      type: 'status_ended',
      side: 'player',
      position: 1,
      status: 'guarded',
    });
    expect(after.player.team[1]!.guardedBy).toBeUndefined();
  });

  it('guardar outro aliado tira o primeiro', () => {
    const state = makeBoardState(
      [
        fighter(30, { skills: knows(GUARD.id) }),
        fighter(10, guarded(0)),
        fighter(10),
      ],
      [wild(5)],
      {
        slots: { player: 3, enemy: 1 },
        cells: { player: [at(1, 4), at(2, 4), at(0, 4)], enemy: [at(1, 0)] },
        queue: [
          { side: 'player', position: 0 },
          { side: 'player', position: 1 },
          { side: 'enemy', position: 0 },
        ],
      },
      { idleEnemies: true },
    );
    const { state: after, events } = playVez(
      state,
      skill(1, at(0, 4)),
      catalog,
    );
    expect(events).toContainEqual({
      type: 'status_ended',
      side: 'player',
      position: 1,
      status: 'guarded',
    });
    expect(after.player.team[1]!.guardedBy).toBeUndefined();
    expect(after.player.team[2]!.guardedBy).toEqual({
      position: 0,
      teamIndex: 0,
    });
  });
});
