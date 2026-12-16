import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  FIRST_STEP_KINDS,
  firstStepProgress,
  usesBase,
} from '../domain/first-steps/first-steps.js';
import { changePearls } from '../pearls/pearls.js';
import { PrismaService } from '../prisma/prisma.service.js';
import type {
  FirstStepClaimResponseDto,
  FirstStepDto,
} from './first-steps.dto.js';

export const FIRST_STEPS_NO_PLAYER = 'Crie seu Domador primeiro.';
export const FIRST_STEP_NOT_FOUND = 'Passo não encontrado.';
export const FIRST_STEP_NOT_DONE = 'Esse passo ainda não foi cumprido.';
export const FIRST_STEP_CLAIMED = 'Esse presente já foi pego.';
export const FIRST_STEPS_MARK = 'tutorial_concluido';

interface StepRow {
  id: number;
  title: string;
  firstStepKindId: number;
  counterId: number | null;
  amount: number;
  coins: number;
  pearls: number;
  itemId: number | null;
  itemQuantity: number | null;
}

const STEP_SELECT = {
  id: true,
  title: true,
  firstStepKindId: true,
  counterId: true,
  amount: true,
  coins: true,
  pearls: true,
  itemId: true,
  itemQuantity: true,
} as const;

@Injectable()
export class FirstStepsService {
  constructor(private readonly prisma: PrismaService) {}

  async list(userId: string): Promise<FirstStepDto[]> {
    await this.requirePlayer(userId);
    if (!(await this.hasMark(userId))) return [];
    const [steps, rows] = await Promise.all([
      this.prisma.firstStep.findMany({
        orderBy: { position: 'asc' },
        select: STEP_SELECT,
      }),
      this.prisma.playerFirstStep.findMany({ where: { playerId: userId } }),
    ]);
    const known = new Map(rows.map((row) => [row.firstStepId, row]));
    const missing = steps.filter(({ id }) => !known.has(id));
    if (missing.length > 0) {
      const bases = await Promise.all(
        missing.map(async (step) =>
          usesBase(step.firstStepKindId) ? this.valueOf(userId, step) : 0,
        ),
      );
      await this.prisma.playerFirstStep.createMany({
        data: missing.map(({ id }, index) => ({
          playerId: userId,
          firstStepId: id,
          base: bases[index]!,
        })),
        skipDuplicates: true,
      });
      for (const row of await this.prisma.playerFirstStep.findMany({
        where: {
          playerId: userId,
          firstStepId: { in: missing.map(({ id }) => id) },
        },
      })) {
        known.set(row.firstStepId, row);
      }
    }
    return Promise.all(
      steps.map(async (step) => {
        const row = known.get(step.id)!;
        return this.toDto(step, row.base, row.claimedAt !== null, userId);
      }),
    );
  }

  async claim(userId: string, id: number): Promise<FirstStepClaimResponseDto> {
    await this.requirePlayer(userId);
    const row = await this.prisma.playerFirstStep.findUnique({
      where: { playerId_firstStepId: { playerId: userId, firstStepId: id } },
      include: { firstStep: { select: STEP_SELECT } },
    });
    if (!row) throw new NotFoundException(FIRST_STEP_NOT_FOUND);
    if (row.claimedAt !== null) throw new ConflictException(FIRST_STEP_CLAIMED);
    const step = row.firstStep;
    const done = await this.toDto(step, row.base, false, userId);
    if (done.progress < step.amount) {
      throw new ConflictException(FIRST_STEP_NOT_DONE);
    }
    const balances = await this.prisma.$transaction(async (tx) => {
      // Sem a linha não pega, nada se paga: a segunda chamada para aqui.
      const { count } = await tx.playerFirstStep.updateMany({
        where: { playerId: userId, firstStepId: id, claimedAt: null },
        data: { claimedAt: new Date() },
      });
      if (count === 0) throw new ConflictException(FIRST_STEP_CLAIMED);
      const { coins } = await tx.player.update({
        where: { id: userId },
        data: { coins: { increment: step.coins } },
        select: { coins: true },
      });
      if (step.itemId !== null && step.itemQuantity !== null) {
        await tx.inventoryItem.upsert({
          where: { playerId_itemId: { playerId: userId, itemId: step.itemId } },
          create: {
            playerId: userId,
            itemId: step.itemId,
            quantity: step.itemQuantity,
          },
          update: { quantity: { increment: step.itemQuantity } },
        });
      }
      const pearls =
        step.pearls > 0
          ? await changePearls(tx, userId, step.pearls, { reason: 'grant' })
          : (
              await tx.player.findUniqueOrThrow({
                where: { id: userId },
                select: { pearls: true },
              })
            ).pearls;
      return { coins, pearls };
    });
    return { step: { ...done, claimed: true }, ...balances };
  }

  private async toDto(
    step: StepRow,
    base: number,
    claimed: boolean,
    userId: string,
  ): Promise<FirstStepDto> {
    const value = await this.valueOf(userId, step);
    return {
      id: step.id,
      title: step.title,
      amount: step.amount,
      progress: firstStepProgress(
        value,
        usesBase(step.firstStepKindId) ? base : 0,
        step.amount,
      ),
      coins: step.coins,
      pearls: step.pearls,
      item_id: step.itemId,
      item_quantity: step.itemQuantity,
      claimed,
    };
  }

  /** O número de agora do que o passo conta. */
  private async valueOf(userId: string, step: StepRow): Promise<number> {
    switch (step.firstStepKindId) {
      case FIRST_STEP_KINDS.counter: {
        const { _sum } = await this.prisma.playerCounter.aggregate({
          where: { playerId: userId, counterId: step.counterId ?? -1 },
          _sum: { value: true },
        });
        return _sum.value ?? 0;
      }
      case FIRST_STEP_KINDS.quests_claimed:
        return this.prisma.playerQuest.count({
          where: { playerId: userId, claimedAt: { not: null } },
        });
      case FIRST_STEP_KINDS.ranked_team:
        return this.prisma.rankedTeamSlot.count({
          where: { playerId: userId },
        });
      case FIRST_STEP_KINDS.badges:
        return this.prisma.playerArena.count({ where: { playerId: userId } });
      default:
        return 0;
    }
  }

  private async hasMark(userId: string): Promise<boolean> {
    const mark = await this.prisma.playerStoryMark.findUnique({
      where: { playerId_mark: { playerId: userId, mark: FIRST_STEPS_MARK } },
      select: { mark: true },
    });
    return mark !== null;
  }

  private async requirePlayer(userId: string): Promise<void> {
    const player = await this.prisma.player.findUnique({
      where: { id: userId },
      select: { id: true },
    });
    if (!player) throw new ConflictException(FIRST_STEPS_NO_PLAYER);
  }
}
