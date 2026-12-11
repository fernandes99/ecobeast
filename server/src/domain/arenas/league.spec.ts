import { leagueStep, leagueRunMatches, LEAGUE_SIZE } from './league.js';

describe('leagueStep', () => {
  it('a vitória contra o 1 passa para o 2', () => {
    expect(leagueStep(1, 'victory')).toEqual({
      nextPosition: 2,
      champion: false,
    });
  });

  it('a vitória contra o Campeão termina como Campeão', () => {
    expect(leagueStep(LEAGUE_SIZE, 'victory')).toEqual({
      nextPosition: null,
      champion: true,
    });
  });

  it('a derrota termina a tentativa', () => {
    expect(leagueStep(3, 'defeat')).toEqual({
      nextPosition: null,
      champion: false,
    });
  });
});

describe('leagueRunMatches', () => {
  it('vale a luta da tentativa em andamento na mesma posição', () => {
    expect(leagueRunMatches({ nextPosition: 3, fighting: true }, 3)).toBe(true);
  });

  it('não vale sem a tentativa, apagada pelo Desistir ou pela cura', () => {
    expect(leagueRunMatches(null, 5)).toBe(false);
  });

  it('não vale numa posição que não é a da tentativa', () => {
    expect(leagueRunMatches({ nextPosition: 1, fighting: true }, 5)).toBe(
      false,
    );
  });

  it('não vale numa tentativa sem luta começada', () => {
    expect(leagueRunMatches({ nextPosition: 5, fighting: false }, 5)).toBe(
      false,
    );
  });
});
