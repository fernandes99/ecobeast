import { type BondOutcome, bondChange, MAX_BOND } from './bond.js';

function outcome(change: Partial<BondOutcome>): BondOutcome {
  return {
    bond: 100,
    won: true,
    role: 'fought',
    fainted: false,
    levelsGained: 0,
    bondBoost: 0,
    ...change,
  };
}

describe('bondChange', () => {
  it('vitória lutando dá +3', () => {
    expect(bondChange(outcome({}))).toBe(103);
  });

  it('vitória no time sem lutar dá +1', () => {
    expect(bondChange(outcome({ role: 'bench' }))).toBe(101);
  });

  it('quem começou e terminou desmaiado sem lutar não ganha a vitória', () => {
    expect(bondChange(outcome({ role: 'out' }))).toBe(100);
  });

  it('cada nível subido dá +2', () => {
    expect(bondChange(outcome({ levelsGained: 2 }))).toBe(107);
  });

  it('desmaiar tira 5 e cancela o bônus da vitória, mas não o dos níveis', () => {
    expect(bondChange(outcome({ fainted: true }))).toBe(95);
    expect(bondChange(outcome({ fainted: true, levelsGained: 1 }))).toBe(97);
  });

  it('desmaiar fora da vitória também tira 5', () => {
    expect(bondChange(outcome({ won: false, fainted: true }))).toBe(95);
  });

  it('derrota, fuga e captura sem desmaio não mudam nada', () => {
    expect(bondChange(outcome({ won: false }))).toBe(100);
    expect(bondChange(outcome({ won: false, role: 'bench' }))).toBe(100);
  });

  it('o Pingente soma 1 em cada ganho e não muda a perda', () => {
    expect(bondChange(outcome({ bondBoost: 1 }))).toBe(104);
    expect(bondChange(outcome({ bondBoost: 1, role: 'bench' }))).toBe(102);
    expect(bondChange(outcome({ bondBoost: 1, levelsGained: 2 }))).toBe(110);
    expect(bondChange(outcome({ bondBoost: 1, fainted: true }))).toBe(95);
  });

  it('não passa de 255 nem fica abaixo de 0', () => {
    expect(bondChange(outcome({ bond: 254, levelsGained: 3 }))).toBe(MAX_BOND);
    expect(bondChange(outcome({ bond: 3, fainted: true }))).toBe(0);
  });
});
