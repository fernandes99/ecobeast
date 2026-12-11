import { PlayerRow, toPlayerDto } from './player.mapper.js';

type CreatureRow = PlayerRow['creatures'][number];

const CAUGHT_AT = new Date('2026-10-30T12:01:02.003Z');
const SLUGS = ['hp', 'atk', 'def', 'sp_atk', 'sp_def', 'spd'];

function creature(overrides: Partial<CreatureRow> = {}): CreatureRow {
  return {
    uid: 'c1',
    playerId: 'p1',
    speciesId: 1,
    nickname: null,
    level: 5,
    currentXp: 125,
    currentHp: 12,
    temperamentId: 3,
    traitId: 4,
    gender: 'female',
    isPrismatic: false,
    bond: 70,
    heldItemId: null,
    statusConditionId: null,
    location: 'party',
    partySlot: 1,
    originalPlayerId: 'p1',
    caughtAt: CAUGHT_AT,
    caughtZoneId: null,
    battles: 0,
    stats: SLUGS.map((slug, index) => ({
      creatureUid: 'c1',
      statId: index + 1,
      genes: slug === 'hp' ? 31 : 0,
      trainingPoints: 0,
      stat: { slug },
    })),
    skills: [
      { creatureUid: 'c1', slot: 1, skillId: 8, currentPp: 35 },
      { creatureUid: 'c1', slot: 2, skillId: 9, currentPp: 20 },
    ],
    species: {
      growthRate: { xpMultiplier: 1 },
      stats: SLUGS.map((slug) => ({
        baseValue: slug === 'hp' ? 39 : 52,
        stat: { slug },
      })),
    },
    temperament: {
      increasedStat: { slug: 'atk' },
      decreasedStat: { slug: 'def' },
    },
    ...overrides,
  };
}

function player(creatures: CreatureRow[] = []): PlayerRow {
  return {
    id: 'p1',
    name: 'Ana',
    level: 1,
    xp: 0,
    coins: 1000,
    pearls: 0,
    energy: 4,
    energyAt: new Date('2026-10-30T12:00:00.000Z'),
    createdAt: new Date('2026-10-30T12:00:00.000Z'),
    bodyTypeId: 1,
    skinPaletteId: 1,
    lastPingAt: null,
    lastPlayDay: null,
    creatures,
    inventory: [],
    appearanceParts: [{ appearancePartId: 1, paletteId: null }],
    storyMarks: [],
    leagueRun: null,
    _count: { arenas: 0 },
    tamerEffects: [],
  };
}

