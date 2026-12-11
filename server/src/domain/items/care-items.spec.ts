import { always } from '../battle/testing.js';
import {
  addTrainingPoints,
  adjustedHp,
  ALREADY_KNOWS,
  CHOOSE_FORGET,
  isCareItem,
  NEEDS_BOND,
  scrollRefusal,
  STONE_NO_EFFECT,
  stoneEvolution,
  rememberableSkills,
  rerollTemperament,
  skillSlotFor,
  STAT_MAXED,
  xpCandyRefusal,
} from './care-items.js';
import { NO_EFFECT } from './use-item.js';

describe('os itens de cuidado (new-items/04)', () => {
  it('reconhece os 4 efeitos', () => {
    expect(isCareItem({ xpAmount: 250 })).toBe(true);
    expect(isCareItem({ trainingPoints: 10 })).toBe(true);
    expect(isCareItem({ rerollsTemperament: true })).toBe(true);
    expect(isCareItem({ relearnsSkill: true })).toBe(true);
    expect(isCareItem({ xpAmount: null, relearnsSkill: false })).toBe(false);
  });

  it('a Bala não serve no nível máximo', () => {
    expect(xpCandyRefusal(99)).toBeNull();
    expect(xpCandyRefusal(100)).toBe(NO_EFFECT);
  });

  it('os Grãos somam até 252 e recusam no teto', () => {
    expect(addTrainingPoints(0, 10)).toBe(10);
    expect(addTrainingPoints(248, 10)).toBe(252);
    expect(addTrainingPoints(252, 10)).toEqual({ error: STAT_MAXED });
  });

  it('a Erva sorteia um Temperamento diferente do atual', () => {
    expect(rerollTemperament(2, [1, 2, 3], always(0))).toBe(1);
    expect(rerollTemperament(2, [1, 2, 3], always(0.99))).toBe(3);
    expect(rerollTemperament(1, [1], always(0))).toEqual({ error: NO_EFFECT });
  });

  it('a Flor lembra só Técnicas por nível até o atual que ele não sabe', () => {
    const learnset = [
      { skillId: 1, method: 'level_up', level: 1 },
      { skillId: 2, method: 'level_up', level: 8 },
      { skillId: 3, method: 'level_up', level: 20 },
      { skillId: 4, method: 'evolution', level: null },
      { skillId: 5, method: 'level_up', level: 5 },
    ];
    expect(rememberableSkills(learnset, 10, [1])).toEqual([5, 2]);
    expect(rememberableSkills(learnset, 10, [1, 2, 5])).toEqual([]);
  });

  it('a Técnica entra na vaga livre ou na escolhida', () => {
    expect(skillSlotFor([1], undefined)).toBe(2);
    expect(skillSlotFor([1, 2, 3], undefined)).toEqual({
      error: CHOOSE_FORGET,
    });
    expect(skillSlotFor([1, 2, 3], 2)).toBe(2);
    expect(skillSlotFor([1, 2, 3], 4)).toEqual({ error: CHOOSE_FORGET });
  });

  it('o HP acompanha o máximo novo', () => {
    expect(adjustedHp(50, 100, 110)).toBe(60);
    expect(adjustedHp(5, 100, 90)).toBe(1);
    expect(adjustedHp(0, 100, 110)).toBe(0);
    expect(adjustedHp(100, 100, 95)).toBe(95);
  });

  it('o Pergaminho pede o Elemento e uma Técnica nova', () => {
    const whirl = { id: 136, elementId: 6, elementName: 'Vento' };
    expect(scrollRefusal(whirl, { elementIds: [6], known: [1] })).toBeNull();
    expect(scrollRefusal(whirl, { elementIds: [1, 2], known: [] })).toBe(
      'Só um Ecobeast de Vento aprende esta Técnica.',
    );
    expect(scrollRefusal(whirl, { elementIds: [6], known: [136] })).toBe(
      ALREADY_KNOWS,
    );
  });

  it('a Pedra confere a evolução, o nível e o Vínculo', () => {
    const flora = { evolvedSpeciesId: 44, minLevel: 22, minBond: null };
    expect(stoneEvolution(flora, { level: 22, bond: 0 })).toBe(44);
    expect(stoneEvolution(flora, { level: 21, bond: 0 })).toEqual({
      error: 'Ele ainda precisa de nível 22.',
    });
    const ice = { evolvedSpeciesId: 42, minLevel: null, minBond: 220 };
    expect(stoneEvolution(ice, { level: 5, bond: 219 })).toEqual({
      error: NEEDS_BOND,
    });
    expect(stoneEvolution(ice, { level: 5, bond: 220 })).toBe(42);
    expect(stoneEvolution(undefined, { level: 50, bond: 255 })).toEqual({
      error: STONE_NO_EFFECT,
    });
  });
});
