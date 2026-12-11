import { geneRank, genesTotal } from '../domain/rules/genes.js';
import { calculateStats } from '../domain/rules/stat-calculator.js';
import { STAT_SLUGS, StatBlock, StatSlug } from '../domain/rules/types.js';
import {
  levelBounds,
  type TamerLevelRow,
} from '../domain/progression/tamer-level.js';
import { MAX_LEVEL, totalXpForLevel } from '../domain/rules/xp-curve.js';
import {
  currentEnergy,
  type EnergyRules,
} from '../domain/energy/energy.js';
import { Prisma } from '../generated/prisma/client.js';
import { CreatureDto, PlayerDto } from './player.dto.js';

export const CREATURE_INCLUDE = {
  stats: { include: { stat: { select: { slug: true } } } },
  skills: { orderBy: { slot: 'asc' } },
  species: {
    select: {
      growthRate: { select: { xpMultiplier: true } },
      stats: {
        select: { baseValue: true, stat: { select: { slug: true } } },
      },
    },
  },
  temperament: {
    select: {
      increasedStat: { select: { slug: true } },
      decreasedStat: { select: { slug: true } },
    },
  },
} satisfies Prisma.CreatureInstanceInclude;

export const PLAYER_INCLUDE = {
  creatures: {
    where: { location: 'party' },
    orderBy: { partySlot: 'asc' },
    include: CREATURE_INCLUDE,
  },
  inventory: { orderBy: { itemId: 'asc' } },
  appearanceParts: {
    orderBy: { slot: { layer: 'asc' } },
    select: { appearancePartId: true, paletteId: true },
  },
  storyMarks: { orderBy: { mark: 'asc' }, select: { mark: true } },
  leagueRun: { select: { nextPosition: true, fighting: true } },
  _count: { select: { arenas: true } },
  tamerEffects: {
    orderBy: { tamerEffectId: 'asc' },
    select: { tamerEffectId: true, value: true, endsAt: true },
  },
} satisfies Prisma.PlayerInclude;

export type PlayerRow = Prisma.PlayerGetPayload<{
  include: typeof PLAYER_INCLUDE;
}>;

type CreatureRow = PlayerRow['creatures'][number];

export function toStatBlock<Row extends { stat: { slug: string } }>(
  rows: Row[],
  value: (row: Row) => number,
): StatBlock {
  const block = {} as StatBlock;
  for (const slug of STAT_SLUGS) {
    const row = rows.find((item) => item.stat.slug === slug);
    if (!row) throw new Error(`Falta o stat ${slug}.`);
    block[slug] = value(row);
  }
  return block;
}

/** Recalculados a cada leitura: um ajuste de balanceamento vale para todos. */
export function creatureStats(
  row: Pick<CreatureRow, 'stats' | 'level' | 'species' | 'temperament'>,
): StatBlock {
  return calculateStats(
    toStatBlock(row.species.stats, (stat) => stat.baseValue),
    toStatBlock(row.stats, (stat) => stat.genes),
    toStatBlock(row.stats, (stat) => stat.trainingPoints),
    row.level,
    {
      increasedStat: row.temperament.increasedStat.slug as StatSlug,
      decreasedStat: row.temperament.decreasedStat.slug as StatSlug,
    },
  );
}

export function toPlayerDto(
  row: PlayerRow,
  tamerLevels: readonly TamerLevelRow[] = [],
  energyRules: EnergyRules | null = null,
  now = new Date(),
): PlayerDto {
  const bounds = levelBounds(row.level, tamerLevels);
  const energy = energyRules
    ? currentEnergy({ energy: row.energy, at: row.energyAt }, now, energyRules)
    : { energy: row.energy, nextAt: null };
  return {
    id: row.id,
    name: row.name,
    level: row.level,
    xp: row.xp,
    level_xp: bounds.levelXp,
    next_level_xp: bounds.nextLevelXp,
    coins: row.coins,
    pearls: row.pearls,
    tamer_effects: row.tamerEffects
      .filter(({ endsAt }) => endsAt.getTime() > Date.now())
      .map(({ tamerEffectId, value, endsAt }) => ({
        tamer_effect_id: tamerEffectId,
        value,
        ends_at: endsAt.toISOString(),
      })),
    energy: energy.energy,
    energy_next_at: energy.nextAt?.toISOString() ?? null,
    badges: row._count.arenas,
    league_run:
      row.leagueRun && !row.leagueRun.fighting
        ? row.leagueRun.nextPosition
        : null,
    created_at: row.createdAt.toISOString(),
    party: row.creatures.map(toCreatureDto),
    inventory: row.inventory.map(({ itemId, quantity }) => ({
      item_id: itemId,
      quantity,
    })),
    appearance: {
      body_type_id: row.bodyTypeId,
      skin_palette_id: row.skinPaletteId,
      parts: row.appearanceParts.map(({ appearancePartId, paletteId }) => ({
        part_id: appearancePartId,
        palette_id: paletteId,
      })),
    },
    story_marks: row.storyMarks.map(({ mark }) => mark),
  };
}

export function toCreatureDto(row: CreatureRow): CreatureDto {
  const genes = toStatBlock(row.stats, (stat) => stat.genes);
  const trainingPoints = toStatBlock(row.stats, (stat) => stat.trainingPoints);
  const { xpMultiplier } = row.species.growthRate;
  const genesScore = genesTotal(genes);
  return {
    uid: row.uid,
    species_id: row.speciesId,
    nickname: row.nickname ?? '',
    level: row.level,
    current_xp: row.currentXp,
    level_xp: totalXpForLevel(xpMultiplier, row.level),
    next_level_xp:
      row.level < MAX_LEVEL
        ? totalXpForLevel(xpMultiplier, row.level + 1)
        : null,
    current_hp: row.currentHp,
    stats: creatureStats(row),
    genes,
    genes_total: genesScore,
    genes_rank: geneRank(genesScore),
    training_points: trainingPoints,
    temperament_id: row.temperamentId,
    trait_id: row.traitId,
    gender: row.gender,
    is_prismatic: row.isPrismatic,
    bond: row.bond,
    skills: row.skills.map((skill) => ({
      skill_id: skill.skillId,
      current_pp: skill.currentPp,
    })),
    status_condition_id: row.statusConditionId,
    held_item_id: row.heldItemId,
    original_player_id: row.originalPlayerId,
    caught_at: row.caughtAt.toISOString(),
    caught_zone_id: row.caughtZoneId,
  };
}
