import { CatalogRows, toBattleCatalog } from './battle-catalog.js';

type SkillRow = CatalogRows['skills'][number];

function skill(overrides: Partial<SkillRow> = {}): SkillRow {
  return {
    id: 2,
    slug: 'rugido_feroz',
    name: 'Rugido Feroz',
    description: '',
    elementId: 13,
    skillCategoryId: 3,
    power: 0,
    accuracy: 100,
    maxPp: 40,
    priority: 0,
    critStage: 0,
    skillTargetId: 1,
    makesContact: false,
    minHits: 1,
    maxHits: 1,
    areaShapeId: 1,
    range: 1,
    pierces: false,
    groundEffectId: null,
    groundTurns: null,
    cooldown: 0,
    element: { slug: 'instinct' },
    areaShape: { slug: 'single' },
    skillCategory: { slug: 'support' },
    skillTarget: { slug: 'enemy' },
    effects: [],
    ...overrides,
  };
}

function effect(
  overrides: Partial<SkillRow['effects'][number]> = {},
): SkillRow['effects'][number] {
  return {
    id: 1,
    skillId: 2,
    effectTypeId: 2,
    sortOrder: 1,
    chance: 100,
    skillTargetId: null,
    statusConditionId: null,
    statId: null,
    stages: null,
    percent: null,
    value: null,
    weatherId: null,
    minTurns: null,
    effectType: { slug: 'heal' },
    skillTarget: null,
    statusCondition: null,
    stat: null,
    ...overrides,
  };
}

const NO_ROWS: CatalogRows = {
  skills: [],
  efficacy: [],
  immunities: [],
  items: [],
  species: [],
  groundEffects: [],
};

