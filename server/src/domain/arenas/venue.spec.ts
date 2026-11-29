import {
  type ArenaForm,
  arenaFormError,
  type LeagueForm,
  leagueFormError,
  lossMessage,
  trimmedName,
} from './venue.js';

describe('arenaFormError', () => {
  const ok: ArenaForm = {
    name: '  Arena da Brasa ',
    position: 1,
    badgeSlug: 'fire',
    badgeColor: '#E8553A',
    levelCap: null,
    marks: [{ groundEffectId: 1, count: 4 }],
    bossNpcId: 7,
  };

  it('aceita a Arena válida', () => {
    expect(arenaFormError(ok)).toBeNull();
  });

  it('recusa o nome vazio ou com mais de 40', () => {
    expect(arenaFormError({ ...ok, name: '   ' })).toBe(
      'O nome da Arena tem de ter de 1 a 40 letras.',
    );
    expect(arenaFormError({ ...ok, name: 'a'.repeat(41) })).toBe(
      'O nome da Arena tem de ter de 1 a 40 letras.',
    );
  });

  it('recusa a ordem menor que 1', () => {
    expect(arenaFormError({ ...ok, position: 0 })).toBe(
      'A ordem na ilha começa em 1.',
    );
  });

  it('recusa o símbolo fora do formato', () => {
    expect(arenaFormError({ ...ok, badgeSlug: 'Fogo!' })).toBe(
      'Símbolo inválido.',
    );
  });

  it('recusa a cor fora de #RRGGBB', () => {
    expect(arenaFormError({ ...ok, badgeColor: 'red' })).toBe(
      'A cor tem de ser #RRGGBB.',
    );
  });

  it('recusa o nível máximo fora de 1 a 100', () => {
    expect(arenaFormError({ ...ok, levelCap: 101 })).toBe(
      'O nível máximo vai de 1 a 100.',
    );
    expect(arenaFormError({ ...ok, levelCap: 0 })).toBe(
      'O nível máximo vai de 1 a 100.',
    );
  });

  it('recusa a marca repetida e o count fora de 1 a 12', () => {
    expect(
      arenaFormError({
        ...ok,
        marks: [
          { groundEffectId: 1, count: 2 },
          { groundEffectId: 1, count: 3 },
        ],
      }),
    ).toBe('Cada marca entra uma vez só.');
    expect(
      arenaFormError({ ...ok, marks: [{ groundEffectId: 1, count: 13 }] }),
    ).toBe('Cada marca vai de 1 a 12 casas.');
  });
});

describe('leagueFormError', () => {
  const ok: LeagueForm = {
    name: 'Liga de Auralis',
    requiredBadges: 12,
    members: [1, 2, 3, 4, 5],
  };

  it('aceita a Liga válida', () => {
    expect(leagueFormError(ok)).toBeNull();
  });

  it('pede 5 membros diferentes', () => {
    const text =
      'A Liga tem 4 Guardiões e o Campeão: escolha 5 NPCs diferentes.';
    expect(leagueFormError({ ...ok, members: [1, 2, 3, 4] })).toBe(text);
    expect(leagueFormError({ ...ok, members: [1, 2, 3, 4, 4] })).toBe(text);
  });

  it('pede pelo menos 1 insígnia', () => {
    expect(leagueFormError({ ...ok, requiredBadges: 0 })).toBe(
      'A Liga pede pelo menos 1 insígnia.',
    );
  });

  it('recusa o nome vazio', () => {
    expect(leagueFormError({ ...ok, name: ' ' })).toBe(
      'O nome da Liga tem de ter de 1 a 40 letras.',
    );
  });
});

describe('lossMessage', () => {
  it('nada a perder', () => {
    expect(
      lossMessage({ arenaWinners: 0, leagueWins: 0, leagueRuns: 0 }),
    ).toBeNull();
  });

  it('as insígnias', () => {
    expect(lossMessage({ arenaWinners: 1, leagueWins: 0, leagueRuns: 0 })).toBe(
      'Isso apaga a insígnia de 1 jogador.',
    );
    expect(lossMessage({ arenaWinners: 3, leagueWins: 0, leagueRuns: 0 })).toBe(
      'Isso apaga a insígnia de 3 jogadores.',
    );
  });

  it('o Hall da Fama e as tentativas', () => {
    expect(lossMessage({ arenaWinners: 0, leagueWins: 2, leagueRuns: 1 })).toBe(
      'Isso apaga 2 vitórias do Hall da Fama e 1 tentativa.',
    );
  });

  it('as duas juntas', () => {
    expect(lossMessage({ arenaWinners: 1, leagueWins: 1, leagueRuns: 2 })).toBe(
      'Isso apaga a insígnia de 1 jogador. Isso apaga 1 vitória do Hall da Fama e 2 tentativas.',
    );
  });
});

describe('trimmedName', () => {
  it('tira os espaços das pontas e junta os do meio', () => {
    expect(trimmedName('  Arena   da Brasa ')).toBe('Arena da Brasa');
  });
});
