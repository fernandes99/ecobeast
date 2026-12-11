import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { BattleStore } from '../battle/battle.store.js';
import {
  addTrainingPoints,
  adjustedHp,
  CANNOT_REMEMBER,
  CHOOSE_REMEMBERED,
  CHOOSE_STAT,
  isCareItem,
  NOTHING_TO_REMEMBER,
  rememberableSkills,
  rerollTemperament,
  scrollRefusal,
  skillSlotFor,
  stoneEvolution,
  xpCandyRefusal,
} from '../domain/items/care-items.js';
import { NO_ITEM } from '../domain/items/use-item.js';
import { progressCreature } from '../domain/progression/levels.js';
import { Prisma } from '../generated/prisma/client.js';
import { CREATURE_INCLUDE, creatureStats } from '../player/player.mapper.js';
import { CREATURE_NOT_FOUND, PlayerService } from '../player/player.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { ProgressionService } from '../progression/progression.service.js';
import { refreshTeamLevelSum } from '../ranked/team-level.js';
import { CareResultDto, CareUseResponseDto } from './care-items.dto.js';
import { giveItem, NO_PLAYER } from './inventory.service.js';
import { spendOne } from './spend-item.js';

const MAX_INT = 2_147_483_647;

export interface CareChoices {
  statId?: number;
  skillId?: number;
  forgetSlot?: number;
}

type CreatureRow = Prisma.CreatureInstanceGetPayload<{
  include: typeof CREATURE_INCLUDE;
}>;

type CareItemRow = {
  id: number;
  xpAmount: number | null;
  trainingPoints: number | null;
  rerollsTemperament: boolean;
  relearnsSkill: boolean;
  teachesSkillId: number | null;
  _count: { evolutions: number };
};

const CARE_SELECT = {
  id: true,
  xpAmount: true,
  trainingPoints: true,
  rerollsTemperament: true,
  relearnsSkill: true,
  teachesSkillId: true,
  _count: { select: { evolutions: true } },
} as const;

