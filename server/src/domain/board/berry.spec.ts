import { NOT_CAPTURABLE, WILD_ONLY_BERRY } from '../battle/capture.js';
import { always, eventsOf } from '../battle/testing.js';
import type { BattleCatalog, Combatant } from '../battle/types.js';
import { CANNOT_USE, NO_ITEM } from '../items/use-item.js';
import { NO_ENEMY_THERE } from './areas.js';
import { applyBoardVez, BETTER_BERRY_EATEN } from './board-engine.js';
import {
  at,
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';
import type { BoardInput, BoardState } from './types.js';

const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const SEED = 1;
const BERRY = 17;
const SWEET = 18;
const TONIC = 4;

function berryCatalog(): BattleCatalog {
  const catalog = boardCatalog();
  catalog.items.set(SEED, {
    healAmount: null,
    curesStatus: false,
    captureBonus: 1,
  });
  catalog.items.set(BERRY, {
    healAmount: null,
    curesStatus: false,
    captureBonus: null,
    captureBoost: 1.1,
  });
  catalog.items.set(SWEET, {
    healAmount: null,
    curesStatus: false,
    captureBonus: null,
    captureBoost: 1.2,
  });
  catalog.items.set(TONIC, {
    healAmount: 20,
    curesStatus: false,
    captureBonus: null,
  });
  catalog.captureRates.set(7, 45);
  return catalog;
}

const catalog = berryCatalog();
const ENEMY_CELL = at(1, 1);

function oneOnOne(
  player: Combatant = fighter(30),
  enemy: Combatant = wild(5, ASLEEP),
  overrides: Partial<BoardState> = {},
): BoardState {
  return makeBoardState(
    [player],
    [enemy],
    { cells: { player: [at(1, 4)], enemy: [ENEMY_CELL] } },
    {
      bag: [
        { itemId: SEED, quantity: 3, used: 0 },
        { itemId: BERRY, quantity: 2, used: 0 },
        { itemId: SWEET, quantity: 2, used: 0 },
        { itemId: TONIC, quantity: 1, used: 0 },
      ],
      partyFree: 1,
      ...overrides,
    },
  );
}

function berry(itemId = BERRY, target = ENEMY_CELL): BoardInput {
  return { position: 0, action: { type: 'berry', item_id: itemId, target } };
}

function refusal(state: BoardState, input: BoardInput): string | undefined {
  const outcome = applyBoardVez(state, input, catalog, always(0.5));
  return 'error' in outcome ? outcome.error : undefined;
}

function bagOf(state: BoardState, itemId: number) {
  return state.bag.find((item) => item.itemId === itemId);
}

describe('as Frutas (berries/01)', () => {
  it('a fruta gasta a vez, sai da Mochila, marca o selvagem e emite berry_eaten', () => {
    const { state, events } = playVez(oneOnOne(), berry(), catalog);
    expect(eventsOf(events, 'berry_eaten')).toEqual([
      {
        type: 'berry_eaten',
        side: 'player',
        position: 0,
        item_id: BERRY,
        target: 0,
      },
    ]);
    expect(bagOf(state, BERRY)).toMatchObject({ quantity: 1, used: 1 });
    expect(state.enemy.team[0]!.berryItemId).toBe(BERRY);
    expect(state.round).toBe(2);
  });

  it('a Semente depois da fruta usa a chance com o bônus da fruta', () => {
    // Com HP cheio, capture_rate 45 e a Semente de Vínculo: 15% sem fruta e 16,5% com a Amora.
    const seed: BoardInput = {
      position: 0,
      action: { type: 'capture', item_id: SEED, target: ENEMY_CELL },
    };
    const awake = () => oneOnOne(fighter(30), wild(5));
    const fed = playVez(awake(), berry(), catalog).state;
    fed.queue = [{ side: 'player', position: 0, teamIndex: 0 }];
    const withBerry = playVez(fed, seed, catalog, always(0.16)).events;
    expect(eventsOf(withBerry, 'capture_attempted')[0]!.success).toBe(true);

    const withoutBerry = playVez(awake(), seed, catalog, always(0.16));
    expect(eventsOf(withoutBerry.events, 'capture_attempted')[0]!.success).toBe(
      false,
    );
  });

  it('uma fruta mais forte troca a marca, e uma igual é recusada', () => {
    const fed = playVez(oneOnOne(), berry(), catalog).state;
    fed.queue = [{ side: 'player', position: 0, teamIndex: 0 }];
    expect(refusal(fed, berry())).toBe(BETTER_BERRY_EATEN);
    const sweeter = playVez(fed, berry(SWEET), catalog).state;
    expect(sweeter.enemy.team[0]!.berryItemId).toBe(SWEET);
    sweeter.queue = [{ side: 'player', position: 0, teamIndex: 0 }];
    expect(refusal(sweeter, berry())).toBe(BETTER_BERRY_EATEN);
  });

  it('recusa contra um Domador, sem gastar a fruta', () => {
    const state = oneOnOne(fighter(30), fighter(5, ASLEEP), {
      opponent: 'tamer',
    });
    expect(refusal(state, berry())).toBe(WILD_ONLY_BERRY);
    expect(bagOf(state, BERRY)).toMatchObject({ quantity: 2, used: 0 });
  });

  it('recusa um item que não está na Mochila', () => {
    const state = oneOnOne(undefined, undefined, { bag: [] });
    expect(refusal(state, berry())).toBe(NO_ITEM);
  });

  it('recusa um item que não é fruta', () => {
    expect(refusal(oneOnOne(), berry(SEED))).toBe(CANNOT_USE);
    expect(refusal(oneOnOne(), berry(TONIC))).toBe(CANNOT_USE);
  });

  it('recusa um hexágono sem selvagem', () => {
    expect(refusal(oneOnOne(), berry(BERRY, at(3, 3)))).toBe(NO_ENEMY_THERE);
  });

  it('recusa um selvagem que não pode ser capturado', () => {
    const state = oneOnOne(fighter(30), wild(5, { ...ASLEEP, speciesId: 99 }));
    catalog.captureRates.set(99, 0);
    expect(refusal(state, berry())).toBe(NOT_CAPTURABLE);
  });

  it('as ações item e capture recusam a fruta', () => {
    expect(
      refusal(oneOnOne(), {
        position: 0,
        action: { type: 'item', item_id: BERRY, team_index: 0 },
      }),
    ).toBe(CANNOT_USE);
    expect(
      refusal(oneOnOne(), {
        position: 0,
        action: { type: 'capture', item_id: BERRY, target: ENEMY_CELL },
      }),
    ).toBe(CANNOT_USE);
  });

  it('quem lança dormindo ainda lança', () => {
    const { state, events } = playVez(
      oneOnOne(fighter(30, ASLEEP)),
      berry(),
      catalog,
    );
    expect(eventsOf(events, 'berry_eaten')).toHaveLength(1);
    expect(state.enemy.team[0]!.berryItemId).toBe(BERRY);
  });
});
