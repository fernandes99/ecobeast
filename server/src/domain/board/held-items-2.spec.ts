import { effectiveStat } from '../battle/stages.js';
import { always, eventsOf, makeEffect, makeSkill } from '../battle/testing.js';
import type { BattleCatalog, Combatant } from '../battle/types.js';
import { endureHit, equipHeldEffects } from '../items/held-effects.js';
import { startBoardBattle } from './board-engine.js';
import { roundQueue } from './queue.js';
import {
  at,
  boardCatalog,
  fighter,
  makeBoardState,
  playVez,
  wild,
} from './testing.js';

const TALISMAN = 29;
const HEART = 30;
const FEATHER = 31;
const CLAW = 32;
const ROOT = 34;
const ASLEEP: Partial<Combatant> = { statusSlug: 'sleep', sleepTurns: 99 };

const POISON_HIT = makeSkill({
  id: 120,
  category: 'special',
  range: 3,
  effects: [
    makeEffect({
      effectSlug: 'apply_status',
      statusSlug: 'poison',
      chance: 100,
    }),
  ],
});
const SMASH = makeSkill({ id: 121, power: 250, range: 3 });
const TELEPORT = makeSkill({
  id: 113,
  category: 'support',
  power: 0,
  accuracy: 0,
  cooldown: 3,
  targetSlug: 'any',
  effects: [makeEffect({ effectSlug: 'teleport', targetSlug: 'any' })],
});

function heldCatalog(): BattleCatalog {
  const catalog = boardCatalog([POISON_HIT, SMASH, TELEPORT]);
  const base = { healAmount: null, curesStatus: false, captureBonus: null };
  catalog.items.set(TALISMAN, { ...base, statusChanceFactor: 0.5 });
  catalog.items.set(HEART, { ...base, endureOnce: true });
  catalog.items.set(FEATHER, {
    ...base,
    movesFirst: true,
    statModifiers: { def: -10 },
  });
  catalog.items.set(CLAW, { ...base, statModifiers: { atk: 10 } });
  catalog.items.set(ROOT, { ...base, immovable: true });
  return catalog;
}

const catalog = heldCatalog();

function holding(itemId: number, combatant: Combatant): Combatant {
  combatant.heldItemId = itemId;
  equipHeldEffects(combatant, catalog);
  return combatant;
}

const use = (slot: number, target = at(1, 0)) => ({
  position: 0,
  action: { type: 'skill', slot, target } as const,
});

describe('os equipáveis novos (new-items/03)', () => {
  it('a luta copia o efeito do item de cada lado no começo', () => {
    const { state } = startBoardBattle(
      [fighter(30, { heldItemId: CLAW })],
      [wild(5, { heldItemId: ROOT })],
      catalog,
      always(0.5),
    );
    expect(state.player.team[0]!.held).toEqual({ statPercent: { atk: 10 } });
    expect(state.enemy.team[0]!.held).toEqual({ immovable: true });
  });

  it('a Garra soma 10% no Ataque, junto com os Pós', () => {
    const claw = holding(CLAW, fighter(30));
    expect(effectiveStat(claw, 'atk')).toBeCloseTo(10 * 1.1);
    claw.statPercent = { atk: 5 };
    expect(effectiveStat(claw, 'atk')).toBeCloseTo(10 * 1.15);
  });

  it('a Pena Veloz põe quem segura na frente da fila, com 10% menos de Defesa', () => {
    const slow = holding(FEATHER, fighter(1));
    const state = makeBoardState([slow], [wild(99)]);
    expect(roundQueue(state, always(0.5))[0]).toMatchObject({
      side: 'player',
    });
    expect(effectiveStat(slow, 'def')).toBeCloseTo(9 * 0.9);
  });

  it('entre dois com a Pena, vale a Velocidade', () => {
    const state = makeBoardState(
      [holding(FEATHER, fighter(10))],
      [holding(FEATHER, wild(20))],
    );
    expect(roundQueue(state, always(0.5))[0]).toMatchObject({
      side: 'enemy',
    });
  });

  it('o Talismã corta pela metade a chance de um status pegar', () => {
    const skills = [{ skillId: POISON_HIT.id, currentPp: 10 }];
    const plain = playVez(
      makeBoardState([fighter(30, { skills })], [wild(5)], {
        cells: { player: [at(1, 2)], enemy: [at(1, 0)] },
      }),
      use(1),
      catalog,
      always(0.6),
    );
    expect(eventsOf(plain.events, 'status_applied')).toHaveLength(1);
    const lucky = playVez(
      makeBoardState([fighter(30, { skills })], [holding(TALISMAN, wild(5))], {
        cells: { player: [at(1, 2)], enemy: [at(1, 0)] },
      }),
      use(1),
      catalog,
      always(0.6),
    );
    expect(eventsOf(lucky.events, 'status_applied')).toHaveLength(0);
  });

  it('o Coração Teimoso aguenta com 1 de HP só uma vez', () => {
    const heart = holding(HEART, wild(5, ASLEEP));
    expect(endureHit(heart, 500)).toEqual({ dealt: 199, endured: true });
    heart.currentHp = 1;
    expect(endureHit(heart, 500)).toEqual({ dealt: 500, endured: false });
  });

  it('o Coração Teimoso gera o aviso na luta', () => {
    const { state, events } = playVez(
      makeBoardState(
        [fighter(30, { skills: [{ skillId: SMASH.id, currentPp: 10 }] })],
        [holding(HEART, wild(5, { ...ASLEEP, currentHp: 3 }))],
        { cells: { player: [at(1, 2)], enemy: [at(1, 0)] } },
      ),
      use(1),
      catalog,
    );
    expect(state.enemy.team[0]!.currentHp).toBe(1);
    expect(eventsOf(events, 'endured')).toEqual([
      { type: 'endured', side: 'enemy', position: 0, item_id: HEART },
    ]);
  });

  it('a Raiz Firme não deixa o Teleporte inimigo mover quem segura', () => {
    const moth = fighter(30, {
      skills: [{ skillId: TELEPORT.id, currentPp: 5 }],
    });
    const { state, events } = playVez(
      makeBoardState([moth], [holding(ROOT, wild(5, ASLEEP))], {
        cells: { player: [at(0, 4)], enemy: [at(1, 0)] },
      }),
      {
        position: 0,
        action: {
          type: 'skill',
          slot: 1,
          target: at(1, 0),
          destination: at(2, 5),
        },
      },
      catalog,
    );
    expect(state.cells.enemy[0]).toEqual(at(1, 0));
    expect(eventsOf(events, 'held_firm')).toEqual([
      { type: 'held_firm', side: 'enemy', position: 0, item_id: ROOT },
    ]);
  });
});
