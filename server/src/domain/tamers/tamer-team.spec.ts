import {
  LEVEL_RANGE,
  SIZE_RANGE,
  SPECIES_MISSING,
  TEAM_SIZE,
  tamerTeamError,
  tooSmallFor,
} from './tamer-team.js';

const SPECIES = new Set([1, 4, 7]);
const team = (...levels: number[]) =>
  levels.map((level, index) => ({ speciesId: [1, 4, 7][index % 3], level }));

describe('tamerTeamError', () => {
  it('aceita uma equipe 3×3 com 3 Ecobeasts', () => {
    expect(tamerTeamError({ size: 3, creatures: team(5, 6, 7) }, SPECIES)).toBe(
      null,
    );
  });

  it('aceita 6 Ecobeasts nos níveis 1 e 100', () => {
    expect(
      tamerTeamError(
        { size: 1, creatures: team(1, 100, 1, 100, 1, 100) },
        SPECIES,
      ),
    ).toBe(null);
  });

  it('recusa o formato fora de 1 a 3', () => {
    expect(tamerTeamError({ size: 0, creatures: team(5) }, SPECIES)).toBe(
      SIZE_RANGE,
    );
    expect(tamerTeamError({ size: 4, creatures: team(5) }, SPECIES)).toBe(
      SIZE_RANGE,
    );
    expect(tamerTeamError({ size: 1.5, creatures: team(5) }, SPECIES)).toBe(
      SIZE_RANGE,
    );
  });

  it('recusa a equipe vazia ou com mais de 6', () => {
    expect(tamerTeamError({ size: 1, creatures: [] }, SPECIES)).toBe(TEAM_SIZE);
    expect(
      tamerTeamError(
        { size: 1, creatures: team(5, 5, 5, 5, 5, 5, 5) },
        SPECIES,
      ),
    ).toBe(TEAM_SIZE);
  });

  it('recusa a espécie fora do catálogo', () => {
    expect(
      tamerTeamError(
        { size: 1, creatures: [{ speciesId: 99, level: 5 }] },
        SPECIES,
      ),
    ).toBe(SPECIES_MISSING);
  });

  it('recusa o nível fora de 1 a 100', () => {
    expect(tamerTeamError({ size: 1, creatures: team(0) }, SPECIES)).toBe(
      LEVEL_RANGE,
    );
    expect(tamerTeamError({ size: 1, creatures: team(101) }, SPECIES)).toBe(
      LEVEL_RANGE,
    );
    expect(tamerTeamError({ size: 1, creatures: team(2.5) }, SPECIES)).toBe(
      LEVEL_RANGE,
    );
  });

  it('recusa a equipe menor que o formato', () => {
    expect(tamerTeamError({ size: 3, creatures: team(5, 5) }, SPECIES)).toBe(
      tooSmallFor(3),
    );
    expect(tooSmallFor(2)).toBe(
      'Um Domador 2×2 precisa de pelo menos 2 Ecobeasts.',
    );
  });
});
