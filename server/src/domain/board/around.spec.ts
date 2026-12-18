import { always, eventsOf, makeEffect, makeSkill } from '../battle/testing.js';
import type { Combatant } from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';
import { NO_ENEMY_AROUND } from './areas.js';
import { applyBoardVez } from './board-engine.js';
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

const SPIN = makeSkill({ id: 90, areaShape: 'around', range: 1 });
const ROAR = makeSkill({
  id: 154,
  category: 'support',
  power: 0,
  areaShape: 'around',
  range: 2,
  effects: [makeEffect({ effectSlug: 'apply_status', statusSlug: 'provoked' })],
});
const raise = (statSlug: 'atk' | 'sp_atk') =>
  makeEffect({
    effectSlug: 'modify_stat',
    targetSlug: 'ally',
    statSlug,
    stages: 2,
  });
const CHEER = makeSkill({
  id: 127,
  category: 'support',
  power: 0,
  accuracy: 0,
  targetSlug: 'ally',
  areaShape: 'around',
  range: 2,
  effects: [raise('atk'), raise('sp_atk')],
});
const TEA = makeSkill({
  id: 159,
  category: 'support',
  power: 0,
  accuracy: 0,
  targetSlug: 'ally',
  areaShape: 'around',
  range: 1,
  effects: [makeEffect({ effectSlug: 'heal', percent: 25 })],
});
const RING = makeSkill({
  id: 91,
  areaShape: 'around',
  range: 1,
  groundEffectId: FIRE_GROUND,
  groundTurns: 3,
});
const catalog = boardCatalog([SPIN, ROAR, CHEER, TEA, RING]);

const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const user = (overrides: Partial<Combatant> = {}) =>
  fighter(30, {
    skills: [SPIN, ROAR, CHEER, TEA, RING].map((skill) => ({
      skillId: skill.id,
      currentPp: 10,
    })),
    ...overrides,
  });

function field(
  enemies: HexCoord[],
  allies: { cell: HexCoord; creature?: Combatant }[] = [],
  me: Combatant = user(),
): BoardState {
  const team = [me, ...allies.map((ally) => ally.creature ?? fighter(10))];
  return makeBoardState(
    team,
    enemies.map(() => wild(5, ASLEEP)),
    {
      slots: { player: team.length, enemy: enemies.length },
      cells: {
        player: [at(1, 4), ...allies.map((ally) => ally.cell)],
        enemy: enemies,
      },
    },
  );
}

const use = (slot: number, extra: Partial<BoardInput> = {}): BoardInput => ({
  position: 0,
  action: { type: 'skill', slot },
  ...extra,
});

describe('a área em volta (creature-roles/06)', () => {
  it('no Inimigo, o alcance 1 pega os inimigos vizinhos, e não os de 2 nem os aliados', () => {
    const { events } = playVez(
      field([at(1, 3), at(1, 2)], [{ cell: at(2, 4) }]),
      use(1),
      catalog,
    );
    expect(eventsOf(events, 'damage').map((event) => event.side)).toEqual([
      'enemy',
    ]);
    expect(eventsOf(events, 'damage')[0]!.position).toBe(0);
  });

  it('o Grito de Guerra em volta provoca os inimigos dos dois lados até o alcance 2', () => {
    const { state } = playVez(
      field([at(1, 3), at(1, 5), at(1, 2)]),
      use(2),
      catalog,
    );
    expect(state.enemy.team.map((enemy) => enemy.provokedTurns)).toEqual([
      2, 2, 2,
    ]);
  });

  it('no Meu time, a Ovação sobe o Ataque e o Ataque Especial de quem usa e dos aliados da área', () => {
    const { events } = playVez(
      field([at(1, 3)], [{ cell: at(2, 4) }, { cell: at(0, 0) }]),
      use(3),
      catalog,
    );
    const raised = eventsOf(events, 'stat_changed').map(
      (event) => `${event.side}:${event.position}:${event.stat}`,
    );
    expect(raised).toEqual([
      'player:0:atk',
      'player:0:sp_atk',
      'player:1:atk',
      'player:1:sp_atk',
    ]);
  });

  it('o Chá para Todos cura 25% de cada um da área, e não os inimigos', () => {
    const hurt = (hp: number) => fighter(10, { currentHp: hp });
    const { events } = playVez(
      field(
        [at(1, 3)],
        [{ cell: at(2, 4), creature: hurt(100) }],
        user({ currentHp: 100 }),
      ),
      use(4),
      catalog,
    );
    expect(
      eventsOf(events, 'healed').map((event) => [
        event.side,
        event.position,
        event.amount,
      ]),
    ).toEqual([
      ['player', 0, 50],
      ['player', 1, 50],
    ]);
  });

  it('ignora a mira mandada e sai sem mira', () => {
    const aimed = playVez(
      field([at(1, 3)]),
      { position: 0, action: { type: 'skill', slot: 1, target: at(2, 0) } },
      catalog,
    );
    expect(eventsOf(aimed.events, 'damage')).toHaveLength(1);
  });

  it('sem inimigo na área e sem marca, é recusada', () => {
    const outcome = applyBoardVez(
      field([at(1, 2)]),
      use(1),
      catalog,
      always(0.5),
    );
    expect('error' in outcome && outcome.error).toBe(NO_ENEMY_AROUND);
  });

  it('com marca, a marca vai em todos os hexágonos da área', () => {
    const { events } = playVez(field([at(1, 0)]), use(5), catalog);
    const cells = eventsOf(events, 'mark_placed').map((event) => event.cell);
    expect(cells).toHaveLength(6);
    expect(cells).toEqual(
      expect.arrayContaining([
        at(1, 3),
        at(0, 3),
        at(0, 4),
        at(2, 4),
        at(0, 5),
        at(1, 5),
      ]),
    );
  });

  it('a área é feita de onde quem usa chegou depois de andar', () => {
    const { events } = playVez(
      field([at(1, 2)]),
      use(1, { move: at(1, 3) }),
      catalog,
    );
    expect(eventsOf(events, 'damage')).toHaveLength(1);
  });
});

describe('a Égide em volta (creature-roles/07)', () => {
  const AEGIS = makeSkill({
    id: 161,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    areaShape: 'around',
    range: 1,
    effects: [makeEffect({ effectSlug: 'shield', percent: 15 })],
  });

  it('dá o escudo a quem usa e aos aliados em volta', () => {
    const me = fighter(30, { skills: [{ skillId: AEGIS.id, currentPp: 5 }] });
    const state = makeBoardState(
      [me, fighter(10), fighter(10)],
      [wild(5, ASLEEP)],
      {
        slots: { player: 3, enemy: 1 },
        cells: { player: [at(1, 4), at(2, 4), at(0, 0)], enemy: [at(1, 3)] },
      },
    );
    const { events } = playVez(state, use(1), boardCatalog([AEGIS]));
    expect(eventsOf(events, 'shielded').map((event) => event.position)).toEqual(
      [0, 1],
    );
  });
});
