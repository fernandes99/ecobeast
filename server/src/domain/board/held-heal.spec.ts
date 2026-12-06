import { eventsOf } from '../battle/testing.js';
import type { BattleCatalog, Combatant } from '../battle/types.js';
import {
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';
import type { BoardInput } from './types.js';

const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const SAP = 20;
const RIBBON = 19;
const wait: BoardInput = { position: 0, action: { type: 'wait' } };

function sapCatalog(): BattleCatalog {
  const catalog = boardCatalog();
  catalog.items.set(SAP, {
    healAmount: null,
    curesStatus: false,
    captureBonus: null,
    endTurnHeal: 16,
  });
  catalog.items.set(RIBBON, {
    healAmount: null,
    curesStatus: false,
    captureBonus: null,
    xpBoost: 1.05,
  });
  return catalog;
}

const catalog = sapCatalog();

function withSap(overrides: Partial<Combatant> = {}): Combatant {
  return fighter(30, { heldItemId: SAP, currentHp: 100, ...overrides });
}

describe('a Seiva Restauradora (held-items/01)', () => {
  it('cura 1/16 do HP máximo no fim da vez de quem segura', () => {
    const { state, events } = playVez(
      makeBoardState([withSap()], [wild(5, ASLEEP)]),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')).toEqual([
      {
        type: 'held_heal',
        side: 'player',
        position: 0,
        item_id: SAP,
        amount: 12,
        hp: 112,
      },
    ]);
    expect(state.player.team[0]!.currentHp).toBe(112);
  });

  it('não passa do HP máximo', () => {
    const { events } = playVez(
      makeBoardState([withSap({ currentHp: 195 })], [wild(5, ASLEEP)]),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')[0]).toMatchObject({
      amount: 5,
      hp: 200,
    });
  });

  it('cura no mínimo 1', () => {
    const tiny = withSap({
      currentHp: 5,
      stats: { hp: 10, atk: 10, def: 9, sp_atk: 11, sp_def: 9, spd: 30 },
    });
    const { events } = playVez(
      makeBoardState([tiny], [wild(5, ASLEEP)]),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')[0]).toMatchObject({
      amount: 1,
      hp: 6,
    });
  });

  it('com o HP cheio, não cura', () => {
    const { events } = playVez(
      makeBoardState([withSap({ currentHp: 200 })], [wild(5, ASLEEP)]),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')).toEqual([]);
  });

  it('cura depois do dano do veneno', () => {
    const { events } = playVez(
      makeBoardState([withSap({ statusSlug: 'poison' })], [wild(5, ASLEEP)]),
      wait,
      catalog,
    );
    const types = events.map((event) => event.type);
    const heal = types.indexOf('held_heal');
    expect(heal).toBeGreaterThan(-1);
    expect(types.indexOf('status_damage')).toBeGreaterThan(-1);
    expect(types.indexOf('status_damage')).toBeLessThan(heal);
  });

  it('quem caiu com o veneno não é curado', () => {
    const { events } = playVez(
      makeBoardState(
        [withSap({ statusSlug: 'poison', currentHp: 1 }), fighter(30)],
        [wild(5, ASLEEP)],
      ),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')).toEqual([]);
  });

  it('não cura no fim da vez de outro Ecobeast', () => {
    const { events } = playVez(
      makeBoardState([fighter(30), withSap()], [wild(5, ASLEEP)], {
        slots: { player: 2, enemy: 1 },
      }),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')).toEqual([]);
  });

  it('um item sem end_turn_heal não cura', () => {
    const { events } = playVez(
      makeBoardState([withSap({ heldItemId: RIBBON })], [wild(5, ASLEEP)]),
      wait,
      catalog,
    );
    expect(eventsOf(events, 'held_heal')).toEqual([]);
  });
});
