import { always, eventsOf, makeEffect, makeSkill } from '../battle/testing.js';
import type { AreaShape, Combatant } from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';
import { areaOf, OBSTACLE_IN_PATH } from './areas.js';
import { applyBoardVez } from './board-engine.js';
import { entryCellsFor, reachable } from './board.js';
import { OBSTACLE_ON_CREATURE } from './obstacle.js';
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

const HONEYCOMB = 13;
const mark = (
  groundEffectId: number,
  turns: number,
  areaShape: AreaShape = 'single',
) =>
  ({
    category: 'support',
    power: 0,
    accuracy: 0,
    range: 2,
    areaShape,
    groundEffectId,
    groundTurns: turns,
  }) as const;
const WALL = makeSkill({ id: 164, ...mark(HONEYCOMB, 6) });
const HIVE = makeSkill({ id: 165, ...mark(HONEYCOMB, 4, 'triangle') });
const BONFIRE = makeSkill({ id: 148, ...mark(FIRE_GROUND, 6) });
const BEAM = makeSkill({ id: 90, power: 45, areaShape: 'line', range: 3 });
const BLOW = makeSkill({
  id: 156,
  category: 'special',
  power: 40,
  range: 2,
  effects: [makeEffect({ effectSlug: 'push', value: 1, percent: 10 })],
});
const DASH = makeSkill({
  id: 150,
  power: 55,
  areaShape: 'line',
  range: 2,
  pierces: true,
  effects: [makeEffect({ effectSlug: 'dash', targetSlug: 'self' })],
});
const SKILLS = [WALL, HIVE, BONFIRE, BEAM, BLOW, DASH];
const catalog = boardCatalog(SKILLS);
catalog.groundEffects.set(HONEYCOMB, {
  damagePercent: null,
  healPercent: null,
  statusSlug: null,
  stats: [],
  blocks: true,
});

const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };
const ME = at(1, 4);
// A reta de ME para cima: at(1, 3), at(2, 2) e at(2, 1).
const NEXT = at(1, 3);
const FOE = at(2, 2);
const BEHIND = at(2, 1);
const slot = (skill: { id: number }) =>
  SKILLS.findIndex(({ id }) => id === skill.id) + 1;

function field(obstacles: HexCoord[] = [], foe: HexCoord = FOE): BoardState {
  const state = makeBoardState(
    [
      fighter(30, {
        skills: SKILLS.map((skill) => ({ skillId: skill.id, currentPp: 10 })),
      }),
    ],
    [wild(5, ASLEEP)],
    { cells: { player: [ME], enemy: [foe] } },
  );
  state.marks = obstacles.map((cell) => ({
    cell,
    groundEffectId: HONEYCOMB,
    remaining: 6,
    blocks: true,
  }));
  return state;
}

const use = (skill: { id: number }, target: HexCoord): BoardInput => ({
  position: 0,
  action: { type: 'skill', slot: slot(skill), target },
});
const refusal = (state: BoardState, input: BoardInput) => {
  const outcome = applyBoardVez(state, input, catalog, always(0.5));
  return 'error' in outcome ? outcome.error : null;
};

describe('o Obstáculo (creature-roles/09)', () => {
  it('ninguém anda, avança ou entra no obstáculo, e o andar não passa por ele', () => {
    const state = field([NEXT]);
    expect(
      refusal(state, { position: 0, move: NEXT, action: { type: 'wait' } }),
    ).not.toBeNull();
    expect([...reachable(state, ME, 2).values()].flat()).not.toContainEqual(
      NEXT,
    );
    expect(refusal(field([NEXT], at(0, 0)), use(DASH, FOE))).toBe(
      OBSTACLE_IN_PATH,
    );

    const zone = field().board.zones.player;
    const blocked = field(zone.slice(0, 1));
    expect(entryCellsFor(blocked, 'player')).not.toContainEqual(zone[0]);
  });

  it('a Linha reta para antes do obstáculo, e quem está atrás não é atingido', () => {
    const state = field([NEXT]);
    const area = areaOf(state, { side: 'player', position: 0 }, ME, BEAM, FOE);
    expect(area).toEqual({ cells: [], foes: [] });
  });

  it('o empurrado para antes do obstáculo e toma o dano da batida', () => {
    const { state, events } = playVez(field([BEHIND]), use(BLOW, FOE), catalog);
    expect(state.cells.enemy[0]).toEqual(FOE);
    expect(eventsOf(events, 'collided')).toContainEqual(
      expect.objectContaining({ side: 'enemy', position: 0 }),
    );
  });

  it('recusa o obstáculo em cima de um Ecobeast, sem gastar PP nem cooldown', () => {
    const state = field();
    expect(refusal(state, use(WALL, FOE))).toBe(OBSTACLE_ON_CREATURE);
    expect(state.player.team[0]!.skills[slot(WALL) - 1]!.currentPp).toBe(10);

    const { state: after } = playVez(field(), use(WALL, at(1, 2)), catalog);
    expect(after.marks).toEqual([
      { cell: at(1, 2), groundEffectId: HONEYCOMB, remaining: 5, blocks: true },
    ]);
  });

  it('a Colmeia Viva pula os hexágonos com Ecobeast', () => {
    const aim = at(1, 2);
    const cells = (
      areaOf(field(), { side: 'player', position: 0 }, ME, HIVE, aim) as {
        cells: HexCoord[];
      }
    ).cells;
    expect(cells.length).toBeGreaterThan(1);
    const { state } = playVez(field([], cells[0]), use(HIVE, aim), catalog);
    expect(state.marks.map((placed) => placed.cell)).toEqual(cells.slice(1));
  });

  it('uma marca não apaga o obstáculo, e o obstáculo apaga a marca', () => {
    const kept = playVez(field([at(1, 2)]), use(BONFIRE, at(1, 2)), catalog);
    expect(kept.state.marks).toEqual([
      { cell: at(1, 2), groundEffectId: HONEYCOMB, remaining: 5, blocks: true },
    ]);

    const fire = field();
    fire.marks = [
      { cell: at(1, 2), groundEffectId: FIRE_GROUND, remaining: 6 },
    ];
    const walled = playVez(fire, use(WALL, at(1, 2)), catalog);
    expect(walled.state.marks).toEqual([
      { cell: at(1, 2), groundEffectId: HONEYCOMB, remaining: 5, blocks: true },
    ]);
  });

  it('o obstáculo some depois das vezes dele', () => {
    const state = field([NEXT]);
    state.marks[0]!.remaining = 1;
    const { state: after, events } = playVez(
      state,
      { position: 0, action: { type: 'wait' } },
      catalog,
    );
    expect(eventsOf(events, 'mark_ended')).toEqual([
      { type: 'mark_ended', cell: NEXT },
    ]);
    expect(after.marks).toEqual([]);
  });
});
