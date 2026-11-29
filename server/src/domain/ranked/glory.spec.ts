import { seededRandom } from '../exploration/seeded-random.js';
import {
  applyGlory,
  defaultTeam,
  gloryResult,
  gloryStake,
  MATCH_BANDS,
  pickOpponent,
  shadowTeam,
} from './glory.js';

describe('gloryStake', () => {
  it('vale 30 entre iguais', () => {
    expect(gloryStake(1000, 1000)).toEqual({ win: 30, loss: 30 });
  });

  it('rende mais contra quem tem mais Glória, até 60', () => {
    expect(gloryStake(1000, 1600)).toEqual({ win: 60, loss: 5 });
  });

  it('rende menos contra quem tem menos Glória, no mínimo 5', () => {
    expect(gloryStake(1000, 0)).toEqual({ win: 5, loss: 60 });
  });
});

describe('gloryResult', () => {
  it('o defensor vencido perde metade', () => {
    expect(gloryResult(1000, 1000, true, false)).toEqual({
      attackerDelta: 30,
      defenderDelta: -15,
    });
  });

  it('a metade arredonda para baixo', () => {
    expect(gloryResult(1000, 1010, true, false).defenderDelta).toBe(-15);
  });

  it('o Domador sombra não perde nada', () => {
    expect(gloryResult(1000, 1000, true, true).defenderDelta).toBe(0);
  });

  it('na derrota do atacante, o defensor não ganha', () => {
    expect(gloryResult(1000, 1000, false, false)).toEqual({
      attackerDelta: -30,
      defenderDelta: 0,
    });
  });
});

describe('applyGlory', () => {
  it('nunca fica abaixo de 0', () => {
    expect(applyGlory(10, -30)).toBe(0);
    expect(applyGlory(10, 30)).toBe(40);
  });
});

describe('MATCH_BANDS', () => {
  it('vai da faixa mais estreita à aberta', () => {
    expect(MATCH_BANDS).toHaveLength(4);
    expect(MATCH_BANDS[0]).toEqual({ glory: 100, levelSum: 9 });
    expect(MATCH_BANDS[3].glory).toBe(Infinity);
  });
});

describe('pickOpponent', () => {
  it('sorteia só entre os 10 primeiros', () => {
    const candidates = Array.from({ length: 15 }, (_, index) => index);
    const random = seededRandom(7);
    for (let i = 0; i < 200; i++) {
      expect(pickOpponent(candidates, random)).toBeLessThan(10);
    }
  });

  it('sem candidatos, nulo', () => {
    expect(pickOpponent([], seededRandom(1))).toBeNull();
  });
});

describe('shadowTeam', () => {
  it('3 espécies distintas nos níveis do time', () => {
    const team = shadowTeam([30, 31, 32], [1, 2, 3, 4], seededRandom(3));
    expect(team.map((entry) => entry.level)).toEqual([30, 31, 32]);
    expect(new Set(team.map((entry) => entry.speciesId)).size).toBe(3);
  });

  it('repete espécie só quando não há 3', () => {
    const team = shadowTeam([5, 6, 7], [9], seededRandom(3));
    expect(team.map((entry) => entry.speciesId)).toEqual([9, 9, 9]);
  });
});

describe('defaultTeam', () => {
  const day = (n: number) => new Date(2026, 0, n);

  it('a equipe pela ordem e depois o Santuário pela captura', () => {
    expect(
      defaultTeam([
        { uid: 's2', location: 'storage', partySlot: null, caughtAt: day(5) },
        { uid: 'p2', location: 'party', partySlot: 2, caughtAt: day(9) },
        { uid: 's1', location: 'storage', partySlot: null, caughtAt: day(1) },
        { uid: 'p1', location: 'party', partySlot: 1, caughtAt: day(8) },
      ]),
    ).toEqual(['p1', 'p2', 's1']);
  });

  it('com menos de 3, nulo', () => {
    expect(
      defaultTeam([
        { uid: 'p1', location: 'party', partySlot: 1, caughtAt: day(1) },
      ]),
    ).toBeNull();
  });
});