describe('toPlayerDto', () => {
  it('devolve o Domador com created_at em UTC e a equipe vazia', () => {
    expect(toPlayerDto(player())).toEqual({
      id: 'p1',
      name: 'Ana',
      level: 1,
      xp: 0,
      level_xp: 0,
      next_level_xp: null,
      coins: 1000,
      pearls: 0,
      tamer_effects: [],
      energy: 4,
      energy_next_at: null,
      badges: 0,
      league_run: null,
      created_at: '2026-10-30T12:00:00.000Z',
      party: [],
      inventory: [],
      appearance: {
        body_type_id: 1,
        skin_palette_id: 1,
        parts: [{ part_id: 1, palette_id: null }],
      },
      story_marks: [],
    });
  });

  it('devolve o XP do Domador com os limites do nível', () => {
    const levels = [
      {
        level: 1,
        xpTotal: 0,
        rewardCoins: 0,
        rewardItemId: null,
        rewardItemQuantity: null,
      },
      {
        level: 2,
        xpTotal: 41,
        rewardCoins: 70,
        rewardItemId: null,
        rewardItemQuantity: null,
      },
      {
        level: 3,
        xpTotal: 86,
        rewardCoins: 80,
        rewardItemId: null,
        rewardItemQuantity: null,
      },
    ];
    const dto = toPlayerDto({ ...player(), level: 2, xp: 50 }, levels);
    expect([dto.xp, dto.level_xp, dto.next_level_xp]).toEqual([50, 41, 86]);
  });

  it('devolve os Marcos da história como textos', () => {
    const row = {
      ...player(),
      storyMarks: [{ mark: 'avo_chega' }, { mark: 'sabe_da_mira' }],
    };
    expect(toPlayerDto(row).story_marks).toEqual(['avo_chega', 'sabe_da_mira']);
  });

  it('devolve a luta da vez da tentativa na Liga, e nulo sem ela', () => {
    expect(toPlayerDto(player()).league_run).toBeNull();
    expect(
      toPlayerDto({
        ...player(),
        leagueRun: { nextPosition: 4, fighting: false },
      }).league_run,
    ).toBe(4);
  });

  it('a tentativa com uma luta largada no meio já acabou', () => {
    expect(
      toPlayerDto({
        ...player(),
        leagueRun: { nextPosition: 4, fighting: true },
      }).league_run,
    ).toBeNull();
  });

  it('devolve o número de insígnias', () => {
    expect(toPlayerDto({ ...player(), _count: { arenas: 7 } }).badges).toBe(7);
  });

  it('mostra a energia com o tempo que passou e a hora do próximo ponto', () => {
    const rules = {
      maxEnergy: 10,
      regenSeconds: 600,
      battleCost: 1,
      levelUpEnergy: 5,
      refillEnergy: 10,
      refillPearlPrice: 20,
      energyCap: 99,
    };
    const dto = toPlayerDto(
      player(),
      [],
      rules,
      new Date('2026-10-30T12:25:00.000Z'),
    );
    expect(dto.energy).toBe(6);
    expect(dto.energy_next_at).toBe('2026-10-30T12:30:00.000Z');
  });

  it('converte a Mochila para o contrato do cliente', () => {
    const row = {
      ...player(),
      inventory: [{ playerId: 'p1', itemId: 4, quantity: 2 }],
    };
    expect(toPlayerDto(row).inventory).toEqual([{ item_id: 4, quantity: 2 }]);
  });

  it('converte a criatura para o contrato do cliente', () => {
    const [dto] = toPlayerDto(player([creature()])).party;

    expect(dto).toEqual({
      uid: 'c1',
      species_id: 1,
      nickname: '',
      level: 5,
      current_xp: 125,
      level_xp: 125,
      next_level_xp: 216,
      current_hp: 12,
      stats: { hp: 20, atk: 11, def: 9, sp_atk: 10, sp_def: 10, spd: 10 },
      genes: { hp: 31, atk: 0, def: 0, sp_atk: 0, sp_def: 0, spd: 0 },
      genes_total: 31,
      genes_rank: { slug: 'common', name: 'Comum' },
      training_points: { hp: 0, atk: 0, def: 0, sp_atk: 0, sp_def: 0, spd: 0 },
      temperament_id: 3,
      trait_id: 4,
      gender: 'female',
      is_prismatic: false,
      bond: 70,
      skills: [
        { skill_id: 8, current_pp: 35 },
        { skill_id: 9, current_pp: 20 },
      ],
      status_condition_id: null,
      held_item_id: null,
      original_player_id: 'p1',
      caught_at: '2026-10-30T12:01:02.003Z',
      caught_zone_id: null,
    });
  });

  it('mantém o apelido e a ordem da equipe recebida', () => {
    const { party } = toPlayerDto(
      player([
        creature({ uid: 'a', partySlot: 1, nickname: 'Brasa' }),
        creature({ uid: 'b', partySlot: 2 }),
      ]),
    );
    expect(party.map((item) => item.uid)).toEqual(['a', 'b']);
    expect(party[0]!.nickname).toBe('Brasa');
  });

  it('recalcula os stats com os stats base atuais do catálogo', () => {
    const row = creature();
    row.species.stats = row.species.stats.map((stat) => ({
      ...stat,
      baseValue: stat.stat.slug === 'atk' ? 100 : stat.baseValue,
    }));
    const [dto] = toPlayerDto(player([row])).party;
    // floor(200 · 5 / 100) + 5 = 15; aumentado: 16.
    expect(dto!.stats.atk).toBe(16);
  });

  it('calcula o XP do nível com a curva da espécie', () => {
    const row = creature();
    row.species.growthRate.xpMultiplier = 1.25;
    const [dto] = toPlayerDto(player([row])).party;
    expect(dto!.level_xp).toBe(156);
    expect(dto!.next_level_xp).toBe(270);
  });

  it('no nível 99, o próximo nível ainda existe', () => {
    const [dto] = toPlayerDto(player([creature({ level: 99 })])).party;
    expect(dto!.next_level_xp).toBe(1_000_000);
  });

  it('no nível máximo, não há próximo nível', () => {
    const [dto] = toPlayerDto(player([creature({ level: 100 })])).party;
    expect(dto!.level_xp).toBe(1_000_000);
    expect(dto!.next_level_xp).toBeNull();
  });

  it('calcula a pontuação e a raridade a partir dos Genes da criatura', () => {
    const row = creature();
    row.stats = row.stats.map((stat) => ({ ...stat, genes: 25 }));
    const [dto] = toPlayerDto(player([row])).party;
    expect(dto!.genes_total).toBe(150);
    expect(dto!.genes_rank).toEqual({ slug: 'epic', name: 'Épico' });
  });

  it('avisa se faltar um stat da criatura', () => {
    const row = creature();
    row.stats = row.stats.slice(1);
    expect(() => toPlayerDto(player([row]))).toThrow(/hp/);
  });
});
