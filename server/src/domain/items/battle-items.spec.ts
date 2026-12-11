import { makeCombatant } from '../battle/testing.js';
import {
  applyBoost,
  boostRefusal,
  DUST_LIMIT,
  isBoostItem,
} from './battle-items.js';

const FURY = {
  battleStatSlug: 'atk' as const,
  battleStatPercent: 5,
  battleStatMax: 3,
};

describe('os Pós', () => {
  it('reconhece o item que aumenta um atributo', () => {
    expect(isBoostItem(FURY)).toBe(true);
    expect(isBoostItem({ battleStatSlug: null })).toBe(false);
  });

  it('somam 5% a cada uso, até o teto de 3 no mesmo Ecobeast', () => {
    const creature = makeCombatant();
    expect(applyBoost(FURY, creature, 25)).toBe(5);
    expect(applyBoost(FURY, creature, 25)).toBe(10);
    expect(boostRefusal(FURY, creature, 25)).toBeNull();
    expect(applyBoost(FURY, creature, 25)).toBe(15);
    expect(boostRefusal(FURY, creature, 25)).toBe(DUST_LIMIT);
  });

  it('o teto é de cada item: o Pó de Escudo conta à parte', () => {
    const creature = makeCombatant();
    for (let i = 0; i < 3; i++) applyBoost(FURY, creature, 25);
    const shield = { ...FURY, battleStatSlug: 'def' as const };
    expect(boostRefusal(shield, creature, 26)).toBeNull();
    expect(applyBoost(shield, creature, 26)).toBe(5);
    expect(creature.statPercent).toEqual({ atk: 15, def: 5 });
  });
});
