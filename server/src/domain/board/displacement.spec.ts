import { always, eventsOf, makeEffect, makeSkill } from '../battle/testing.js';
import type { Combatant } from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';
import {
  at,
  boardCatalog,
  fighter,
  FIRE_GROUND,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';
import type { BoardInput, BoardState } from './types.js';

const pushes = (value: number) => [
  makeEffect({ effectSlug: 'push', value, percent: 10 }),
];
const BLOW = makeSkill({
  id: 156,
  category: 'special',
  power: 40,
  range: 2,
  effects: pushes(1),
});
const TYPHOON = makeSkill({
  id: 157,
  category: 'special',
  power: 65,
  accuracy: 90,
  range: 3,
  effects: pushes(2),
});
const PULL = makeSkill({
  id: 158,
  category: 'support',
  power: 0,
  accuracy: 90,
  range: 4,
  effects: [makeEffect({ effectSlug: 'pull', value: 2, percent: 10 })],
});
const catalog = boardCatalog([BLOW, TYPHOON, PULL]);

const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const PLAYER_CELL = at(1, 4);
const pusher = (overrides: Partial<Combatant> = {}) =>
  fighter(30, {
    skills: [BLOW, TYPHOON, PULL].map((skill) => ({
      skillId: skill.id,
      currentPp: 10,
    })),
    ...overrides,
  });

function field(
  enemies: HexCoord[],
  enemy: Partial<Combatant>[] = [],
  player: Combatant[] = [pusher()],
  playerCells: HexCoord[] = [PLAYER_CELL],
): BoardState {
  return makeBoardState(
    player,
    enemies.map((_, index) => wild(5, { ...ASLEEP, ...enemy[index] })),
    {
      slots: { player: player.length, enemy: enemies.length },
      cells: { player: playerCells, enemy: enemies },
    },
  );
}

const use = (slot: number, target: HexCoord): BoardInput => ({
  position: 0,
  action: { type: 'skill', slot, target },
});

describe('o Empurrar e o Puxar (creature-roles/05)', () => {
  it('o Sopro Forte empurra 1 hexágono na reta, e o Tufão empurra 2', () => {
    const blown = playVez(field([at(2, 2)]), use(1, at(2, 2)), catalog);
    expect(blown.state.cells.enemy[0]).toEqual(at(2, 1));
    expect(eventsOf(blown.events, 'displaced')).toEqual([
      {
        type: 'displaced',
        side: 'enemy',
        position: 0,
        from: at(2, 2),
        to: at(2, 1),
        path: [at(2, 1)],
        pull: false,
      },
    ]);
    expect(eventsOf(blown.events, 'collided')).toEqual([]);

    const typhoon = playVez(field([at(1, 3)]), use(2, at(1, 3)), catalog);
    expect(typhoon.state.cells.enemy[0]).toEqual(at(2, 1));
    expect(eventsOf(typhoon.events, 'displaced')[0]!.path).toEqual([
      at(2, 2),
      at(2, 1),
    ]);
  });

  it('fora das retas, vai para o vizinho que fica no tabuleiro e, no empate, para o de coluna menor', () => {
    const inside = playVez(
      field([at(2, 3)], [], [pusher()], [at(2, 5)]),
      use(1, at(2, 3)),
      catalog,
    );
    expect(inside.state.cells.enemy[0]).toEqual(at(2, 2));

    const tie = playVez(field([at(1, 2)]), use(1, at(1, 2)), catalog);
    expect(tie.state.cells.enemy[0]).toEqual(at(0, 1));
  });

  it('contra a borda, para e perde 10% do HP máximo', () => {
    const { state, events } = playVez(
      field([at(0, 2)]),
      use(1, at(0, 2)),
      catalog,
    );
    expect(state.cells.enemy[0]).toEqual(at(0, 2));
    expect(eventsOf(events, 'displaced')).toEqual([]);
    const [collided] = eventsOf(events, 'collided');
    expect(collided).toMatchObject({
      side: 'enemy',
      position: 0,
      amount: 20,
      against: null,
    });
  });

  it('o Tufão anda o que dá e bate na borda', () => {
    const { state, events } = playVez(
      field([at(2, 2)]),
      use(2, at(2, 2)),
      catalog,
    );
    expect(state.cells.enemy[0]).toEqual(at(2, 1));
    expect(eventsOf(events, 'collided')[0]!.against).toBeNull();
  });

  it('contra outro Ecobeast, os dois perdem 10% do próprio HP máximo', () => {
    const { state, events } = playVez(
      field([at(1, 3), at(2, 2)]),
      use(1, at(1, 3)),
      catalog,
    );
    expect(state.cells.enemy[0]).toEqual(at(1, 3));
    expect(eventsOf(events, 'collided')[0]).toMatchObject({
      amount: 20,
      against: { side: 'enemy', position: 1 },
    });
    expect(eventsOf(events, 'collision_damage')).toEqual([
      {
        type: 'collision_damage',
        side: 'enemy',
        position: 1,
        amount: 20,
        hp: 180,
      },
    ]);
  });

  it('quem é atingido pela batida e está Protegido não toma dano', () => {
    const { state, events } = playVez(
      field([at(1, 3), at(2, 2)], [{}, { isProtected: true }]),
      use(1, at(1, 3)),
      catalog,
    );
    expect(eventsOf(events, 'collision_damage')).toEqual([]);
    expect(eventsOf(events, 'blocked')).toEqual([
      { type: 'blocked', side: 'enemy', position: 1 },
    ]);
    expect(state.enemy.team[1]!.currentHp).toBe(200);
  });

  it('a Atração puxa 2 hexágonos e para no vizinho de quem usou', () => {
    const far = playVez(field([at(2, 1)]), use(3, at(2, 1)), catalog);
    expect(far.state.cells.enemy[0]).toEqual(at(1, 3));
    expect(eventsOf(far.events, 'displaced')[0]).toMatchObject({
      path: [at(2, 2), at(1, 3)],
      pull: true,
    });

    const near = playVez(field([at(2, 2)]), use(3, at(2, 2)), catalog);
    expect(near.state.cells.enemy[0]).toEqual(at(1, 3));

    const beside = playVez(field([at(1, 3)]), use(3, at(1, 3)), catalog);
    expect(beside.state.cells.enemy[0]).toEqual(at(1, 3));
    expect(eventsOf(beside.events, 'displaced')).toEqual([]);
    expect(eventsOf(beside.events, 'collided')).toEqual([]);
  });

  it('a Atração bate no aliado de quem puxa que está no caminho', () => {
    const { events } = playVez(
      field([at(2, 1)], [], [pusher(), fighter(10)], [PLAYER_CELL, at(2, 2)]),
      use(3, at(2, 1)),
      catalog,
    );
    expect(eventsOf(events, 'displaced')).toEqual([]);
    expect(eventsOf(events, 'collided')[0]!.against).toEqual({
      side: 'player',
      position: 1,
    });
    expect(eventsOf(events, 'collision_damage')[0]).toMatchObject({
      side: 'player',
      position: 1,
    });
  });

  it('o golpe que erra, o alvo Protegido e o que cai com o golpe não se mexem', () => {
    const missed = playVez(
      field([at(1, 3)]),
      use(2, at(1, 3)),
      catalog,
      always(0.99),
    );
    expect(eventsOf(missed.events, 'missed')).toHaveLength(1);
    expect(missed.state.cells.enemy[0]).toEqual(at(1, 3));

    const guarded = playVez(
      field([at(1, 3)], [{ isProtected: true }]),
      use(1, at(1, 3)),
      catalog,
    );
    expect(eventsOf(guarded.events, 'displaced')).toEqual([]);

    const fallen = playVez(
      field([at(1, 3)], [{ currentHp: 1 }]),
      use(1, at(1, 3)),
      catalog,
    );
    expect(eventsOf(fallen.events, 'displaced')).toEqual([]);
    expect(eventsOf(fallen.events, 'collided')).toEqual([]);
  });

  it('o item que deixa imóvel segura, e o dano vale', () => {
    const { state, events } = playVez(
      field([at(1, 3)], [{ held: { immovable: true }, heldItemId: 90 }]),
      use(1, at(1, 3)),
      catalog,
    );
    expect(state.cells.enemy[0]).toEqual(at(1, 3));
    expect(eventsOf(events, 'held_firm')).toEqual([
      { type: 'held_firm', side: 'enemy', position: 0, item_id: 90 },
    ]);
    expect(eventsOf(events, 'damage')).toHaveLength(1);
  });

  it('o Preso é empurrado', () => {
    const { state } = playVez(
      field([at(2, 2)], [{ trappedTurns: 2 }]),
      use(1, at(2, 2)),
      catalog,
    );
    expect(state.cells.enemy[0]).toEqual(at(2, 1));
  });

  it('contra o Guardado, o guarda-costas é o empurrado', () => {
    const { state, events } = playVez(
      field(
        [at(1, 3), at(0, 3)],
        [{ guardedBy: { position: 1, teamIndex: 1 } }],
      ),
      use(1, at(1, 3)),
      catalog,
    );
    expect(eventsOf(events, 'guarded_hit')).toHaveLength(1);
    expect(state.cells.enemy[0]).toEqual(at(1, 3));
    expect(state.cells.enemy[1]).toEqual(at(0, 2));
  });

  it('a queda pela batida derruba e conta para o Traço de quem usou', () => {
    const { events } = playVez(
      field(
        [at(0, 2)],
        [{ currentHp: 25 }],
        [pusher({ traitSlug: 'instinct' })],
      ),
      use(1, at(0, 2)),
      catalog,
    );
    expect(eventsOf(events, 'collided')[0]).toMatchObject({ hp: 0 });
    expect(eventsOf(events, 'fainted')).toContainEqual({
      type: 'fainted',
      side: 'enemy',
      position: 0,
    });
    expect(eventsOf(events, 'stat_changed')).toContainEqual(
      expect.objectContaining({ side: 'player', position: 0, stat: 'spd' }),
    );
  });

  it('empurrado para cima de uma marca, sofre o efeito dela no fim da vez de quem empurrou', () => {
    const state = field([at(2, 2)]);
    state.marks = [
      { cell: at(2, 1), groundEffectId: FIRE_GROUND, remaining: 6 },
    ];
    const { events } = playVez(state, use(1, at(2, 2)), catalog);
    expect(eventsOf(events, 'ground_damage')).toContainEqual(
      expect.objectContaining({ side: 'enemy', position: 0, amount: 12 }),
    );
  });
});

describe('o Escudo contra a batida e a marca (creature-roles/07)', () => {
  it('a batida dos dois tira primeiro do escudo', () => {
    const { events } = playVez(
      field([at(1, 3), at(2, 2)], [{ shieldHp: 50 }, { shieldHp: 5 }]),
      use(1, at(1, 3)),
      catalog,
    );
    expect(eventsOf(events, 'collided')[0]).toMatchObject({
      amount: 20,
      absorbed: 20,
    });
    expect(eventsOf(events, 'collision_damage')[0]).toMatchObject({
      amount: 20,
      hp: 185,
      absorbed: 5,
      shield: 0,
    });
    expect(eventsOf(events, 'shield_broken')).toEqual([
      { type: 'shield_broken', side: 'enemy', position: 1 },
    ]);
  });

  it('a marca no chão também tira do escudo', () => {
    const state = field([at(2, 2)], [{ shieldHp: 100 }]);
    state.marks = [
      { cell: at(2, 1), groundEffectId: FIRE_GROUND, remaining: 6 },
    ];
    const { events } = playVez(state, use(1, at(2, 2)), catalog);
    expect(eventsOf(events, 'ground_damage')).toContainEqual(
      expect.objectContaining({ side: 'enemy', amount: 12, absorbed: 12 }),
    );
  });
});
