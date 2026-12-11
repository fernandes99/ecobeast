import { eventsOf } from '../battle/testing.js';
import type { Combatant } from '../battle/types.js';
import { TOXIC_POOL } from './marks.js';
import {
  at,
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';
import type { BoardState } from './types.js';

const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const catalog = boardCatalog();
catalog.groundEffects.set(TOXIC_POOL, {
  damagePercent: null,
  healPercent: null,
  statusSlug: 'poison',
  stats: [],
});

function trailer(): Combatant {
  return fighter(30, { traitSlug: 'toxic_trail' });
}

function oneOnOne(player: Combatant): BoardState {
  return makeBoardState([player], [wild(5, ASLEEP)], {
    cells: { player: [at(1, 4)], enemy: [at(1, 1)] },
  });
}

const wait = { position: 0, action: { type: 'wait' as const } };

describe('o Rastro Tóxico (new-traits/01)', () => {
  it('deixa a Poça Tóxica no hexágono de onde saiu, e não no de chegada', () => {
    const { state, events } = playVez(
      oneOnOne(trailer()),
      { ...wait, move: at(2, 4) },
      catalog,
    );
    expect(eventsOf(events, 'mark_placed')).toEqual([
      {
        type: 'mark_placed',
        cell: at(1, 4),
        ground_effect_id: TOXIC_POOL,
        remaining: 3,
      },
    ]);
    // A vez fechou a rodada 1, e a rodada 2 já tirou uma do prazo.
    expect(state.round).toBe(2);
    expect(state.marks).toEqual([
      {
        cell: at(1, 4),
        groundEffectId: TOXIC_POOL,
        remaining: 2,
        byRound: true,
      },
    ]);
  });

  it('dura o resto da rodada e mais 2 rodadas inteiras, por mais vezes que passem', () => {
    let { state } = playVez(
      oneOnOne(trailer()),
      { ...wait, move: at(2, 4) },
      catalog,
    );
    expect(state.round).toBe(2);
    expect(state.marks).toHaveLength(1);

    ({ state } = playVez(state, wait, catalog));
    expect(state.round).toBe(3);
    expect(state.marks).toHaveLength(1);

    const last = playVez(state, wait, catalog);
    expect(last.state.round).toBe(4);
    expect(last.state.marks).toEqual([]);
    expect(eventsOf(last.events, 'mark_ended')).toEqual([
      { type: 'mark_ended', cell: at(1, 4) },
    ]);
  });

  it('envenena quem está parado no rastro no fim de uma vez', () => {
    const state = oneOnOne(fighter(30));
    state.marks = [
      {
        cell: at(1, 4),
        groundEffectId: TOXIC_POOL,
        remaining: 3,
        byRound: true,
      },
    ];
    const { state: after } = playVez(state, wait, catalog);
    expect(after.player.team[0]!.statusSlug).toBe('poison');
  });

  it('sem o Traço, andar não deixa marca', () => {
    const { events } = playVez(
      oneOnOne(fighter(30)),
      { ...wait, move: at(2, 4) },
      catalog,
    );
    expect(eventsOf(events, 'mark_placed')).toEqual([]);
  });

  it('com o Traço, ficar parado não deixa marca', () => {
    const { events } = playVez(oneOnOne(trailer()), wait, catalog);
    expect(eventsOf(events, 'mark_placed')).toEqual([]);
  });

  it('as marcas das Técnicas continuam acabando por vezes', () => {
    const state = oneOnOne(fighter(30));
    state.marks = [
      { cell: at(0, 0), groundEffectId: TOXIC_POOL, remaining: 1 },
    ];
    const { state: after, events } = playVez(state, wait, catalog);
    expect(after.marks).toEqual([]);
    expect(eventsOf(events, 'mark_ended')).toEqual([
      { type: 'mark_ended', cell: at(0, 0) },
    ]);
  });
});
