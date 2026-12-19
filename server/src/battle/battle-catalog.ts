import type {
  AreaShape,
  BattleCatalog,
  BattleSkill,
  BattleSkillEffect,
  BattleStatSlug,
  StageSlug,
} from '../domain/battle/types.js';
import { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';

const SLUG = { select: { slug: true } } as const;

const SKILL_INCLUDE = {
  element: SLUG,
  areaShape: SLUG,
  skillCategory: SLUG,
  skillTarget: SLUG,
  effects: {
    orderBy: { sortOrder: 'asc' },
    include: {
      effectType: SLUG,
      skillTarget: SLUG,
      statusCondition: SLUG,
      stat: SLUG,
    },
  },
} satisfies Prisma.SkillInclude;

type SkillRow = Prisma.SkillGetPayload<{ include: typeof SKILL_INCLUDE }>;
type EffectRow = SkillRow['effects'][number];

export interface CatalogRows {
  skills: SkillRow[];
  efficacy: {
    attackerElementId: number;
    defenderElementId: number;
    multiplier: number;
  }[];
  immunities: { elementId: number; statusCondition: { slug: string } }[];
  items: {
    id: number;
    healAmount: number | null;
    curesStatus: boolean;
    captureBonus: number | null;
    captureBoost: number | null;
    xpBoost: number | null;
    endTurnHeal: number | null;
    healPercent?: number | null;
    revivePercent?: number | null;
    restoresPp?: boolean;
    battleStat?: { slug: string } | null;
    battleStatPercent?: number | null;
    battleStatMax?: number | null;
    sureFlee?: boolean;
    calmTurns?: number | null;
    statusChanceFactor?: number | null;
    endureOnce?: boolean;
    movesFirst?: boolean;
    immovable?: boolean;
    statModifiers?: { percent: number; stat: { slug: string } }[];
  }[];
  species: { id: number; captureRate: number; baseXpYield: number }[];
  groundEffects: {
    id: number;
    damagePercent: number | null;
    healPercent: number | null;
    statusCondition: { slug: string } | null;
    stats: { stages: number; stat: { slug: string } }[];
    blocks: boolean;
  }[];
}

export async function loadBattleCatalog(
  prisma: PrismaService,
): Promise<BattleCatalog> {
  const [skills, efficacy, immunities, items, species, groundEffects] =
    await Promise.all([
      prisma.skill.findMany({ include: SKILL_INCLUDE }),
      prisma.elementEfficacy.findMany(),
      prisma.statusConditionImmunity.findMany({
        select: { elementId: true, statusCondition: SLUG },
      }),
      prisma.item.findMany({
        select: {
          id: true,
          healAmount: true,
          curesStatus: true,
          captureBonus: true,
          captureBoost: true,
          xpBoost: true,
          endTurnHeal: true,
          healPercent: true,
          revivePercent: true,
          restoresPp: true,
          battleStat: SLUG,
          battleStatPercent: true,
          battleStatMax: true,
          sureFlee: true,
          calmTurns: true,
          statusChanceFactor: true,
          endureOnce: true,
          movesFirst: true,
          immovable: true,
          statModifiers: { select: { percent: true, stat: SLUG } },
        },
      }),
      prisma.species.findMany({
        select: { id: true, captureRate: true, baseXpYield: true },
      }),
      prisma.groundEffect.findMany({
        select: {
          id: true,
          damagePercent: true,
          healPercent: true,
          statusCondition: SLUG,
          stats: { select: { stages: true, stat: SLUG } },
          blocks: true,
        },
      }),
    ]);
  return toBattleCatalog({
    skills,
    efficacy,
    immunities,
    items,
    species,
    groundEffects,
  });
}

export function toBattleCatalog(rows: CatalogRows): BattleCatalog {
  const statusImmunities = new Map<string, number[]>();
  for (const { elementId, statusCondition } of rows.immunities) {
    const elementIds = statusImmunities.get(statusCondition.slug) ?? [];
    statusImmunities.set(statusCondition.slug, [...elementIds, elementId]);
  }
  return {
    skills: new Map(rows.skills.map((row) => [row.id, toBattleSkill(row)])),
    efficacy: new Map(
      rows.efficacy.map((row) => [
        `${row.attackerElementId}:${row.defenderElementId}`,
        row.multiplier,
      ]),
    ),
    statusImmunities,
    items: new Map(
      rows.items.map(({ id, battleStat, statModifiers, ...item }) => [
        id,
        {
          ...item,
          battleStatSlug: (battleStat?.slug ?? null) as BattleStatSlug | null,
          ...(statModifiers?.length && {
            statModifiers: Object.fromEntries(
              statModifiers.map(({ percent, stat }) => [stat.slug, percent]),
            ) as Partial<Record<BattleStatSlug, number>>,
          }),
        },
      ]),
    ),
    captureRates: new Map(
      rows.species.map(({ id, captureRate }) => [id, captureRate]),
    ),
    xpYields: new Map(
      rows.species.map(({ id, baseXpYield }) => [id, baseXpYield]),
    ),
    groundEffects: new Map(
      rows.groundEffects.map(
        ({
          id,
          damagePercent,
          healPercent,
          statusCondition,
          stats,
          blocks,
        }) => [
          id,
          {
            damagePercent,
            healPercent,
            statusSlug: statusCondition?.slug ?? null,
            stats: stats.map(({ stages, stat }) => ({
              statSlug: stat.slug as StageSlug,
              stages,
            })),
            blocks,
          },
        ],
      ),
    ),
  };
}

function toBattleSkill(row: SkillRow): BattleSkill {
  return {
    id: row.id,
    elementId: row.elementId,
    elementSlug: row.element.slug,
    category: row.skillCategory.slug as BattleSkill['category'],
    power: row.power,
    accuracy: row.accuracy,
    maxPp: row.maxPp,
    cooldown: row.cooldown,
    priority: row.priority,
    critStage: row.critStage,
    minHits: row.minHits,
    maxHits: row.maxHits,
    targetSlug: row.skillTarget.slug,
    effects: row.effects.map(toBattleEffect),
    areaShape: row.areaShape.slug as AreaShape,
    range: row.range,
    pierces: row.pierces,
    groundEffectId: row.groundEffectId,
    groundTurns: row.groundTurns,
  };
}

function toBattleEffect(row: EffectRow): BattleSkillEffect {
  return {
    effectSlug: row.effectType.slug,
    chance: row.chance,
    targetSlug: row.skillTarget?.slug ?? null,
    statusSlug: row.statusCondition?.slug ?? null,
    statSlug: (row.stat?.slug as StageSlug | undefined) ?? null,
    stages: row.stages,
    percent: row.percent,
    value: row.value,
  };
}
