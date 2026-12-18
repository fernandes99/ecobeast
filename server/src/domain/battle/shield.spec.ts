import {
  cast,
  contextOf,
  ENEMY,
  eventsOf,
  makeCatalog,
  makeCombatant,
  makeEffect,
  makeSkill,
  makeState,
  PLAYER,
} from './testing.js';
import { applyStatusDamage, clearVolatile, faintIfDown } from './status.js';
import type { Combatant } from './types.js';

const STATS = { hp: 100, atk: 10, def: 10, sp_atk: 10, sp_def: 10, spd: 10 };
const beast = (overrides: Partial<Combatant> = {}) =>
  makeCombatant({ stats: STATS, currentHp: 100, ...overrides });
const shieldSkill = (percent: number) =>
  makeSkill({
    id: 160,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'self',
    effects: [makeEffect({ effectSlug: 'shield', percent })],
  });
const fixedHit = (
  value: number,
  extra = [] as ReturnType<typeof makeEffect>[],
) =>
  makeSkill({
    id: 1,
    power: 0,
    accuracy: 100,
    effects: [makeEffect({ effectSlug: 'fixed_damage', value }), ...extra],
  });
const catalog = makeCatalog();

describe('o Escudo (creature-roles/07)', () => {
  it('dá a fração do HP máximo, soma e para no teto de 50%', () => {
    const first = cast(makeState(beast(), beast()), shieldSkill(25), catalog);
    expect(eventsOf(first.events, 'shielded')).toEqual([
      { type: 'shielded', ...PLAYER, amount: 25, shield: 25 },
    ]);
    const second = cast(first.state, shieldSkill(40), catalog);
    expect(eventsOf(second.events, 'shielded')[0]).toMatchObject({
      amount: 25,
      shield: 50,
    });
    const third = cast(second.state, shieldSkill(25), catalog);
    expect(eventsOf(third.events, 'shield_full')).toHaveLength(1);
    expect(third.state.player.team[0]!.shieldHp).toBe(50);
  });

  it('o golpe tira primeiro do escudo', () => {
    const { state, events } = cast(
      makeState(beast(), beast({ shieldHp: 50 })),
      fixedHit(30),
      catalog,
    );
    expect(eventsOf(events, 'damage')[0]).toMatchObject({
      damage: 30,
      hp: 100,
      absorbed: 30,
      shield: 20,
    });
    expect(eventsOf(events, 'shield_broken')).toHaveLength(0);
    expect(state.enemy.team[0]!.shieldHp).toBe(20);
  });

  it('o golpe que quebra o escudo tira o resto do HP', () => {
    const { state, events } = cast(
      makeState(beast(), beast({ shieldHp: 20 })),
      fixedHit(30),
      catalog,
    );
    expect(eventsOf(events, 'damage')[0]).toMatchObject({
      damage: 30,
      hp: 90,
      absorbed: 20,
      shield: 0,
    });
    expect(eventsOf(events, 'shield_broken')).toEqual([
      { type: 'shield_broken', ...ENEMY },
    ]);
    expect(state.enemy.team[0]!.shieldHp).toBeUndefined();
  });

  it('sem escudo, o evento não ganha os campos novos', () => {
    const { events } = cast(makeState(beast(), beast()), fixedHit(30), catalog);
    expect(eventsOf(events, 'damage')[0]).not.toHaveProperty('absorbed');
  });

  it('o dreno conta o dano todo, também o do escudo', () => {
    const drain = makeEffect({ effectSlug: 'drain', percent: 50 });
    const { events } = cast(
      makeState(beast({ currentHp: 40 }), beast({ shieldHp: 50 })),
      fixedHit(30, [drain]),
      catalog,
    );
    expect(eventsOf(events, 'healed')[0]).toMatchObject({ amount: 15 });
  });

  it('o item que aguenta com 1 de HP vale só para a parte do HP', () => {
    const { state, events } = cast(
      makeState(
        beast(),
        beast({ currentHp: 10, shieldHp: 20, held: { endure: true } }),
      ),
      fixedHit(60),
      catalog,
    );
    expect(state.enemy.team[0]!.currentHp).toBe(1);
    expect(eventsOf(events, 'damage')[0]).toMatchObject({
      damage: 29,
      absorbed: 20,
    });
    expect(eventsOf(events, 'endured')).toHaveLength(1);
  });

  it('o Protegido bloqueia antes do escudo', () => {
    const { state, events } = cast(
      makeState(beast(), beast({ shieldHp: 20, isProtected: true })),
      fixedHit(30),
      catalog,
    );
    expect(eventsOf(events, 'blocked')).toHaveLength(1);
    expect(state.enemy.team[0]!.shieldHp).toBe(20);
  });

  it('o veneno também tira do escudo', () => {
    const context = contextOf(
      makeState(beast(), beast({ statusSlug: 'poison', shieldHp: 5 })),
      catalog,
    );
    applyStatusDamage(context, ENEMY);
    expect(eventsOf(context.events, 'status_damage')[0]).toMatchObject({
      damage: 12,
      hp: 93,
      absorbed: 5,
      shield: 0,
    });
    expect(eventsOf(context.events, 'shield_broken')).toHaveLength(1);
  });

  it('o recuo também tira do escudo', () => {
    const recoil = makeEffect({ effectSlug: 'recoil', percent: 50 });
    const { state, events } = cast(
      makeState(beast({ shieldHp: 30 }), beast()),
      fixedHit(40, [recoil]),
      catalog,
    );
    expect(eventsOf(events, 'recoil')[0]).toMatchObject({
      damage: 20,
      hp: 100,
      absorbed: 20,
      shield: 10,
    });
    expect(state.player.team[0]!.shieldHp).toBe(10);
  });

  it('some na troca e ao cair', () => {
    const creature = beast({ shieldHp: 30 });
    clearVolatile(creature);
    expect(creature.shieldHp).toBeUndefined();

    const context = cast(
      makeState(beast(), beast({ currentHp: 5, shieldHp: 10 })),
      fixedHit(80),
      catalog,
    );
    faintIfDown(context, ENEMY);
    const { state } = context;
    expect(state.enemy.team[0]!.fainted).toBe(true);
    expect(state.enemy.team[0]!.shieldHp).toBeUndefined();
  });
});