describe('toBattleCatalog', () => {
  it('monta os itens com o que a regra de uso precisa', () => {
    const { items } = toBattleCatalog({
      ...NO_ROWS,
      items: [
        {
          id: 4,
          healAmount: 20,
          curesStatus: false,
          captureBonus: null,
          captureBoost: null,
          xpBoost: null,
          endTurnHeal: null,
        },
      ],
    });
    expect(items.get(4)).toEqual({
      battleStatSlug: null,
      healAmount: 20,
      curesStatus: false,
      captureBonus: null,
      captureBoost: null,
      xpBoost: null,
      endTurnHeal: null,
    });
  });

  it('traz o bônus das Sementes, das frutas e dos equipáveis, a taxa e o XP base de cada espécie', () => {
    const { items, captureRates, xpYields } = toBattleCatalog({
      ...NO_ROWS,
      items: [
        {
          id: 1,
          healAmount: null,
          curesStatus: false,
          captureBonus: 2,
          captureBoost: null,
          xpBoost: null,
          endTurnHeal: null,
        },
        {
          id: 17,
          healAmount: null,
          curesStatus: false,
          captureBonus: null,
          captureBoost: 1.1,
          xpBoost: null,
          endTurnHeal: null,
        },
        {
          id: 19,
          healAmount: null,
          curesStatus: false,
          captureBonus: null,
          captureBoost: null,
          xpBoost: 1.05,
          endTurnHeal: null,
        },
        {
          id: 20,
          healAmount: null,
          curesStatus: false,
          captureBonus: null,
          captureBoost: null,
          xpBoost: null,
          endTurnHeal: 16,
        },
      ],
      species: [{ id: 7, captureRate: 45, baseXpYield: 62 }],
    });
    expect(items.get(1)!.captureBonus).toBe(2);
    expect(items.get(17)!.captureBoost).toBe(1.1);
    expect(items.get(19)!.xpBoost).toBe(1.05);
    expect(items.get(20)!.endTurnHeal).toBe(16);
    expect(captureRates.get(7)).toBe(45);
    expect(xpYields.get(7)).toBe(62);
  });

  it('monta a Técnica com os slugs que as regras usam', () => {
    const { skills } = toBattleCatalog({ ...NO_ROWS, skills: [skill()] });
    expect(skills.get(2)).toEqual({
      id: 2,
      elementId: 13,
      elementSlug: 'instinct',
      category: 'support',
      power: 0,
      accuracy: 100,
      maxPp: 40,
      cooldown: 0,
      priority: 0,
      critStage: 0,
      minHits: 1,
      maxHits: 1,
      targetSlug: 'enemy',
      effects: [],
      areaShape: 'single',
      range: 1,
      pierces: false,
      groundEffectId: null,
      groundTurns: null,
    });
  });

  it('leva a forma, o alcance e a marca no chão da Técnica (board-battle/02)', () => {
    const { skills } = toBattleCatalog({
      ...NO_ROWS,
      skills: [
        skill({
          areaShape: { slug: 'line' },
          areaShapeId: 2,
          range: 3,
          pierces: true,
          groundEffectId: 1,
          groundTurns: 6,
        }),
      ],
    });
    expect(skills.get(2)).toMatchObject({
      areaShape: 'line',
      range: 3,
      pierces: true,
      groundEffectId: 1,
      groundTurns: 6,
    });
  });

  it('traz o que cada marca no chão faz', () => {
    const { groundEffects } = toBattleCatalog({
      ...NO_ROWS,
      groundEffects: [
        {
          id: 1,
          damagePercent: 6,
          healPercent: null,
          statusCondition: null,
          stats: [],
          blocks: false,
        },
        {
          id: 2,
          damagePercent: null,
          healPercent: 6,
          statusCondition: { slug: 'freeze' },
          stats: [{ stages: -1, stat: { slug: 'accuracy' } }],
          blocks: true,
        },
      ],
    });
    expect(groundEffects.get(1)).toEqual({
      damagePercent: 6,
      healPercent: null,
      statusSlug: null,
      stats: [],
      blocks: false,
    });
    expect(groundEffects.get(2)).toEqual({
      damagePercent: null,
      healPercent: 6,
      statusSlug: 'freeze',
      stats: [{ statSlug: 'accuracy', stages: -1 }],
      blocks: true,
    });
  });

  it('monta os efeitos na ordem das linhas', () => {
    const rows = [
      effect({
        effectType: { slug: 'modify_stat' },
        chance: 20,
        skillTarget: { slug: 'enemy' },
        stat: { slug: 'atk' },
        stages: -1,
      }),
      effect({
        effectType: { slug: 'apply_status' },
        statusCondition: { slug: 'burn' },
      }),
      effect({ effectType: { slug: 'recoil' }, percent: 33 }),
    ];
    const { skills } = toBattleCatalog({
      ...NO_ROWS,
      skills: [skill({ effects: rows })],
    });
    expect(skills.get(2)!.effects).toEqual([
      {
        effectSlug: 'modify_stat',
        chance: 20,
        targetSlug: 'enemy',
        statusSlug: null,
        statSlug: 'atk',
        stages: -1,
        percent: null,
        value: null,
      },
      {
        effectSlug: 'apply_status',
        chance: 100,
        targetSlug: null,
        statusSlug: 'burn',
        statSlug: null,
        stages: null,
        percent: null,
        value: null,
      },
      {
        effectSlug: 'recoil',
        chance: 100,
        targetSlug: null,
        statusSlug: null,
        statSlug: null,
        stages: null,
        percent: 33,
        value: null,
      },
    ]);
  });

  it('indexa a efetividade por atacante e defensor', () => {
    const { efficacy } = toBattleCatalog({
      ...NO_ROWS,
      efficacy: [
        { attackerElementId: 1, defenderElementId: 3, multiplier: 2 },
        { attackerElementId: 4, defenderElementId: 5, multiplier: 0 },
      ],
    });
    expect(efficacy.get('1:3')).toBe(2);
    expect(efficacy.get('4:5')).toBe(0);
  });

  it('junta os Elementos imunes de cada status', () => {
    const { statusImmunities } = toBattleCatalog({
      ...NO_ROWS,
      immunities: [
        { elementId: 1, statusCondition: { slug: 'burn' } },
        { elementId: 9, statusCondition: { slug: 'poison' } },
        { elementId: 8, statusCondition: { slug: 'poison' } },
      ],
    });
    expect(statusImmunities.get('burn')).toEqual([1]);
    expect(statusImmunities.get('poison')).toEqual([9, 8]);
  });
});
