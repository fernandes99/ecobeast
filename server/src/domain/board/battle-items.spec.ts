import { always, eventsOf } from '../battle/testing.js';
import type { BattleItem } from '../battle/types.js';
import { CANNOT_FLEE, CHOOSE_WILD, DUST_LIMIT } from '../items/battle-items.js';
import { applyBoardVez } from './board-engine.js';
import {
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';

const NECTAR = 70;
const BREATH = 71;
const FURY = 72;
const SMOKE = 73;
const WHISTLE = 74;

const BASE: BattleItem = {
  healAmount: null,
  curesStatus: false,
  captureBonus: null,
};

function itemsCatalog() {
  const catalog = boardCatalog();
  catalog.items.set(NECTAR, { ...BASE, restoresPp: true });
  catalog.items.set(BREATH, { ...BASE, revivePercent: 50 });
  catalog.items.set(FURY, {
    ...BASE,
    battleStatSlug: 'atk',
    battleStatPercent: 5,
    battleStatMax: 3,
  });
  catalog.items.set(SMOKE, { ...BASE, sureFlee: true });
  catalog.items.set(WHISTLE, { ...BASE, calmTurns: 1 });
  return catalog;
}

const catalog = itemsCatalog();
const bag = [NECTAR, BREATH, FURY, SMOKE, WHISTLE].map((itemId) => ({
  itemId,
  quantity: 5,
  used: 0,
}));

describe('os consumíveis da luta (new-items/01)', () => {
  it('o Néctar enche o PP da Técnica escolhida', () => {
    const tired = fighter(30);
    tired.skills[0]!.currentPp = 5;
    const state = makeBoardState([tired], [wild(5)], {}, { bag });
    const { state: after, events } = playVez(
      state,
      {
        position: 0,
        action: { type: 'item', item_id: NECTAR, team_index: 0, skill_slot: 1 },
      },
      catalog,
    );
    const maxPp = catalog.skills.get(tired.skills[0]!.skillId)!.maxPp;
    expect(after.player.team[0]!.skills[0]!.currentPp).toBe(maxPp);
    expect(eventsOf(events, 'item_used')[0]!.pp_restored).toEqual({
      slot: 1,
      pp: maxPp,
    });
  });

  it('o Sopro de Volta levanta um caído da reserva com metade do HP', () => {
    const state = makeBoardState(
      [fighter(30), fighter(10, { currentHp: 0, fainted: true })],
      [wild(5)],
      {},
      { bag },
    );
    const { state: after, events } = playVez(
      state,
      { position: 0, action: { type: 'item', item_id: BREATH, team_index: 1 } },
      catalog,
    );
    expect(after.player.team[1]!.currentHp).toBe(100);
    expect(eventsOf(events, 'item_used')[0]).toMatchObject({ revived: true });
  });

  it('o Pó soma 5% no Ataque e recusa o quarto no mesmo Ecobeast', () => {
    const strong = fighter(30, {
      itemUses: { [FURY]: 2 },
      statPercent: { atk: 10 },
    });
    const state = makeBoardState([strong], [wild(5)], {}, { bag });
    const { state: after, events } = playVez(
      state,
      { position: 0, action: { type: 'item', item_id: FURY, team_index: 0 } },
      catalog,
    );
    expect(eventsOf(events, 'item_used')[0]!.stat_boost).toEqual({
      stat: 'atk',
      percent: 15,
    });
    after.queue = [{ side: 'player', position: 0, teamIndex: 0 }];
    after.phase = 'choose_action';
    expect(
      applyBoardVez(
        after,
        { position: 0, action: { type: 'item', item_id: FURY, team_index: 0 } },
        catalog,
        always(0.5),
      ),
    ).toEqual({ error: DUST_LIMIT });
  });

  it('a Fumaça foge sempre de um selvagem, até preso', () => {
    const stuck = fighter(30, { trappedTurns: 3 });
    const state = makeBoardState([stuck], [wild(5)], {}, { bag });
    const { state: after } = playVez(
      state,
      { position: 0, action: { type: 'item', item_id: SMOKE, team_index: 0 } },
      catalog,
    );
    expect(after.result).toBe('fled');
  });

  it('a Fumaça e o Apito não valem contra Domador', () => {
    const state = makeBoardState(
      [fighter(30)],
      [wild(5)],
      {},
      {
        bag,
        opponent: 'tamer',
        canFlee: false,
      },
    );
    expect(
      applyBoardVez(
        state,
        {
          position: 0,
          action: { type: 'item', item_id: SMOKE, team_index: 0 },
        },
        catalog,
        always(0.5),
      ),
    ).toEqual({ error: CANNOT_FLEE });
  });

  it('o Apito faz o selvagem perder a próxima vez', () => {
    const state = makeBoardState(
      [fighter(30)],
      [wild(5)],
      {
        queue: [
          { side: 'player', position: 0 },
          { side: 'enemy', position: 0 },
        ],
      },
      { bag },
    );
    const foeCell = state.cells.enemy[0]!;
    const { events } = playVez(
      state,
      {
        position: 0,
        action: {
          type: 'item',
          item_id: WHISTLE,
          team_index: 0,
          target: foeCell,
        },
      },
      catalog,
    );
    expect(eventsOf(events, 'item_used')[0]!.calmed).toEqual({
      side: 'enemy',
      position: 0,
    });
    expect(eventsOf(events, 'calmed_wait')).toHaveLength(1);
  });

  it('o Apito pede um selvagem', () => {
    const state = makeBoardState([fighter(30)], [wild(5)], {}, { bag });
    expect(
      applyBoardVez(
        state,
        {
          position: 0,
          action: { type: 'item', item_id: WHISTLE, team_index: 0 },
        },
        catalog,
        always(0.5),
      ),
    ).toEqual({ error: CHOOSE_WILD });
  });
});
