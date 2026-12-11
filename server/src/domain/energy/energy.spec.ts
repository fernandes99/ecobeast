import { describe, expect, it } from 'vitest';
import {
  changeEnergy,
  currentEnergy,
  levelUpGain,
  type EnergyRules,
} from './energy.js';

const RULES: EnergyRules = {
  maxEnergy: 10,
  regenSeconds: 600,
  battleCost: 1,
  levelUpEnergy: 5,
  refillEnergy: 10,
  refillPearlPrice: 20,
  energyCap: 99,
};
const T0 = new Date('2026-12-11T12:00:00.000Z');
const minutes = (n: number) => new Date(T0.getTime() + n * 60_000);

describe('currentEnergy', () => {
  it('com o saldo cheio, o tempo não conta e não há próximo ponto', () => {
    expect(currentEnergy({ energy: 10, at: T0 }, minutes(30), RULES)).toEqual({
      energy: 10,
      at: minutes(30),
      nextAt: null,
    });
  });

  it('acima do máximo, por recarga, o saldo não sobe nem desce com o tempo', () => {
    expect(currentEnergy({ energy: 23, at: T0 }, minutes(90), RULES)).toEqual({
      energy: 23,
      at: minutes(90),
      nextAt: null,
    });
  });

  it('antes dos 10 minutos, nada volta e o próximo ponto fica em 10 minutos', () => {
    expect(currentEnergy({ energy: 4, at: T0 }, minutes(6), RULES)).toEqual({
      energy: 4,
      at: T0,
      nextAt: minutes(10),
    });
  });

  it('devolve um ponto a cada 10 minutos e guarda o pedaço que passou', () => {
    expect(currentEnergy({ energy: 4, at: T0 }, minutes(25), RULES)).toEqual({
      energy: 6,
      at: minutes(20),
      nextAt: minutes(30),
    });
  });

  it('para no máximo, por mais tempo que tenha passado', () => {
    expect(currentEnergy({ energy: 3, at: T0 }, minutes(500), RULES)).toEqual({
      energy: 10,
      at: minutes(500),
      nextAt: null,
    });
  });

  it('uma hora no futuro (relógio voltado) não tira energia', () => {
    expect(currentEnergy({ energy: 2, at: minutes(5) }, T0, RULES).energy).toBe(2);
  });
});

describe('changeEnergy', () => {
  it('gastar do saldo cheio começa a contar agora', () => {
    const now = minutes(7);
    const current = currentEnergy({ energy: 10, at: T0 }, now, RULES);
    expect(changeEnergy(current, -1, now, RULES)).toEqual({
      energy: 9,
      at: now,
      nextAt: minutes(17),
    });
  });

  it('gastar abaixo do máximo não volta o relógio ao zero', () => {
    const now = minutes(26);
    const current = currentEnergy({ energy: 3, at: T0 }, now, RULES);
    expect(changeEnergy(current, -1, now, RULES)).toEqual({
      energy: 4,
      at: minutes(20),
      nextAt: minutes(30),
    });
  });

  it('gastar acima do máximo, ficando ainda nele, não liga o relógio', () => {
    const now = minutes(1);
    const current = currentEnergy({ energy: 15, at: T0 }, now, RULES);
    expect(changeEnergy(current, -1, now, RULES)).toEqual({
      energy: 14,
      at: now,
      nextAt: null,
    });
  });

  it('somar até o máximo ou além para o relógio', () => {
    const now = minutes(3);
    const current = currentEnergy({ energy: 2, at: T0 }, now, RULES);
    expect(changeEnergy(current, 10, now, RULES)).toEqual({
      energy: 12,
      at: now,
      nextAt: null,
    });
  });

  it('somar abaixo do máximo guarda o pedaço de tempo', () => {
    const now = minutes(4);
    const current = currentEnergy({ energy: 2, at: T0 }, now, RULES);
    expect(changeEnergy(current, 5, now, RULES)).toEqual({
      energy: 7,
      at: T0,
      nextAt: minutes(10),
    });
  });
});

describe('levelUpGain', () => {
  it('dá 5 por nível, sem passar de 10', () => {
    expect(levelUpGain(2, 1, RULES)).toBe(5);
    expect(levelUpGain(8, 1, RULES)).toBe(2);
    expect(levelUpGain(0, 2, RULES)).toBe(10);
  });

  it('não dá nada sem nível novo, nem com o saldo no máximo ou acima', () => {
    expect(levelUpGain(3, 0, RULES)).toBe(0);
    expect(levelUpGain(10, 1, RULES)).toBe(0);
    expect(levelUpGain(15, 2, RULES)).toBe(0);
  });
});
