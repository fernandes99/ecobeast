import {
  boostOf,
  EFFECT_MAXED,
  extendEffect,
  isTamerItem,
} from './tamer-effects.js';

const NOW = new Date('2027-03-28T12:00:00Z');
const at = (minutes: number) => new Date(NOW.getTime() + minutes * 60_000);

describe('os efeitos do Domador (new-items/06)', () => {
  it('reconhece o item do Domador', () => {
    expect(isTamerItem({ tamerEffectId: 1 })).toBe(true);
    expect(isTamerItem({ tamerEffectId: null })).toBe(false);
  });

  it('sem efeito ativo, começa com os minutos do item', () => {
    expect(extendEffect(null, 30, 2, NOW)).toEqual({
      value: 2,
      endsAt: at(30),
    });
  });

  it('soma o tempo ao que falta', () => {
    expect(extendEffect({ value: 2, endsAt: at(20) }, 30, 2, NOW)).toEqual({
      value: 2,
      endsAt: at(50),
    });
  });

  it('não passa de 2 horas e recusa quando já está cheio', () => {
    expect(extendEffect({ value: 2, endsAt: at(100) }, 30, 2, NOW)).toEqual({
      value: 2,
      endsAt: at(120),
    });
    expect(extendEffect({ value: 2, endsAt: at(120) }, 30, 2, NOW)).toEqual({
      error: EFFECT_MAXED,
    });
  });

  it('fica com o maior valor', () => {
    expect(
      extendEffect({ value: 1.5, endsAt: at(10) }, 30, 2, NOW),
    ).toMatchObject({ value: 2 });
    expect(
      extendEffect({ value: 3, endsAt: at(10) }, 30, 2, NOW),
    ).toMatchObject({
      value: 3,
    });
  });

  it('um vencido conta como ausente', () => {
    expect(extendEffect({ value: 3, endsAt: at(-5) }, 30, 2, NOW)).toEqual({
      value: 2,
      endsAt: at(30),
    });
    expect(boostOf({ value: 2, endsAt: at(-1) }, NOW)).toBe(1);
    expect(boostOf({ value: 2, endsAt: at(1) }, NOW)).toBe(2);
    expect(boostOf(undefined, NOW)).toBe(1);
  });
});
