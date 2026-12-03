import { totalXpForLevel } from '../rules/xp-curve.js';
import { splitXp, xpYield } from './xp.js';

describe('xpYield', () => {
  it('é floor(xp base · (nível do inimigo + 3) ÷ 7)', () => {
    expect(xpYield(62, 5)).toBe(70);
    expect(xpYield(62, 15)).toBe(159);
    expect(xpYield(142, 35)).toBe(770);
  });

  it('3 selvagens de nível 2 e 3 sobem um nível 5 para o 6', () => {
    const earned = xpYield(62, 2) + xpYield(62, 3) * 2;
    expect(earned).toBeGreaterThanOrEqual(
      totalXpForLevel(1, 6) - totalXpForLevel(1, 5),
    );
  });
});

describe('splitXp', () => {
  it('divide em partes iguais, arredondando para baixo', () => {
    expect(splitXp(44, 1)).toBe(44);
    expect(splitXp(44, 2)).toBe(22);
    expect(splitXp(44, 3)).toBe(14);
  });

  it('dá pelo menos 1 para cada um', () => {
    expect(splitXp(2, 6)).toBe(1);
    expect(splitXp(0, 1)).toBe(1);
  });
});
