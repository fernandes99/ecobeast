import { divisionOf, type DivisionRow } from './division.js';

const DIVISIONS: DivisionRow[] = [
  { id: 1, minGlory: 0, stepGlory: 100, lossPercent: 40 },
  { id: 2, minGlory: 300, stepGlory: 100, lossPercent: 60 },
  { id: 3, minGlory: 600, stepGlory: 100, lossPercent: 80 },
  { id: 4, minGlory: 900, stepGlory: 100, lossPercent: 100 },
  { id: 5, minGlory: 1200, stepGlory: 100, lossPercent: 125 },
];

describe('divisionOf', () => {
  it('começa no Bronze III', () => {
    expect(divisionOf(0, DIVISIONS)).toEqual({
      divisionId: 1,
      step: 3,
      stepMin: 0,
      nextGlory: 100,
      lossPercent: 40,
    });
  });

  it('o Bronze I sobe para a Prata III', () => {
    expect(divisionOf(299, DIVISIONS)).toMatchObject({
      divisionId: 1,
      step: 1,
      stepMin: 200,
      nextGlory: 300,
    });
    expect(divisionOf(300, DIVISIONS)).toMatchObject({
      divisionId: 2,
      step: 3,
      stepMin: 300,
    });
  });

  it('a Prata II vai de 400 a 499', () => {
    expect(divisionOf(440, DIVISIONS)).toMatchObject({
      divisionId: 2,
      step: 2,
      stepMin: 400,
      nextGlory: 500,
    });
  });

  it('o Diamante I não tem fim', () => {
    expect(divisionOf(1250, DIVISIONS)).toMatchObject({
      divisionId: 5,
      step: 3,
    });
    for (const glory of [1450, 5000]) {
      expect(divisionOf(glory, DIVISIONS)).toMatchObject({
        divisionId: 5,
        step: 1,
        stepMin: 1400,
        nextGlory: null,
        lossPercent: 125,
      });
    }
  });
});
