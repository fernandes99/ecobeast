import { always, eventsOf, makeEffect, makeSkill } from '../battle/testing.js';
import type { Combatant, Spot } from '../battle/types.js';
import { applyBoardVez } from './board-engine.js';
import {
  EXTRA_VEZ_CHAIN,
  EXTRA_VEZ_SELF,
  EXTRA_VEZ_TWICE,
} from './extra-vez.js';
import {
  at,
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  SCRATCH,
  wild,
} from './testing.js';
import type { BoardInput, BoardState } from './types.js';

const BIS = makeSkill({
  id: 163,
  category: 'support',
  power: 0,
  accuracy: 0,
  targetSlug: 'ally',
  range: 2,
  cooldown: 5,
  effects: [makeEffect({ effectSlug: 'extra_vez' })],
});
const catalog = boardCatalog([BIS]);
const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const ME = at(1, 4);
const ALLY = at(2, 4);

const galafly = () =>
  fighter(30, {
    skills: [
      { skillId: BIS.id, currentPp: 5 },
      { skillId: SCRATCH.id, currentPp: 35 },
    ],
  });

function field(
  ally: Partial<Combatant> = {},
  queue: Spot[] = [
    { side: 'player', position: 0 },
    { side: 'player', position: 1 },
    { side: 'enemy', position: 0 },
  ],
): BoardState {
  return makeBoardState([galafly(), fighter(10, ally)], [wild(5, ASLEEP)], {
    slots: { player: 2, enemy: 1 },
    cells: { player: [ME, ALLY], enemy: [at(1, 0)] },
    queue,
  });
}

const bis = (target = ALLY): BoardInput => ({
  position: 0,
  action: { type: 'skill', slot: 1, target },
});
const refusal = (state: BoardState, input: BoardInput) => {
  const outcome = applyBoardVez(state, input, catalog, always(0.5));
  return 'error' in outcome ? outcome.error : null;
};

describe('a vez a mais (creature-roles/08)', () => {
  it('o aliado age logo depois de quem usou, com andar e agir, e depois na vez de sempre', () => {
    const given = playVez(field(), bis(), catalog);
    expect(eventsOf(given.events, 'extra_vez')).toEqual([
      { type: 'extra_vez', side: 'player', position: 1 },
    ]);
    expect(given.state.queue[0]).toMatchObject({
      side: 'player',
      position: 1,
      extra: true,
    });
    expect(given.state.queue[1]).toMatchObject({ side: 'player', position: 1 });
    expect(given.state.queue[1]!.extra).toBeUndefined();

    const extra = playVez(
      given.state,
      { position: 1, move: at(2, 3), action: { type: 'wait' } },
      catalog,
    );
    expect(extra.state.cells.player[1]).toEqual(at(2, 3));
    expect(extra.state.queue[0]).toMatchObject({ side: 'player', position: 1 });
    expect(extra.state.queue[0]!.extra).toBeUndefined();
  });

  it('um aliado que já agiu nesta rodada também ganha', () => {
    const state = field({}, [
      { side: 'player', position: 0 },
      { side: 'enemy', position: 0 },
    ]);
    const { state: after } = playVez(state, bis(), catalog);
    expect(after.queue[0]).toMatchObject({ position: 1, extra: true });
  });

  it('recusa em quem usou, sem gastar PP nem cooldown', () => {
    const state = field();
    expect(refusal(state, bis(ME))).toBe(EXTRA_VEZ_SELF);
    expect(state.player.team[0]!.skills[0]!.currentPp).toBe(5);
  });

  it('recusa um aliado que já ganhou nesta rodada, e aceita na seguinte', () => {
    expect(refusal(field({ extraVezRound: 1 }), bis())).toBe(EXTRA_VEZ_TWICE);
    expect(refusal(field({ extraVezRound: 0 }), bis())).toBeNull();
  });

  it('recusa na vez a mais', () => {
    const state = field();
    state.queue[0]!.extra = true;
    expect(refusal(state, bis())).toBe(EXTRA_VEZ_CHAIN);
  });

  it('a vez a mais conta como uma vez: quem dorme a perde', () => {
    const { state } = playVez(field(ASLEEP), bis(), catalog);
    const { events } = playVez(
      state,
      { position: 1, action: { type: 'wait' } },
      catalog,
    );
    expect(eventsOf(events, 'cannot_act')).toContainEqual(
      expect.objectContaining({ side: 'player', position: 1 }),
    );
  });

  it('o aliado que sai antes perde a vez a mais', () => {
    const state = field({}, [
      { side: 'player', position: 0 },
      { side: 'player', position: 1 },
      { side: 'enemy', position: 0 },
    ]);
    state.queue.splice(1, 0, { ...state.queue[1]!, extra: true });
    state.player.activeIndices[1] = null;
    state.cells.player[1] = null;
    const { state: after } = playVez(
      state,
      { position: 0, action: { type: 'wait' } },
      catalog,
    );
    expect(after.queue.some((entry) => entry.extra)).toBe(false);
  });
});