/** Os itens que mudam o Ecobeast fora da luta (new-items/04). */
@Injectable()
export class CareItemsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly players: PlayerService,
    private readonly battles: BattleStore,
    private readonly progression: ProgressionService,
  ) {}

  /** Nulo quando o item não é de cuidado: a Mochila segue o caminho de sempre. */
  async use(
    userId: string,
    itemId: number,
    creatureUid: string | undefined,
    choices: CareChoices,
  ): Promise<CareUseResponseDto | null> {
    if (itemId < 1 || itemId > MAX_INT) return null;
    const item = await this.prisma.item.findUnique({
      where: { id: itemId },
      select: CARE_SELECT,
    });
    if (
      !item ||
      !isCareItem({ ...item, evolves: item._count.evolutions > 0 })
    ) {
      return null;
    }
    const creature = await this.partyCreature(userId, creatureUid, itemId);
    const care = await this.apply(userId, item, creature, choices);
    return { player: (await this.players.get(userId))!, care };
  }

  private async partyCreature(
    userId: string,
    creatureUid: string | undefined,
    itemId: number,
  ): Promise<CreatureRow> {
    const player = await this.prisma.player.findUnique({
      where: { id: userId },
      select: {
        inventory: { where: { itemId }, select: { quantity: true } },
        creatures: {
          where: { location: 'party' },
          include: CREATURE_INCLUDE,
        },
      },
    });
    if (!player || player.creatures.length === 0) {
      throw new ConflictException(NO_PLAYER);
    }
    const creature = player.creatures.find(({ uid }) => uid === creatureUid);
    if (!creature) throw new NotFoundException(CREATURE_NOT_FOUND);
    if (player.inventory.length === 0) throw new ConflictException(NO_ITEM);
    return creature;
  }

  private apply(
    userId: string,
    item: CareItemRow,
    creature: CreatureRow,
    choices: CareChoices,
  ): Promise<CareResultDto> {
    if (item.xpAmount !== null) {
      return this.giveXp(userId, item, creature, item.xpAmount);
    }
    if (item.trainingPoints !== null) {
      return this.train(userId, item, creature, item.trainingPoints, choices);
    }
    if (item.rerollsTemperament) return this.reroll(userId, item, creature);
    if (item.relearnsSkill) {
      return this.remember(userId, item, creature, choices);
    }
    if (item.teachesSkillId !== null) {
      return this.scroll(userId, item, creature, item.teachesSkillId, choices);
    }
    return this.stone(userId, item, creature);
  }

  private async giveXp(
    userId: string,
    item: CareItemRow,
    row: CreatureRow,
    amount: number,
  ): Promise<CareResultDto> {
    refuse(xpCandyRefusal(row.level));
    const progress = progressCreature(
      { level: row.level, currentXp: row.currentXp, currentHp: row.currentHp },
      amount,
      row.species.growthRate.xpMultiplier,
      (level) => creatureStats({ ...row, level }),
    );
    const leveled =
      progress.levelAfter > progress.levelBefore
        ? [
            {
              uid: row.uid,
              speciesId: row.speciesId,
              levelBefore: progress.levelBefore,
              levelAfter: progress.levelAfter,
              skills: row.skills,
              bond: row.bond,
            },
          ]
        : [];
    const plans = await this.progression.planVictory(leveled);
    const plan = plans.get(row.uid);
    this.battles.delete(userId);
    await this.prisma.$transaction(async (tx) => {
      await spendOne(tx, userId, item.id);
      await tx.creatureInstance.update({
        where: { uid: row.uid },
        data: {
          level: progress.levelAfter,
          currentXp: progress.currentXp,
          currentHp: progress.currentHp,
        },
      });
      if (plan && plan.learned.length > 0) {
        await tx.creatureInstanceSkill.createMany({
          data: plan.learned.map((skill) => ({
            creatureUid: row.uid,
            ...skill,
          })),
        });
      }
      if (leveled.length > 0) await refreshTeamLevelSum(tx, userId);
    });
    if (leveled.length > 0) this.progression.remember(userId, leveled, plans);
    return {
      ...summary(row),
      level_after: progress.levelAfter,
      learned_skill_ids: plan?.learned.map(({ skillId }) => skillId) ?? [],
      pending_skill_ids: plan?.pending ?? [],
      evolution_species_id: plan?.evolutionSpeciesId ?? null,
    };
  }

  private async train(
    userId: string,
    item: CareItemRow,
    row: CreatureRow,
    amount: number,
    { statId }: CareChoices,
  ): Promise<CareResultDto> {
    const stat =
      statId === undefined
        ? null
        : await this.prisma.stat.findUnique({ where: { id: statId } });
    const current = row.stats.find((entry) => entry.statId === statId);
    if (!stat || stat.isBattleOnly || !current) {
      throw new BadRequestException(CHOOSE_STAT);
    }
    const next = addTrainingPoints(current.trainingPoints, amount);
    if (typeof next !== 'number') throw new ConflictException(next.error);
    const after = {
      ...row,
      stats: row.stats.map((entry) =>
        entry.statId === statId ? { ...entry, trainingPoints: next } : entry,
      ),
    };
    await this.write(userId, item.id, row, after, (tx) =>
      tx.creatureInstanceStat.update({
        where: {
          creatureUid_statId: { creatureUid: row.uid, statId: stat.id },
        },
        data: { trainingPoints: next },
      }),
    );
    return summary(row);
  }

  private async reroll(
    userId: string,
    item: CareItemRow,
    row: CreatureRow,
  ): Promise<CareResultDto> {
    const temperaments = await this.prisma.temperament.findMany({
      select: {
        id: true,
        increasedStat: { select: { slug: true } },
        decreasedStat: { select: { slug: true } },
      },
    });
    const next = rerollTemperament(
      row.temperamentId,
      temperaments.map(({ id }) => id),
      Math.random,
    );
    if (typeof next !== 'number') throw new ConflictException(next.error);
    const temperament = temperaments.find(({ id }) => id === next)!;
    const after = { ...row, temperament };
    await this.write(userId, item.id, row, after, (tx) =>
      tx.creatureInstance.update({
        where: { uid: row.uid },
        data: { temperamentId: next },
      }),
    );
    return { ...summary(row), temperament_before_id: row.temperamentId };
  }

  private async remember(
    userId: string,
    item: CareItemRow,
    row: CreatureRow,
    { skillId, forgetSlot }: CareChoices,
  ): Promise<CareResultDto> {
    const learnset = await this.prisma.speciesSkill.findMany({
      where: { speciesId: row.speciesId },
      select: {
        skillId: true,
        level: true,
        skillLearnMethod: { select: { slug: true } },
      },
    });
    const options = rememberableSkills(
      learnset.map((entry) => ({
        skillId: entry.skillId,
        method: entry.skillLearnMethod.slug,
        level: entry.level,
      })),
      row.level,
      row.skills.map(({ skillId }) => skillId),
    );
    if (options.length === 0) throw new ConflictException(NOTHING_TO_REMEMBER);
    if (skillId === undefined) throw new BadRequestException(CHOOSE_REMEMBERED);
    if (!options.includes(skillId)) {
      throw new ConflictException(CANNOT_REMEMBER);
    }
    await this.teach(userId, item.id, row, skillId, forgetSlot);
    return { ...summary(row), learned_skill_ids: [skillId] };
  }

  private async scroll(
    userId: string,
    item: CareItemRow,
    row: CreatureRow,
    skillId: number,
    { forgetSlot }: CareChoices,
  ): Promise<CareResultDto> {
    const [skill, elements] = await Promise.all([
      this.prisma.skill.findUniqueOrThrow({
        where: { id: skillId },
        select: {
          id: true,
          elementId: true,
          element: { select: { name: true } },
        },
      }),
      this.prisma.speciesElement.findMany({
        where: { speciesId: row.speciesId },
        select: { elementId: true },
      }),
    ]);
    refuse(
      scrollRefusal(
        {
          id: skill.id,
          elementId: skill.elementId,
          elementName: skill.element.name,
        },
        {
          elementIds: elements.map(({ elementId }) => elementId),
          known: row.skills.map((learned) => learned.skillId),
        },
      ),
    );
    await this.teach(userId, item.id, row, skillId, forgetSlot);
    return { ...summary(row), learned_skill_ids: [skillId] };
  }

  private async stone(
    userId: string,
    item: CareItemRow,
    row: CreatureRow,
  ): Promise<CareResultDto> {
    const rule = await this.prisma.evolution.findFirst({
      where: { speciesId: row.speciesId, itemId: item.id },
      orderBy: { id: 'asc' },
      select: { evolvedSpeciesId: true, minLevel: true, minBond: true },
    });
    const target = stoneEvolution(rule ?? undefined, row);
    if (typeof target !== 'number') throw new ConflictException(target.error);
    this.battles.delete(userId);
    await this.prisma.$transaction((tx) => spendOne(tx, userId, item.id));
    try {
      const evolved = await this.progression.evolveWithItem(
        userId,
        row.uid,
        target,
      );
      return {
        ...summary(row),
        learned_skill_ids: evolved.learned_skill_ids,
        pending_skill_ids: evolved.pending_skill_ids,
        evolved_from_species_id: row.speciesId,
      };
    } catch (error) {
      await this.prisma.$transaction((tx) => giveItem(tx, userId, item.id));
      throw error;
    }
  }

  /** Põe a Técnica na vaga, com o PP cheio; a Flor e os Pergaminhos usam. */
  async teach(
    userId: string,
    itemId: number,
    row: CreatureRow,
    skillId: number,
    forgetSlot: number | undefined,
  ): Promise<void> {
    const slot = skillSlotFor(
      row.skills.map((skill) => skill.slot),
      forgetSlot,
    );
    if (typeof slot !== 'number') throw new BadRequestException(slot.error);
    const { maxPp } = await this.prisma.skill.findUniqueOrThrow({
      where: { id: skillId },
      select: { maxPp: true },
    });
    this.battles.delete(userId);
    await this.prisma.$transaction(async (tx) => {
      await spendOne(tx, userId, itemId);
      await tx.creatureInstanceSkill.upsert({
        where: { creatureUid_slot: { creatureUid: row.uid, slot } },
        create: { creatureUid: row.uid, slot, skillId, currentPp: maxPp },
        update: { skillId, currentPp: maxPp },
      });
    });
  }

  /** Grava a mudança e o HP que acompanha o máximo novo. */
  private async write(
    userId: string,
    itemId: number,
    before: CreatureRow,
    after: CreatureRow,
    change: (tx: Prisma.TransactionClient) => Promise<unknown>,
  ): Promise<void> {
    const currentHp = adjustedHp(
      before.currentHp,
      creatureStats(before).hp,
      creatureStats(after).hp,
    );
    this.battles.delete(userId);
    await this.prisma.$transaction(async (tx) => {
      await spendOne(tx, userId, itemId);
      await change(tx);
      await tx.creatureInstance.update({
        where: { uid: before.uid },
        data: { currentHp },
      });
    });
  }
}

function refuse(error: string | null): void {
  if (error !== null) throw new ConflictException(error);
}

function summary(row: CreatureRow): CareResultDto {
  return {
    creature_uid: row.uid,
    level_before: row.level,
    level_after: row.level,
    learned_skill_ids: [],
    pending_skill_ids: [],
    evolution_species_id: null,
    temperament_before_id: null,
    evolved_from_species_id: null,
  };
}
