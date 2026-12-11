import {
  BadRequestException,
  ConflictException,
  Injectable,
} from '@nestjs/common';
import { COUNTER_IDS } from '../domain/counters/counters.js';
import {
  changeEnergy,
  currentEnergy,
  type CurrentEnergy,
  type EnergyRules,
} from '../domain/energy/energy.js';
import type { Prisma } from '../generated/prisma/client.js';
import { changePearls } from '../pearls/pearls.js';
import { PrismaService } from '../prisma/prisma.service.js';

export const NO_ENERGY = 'Sem energia.';
export const ENERGY_FULL = 'A energia já está no máximo.';
export const INVALID_ENERGY = 'Energia fora do limite.';
const NO_PLAYER = 'Crie seu Domador primeiro.';

type EnergyClient = Pick<Prisma.TransactionClient, 'energyRule'>;

/** O saldo como a resposta mostra: o número e a hora ISO do próximo ponto. */
export interface EnergyView {
  energy: number;
  energy_next_at: string | null;
}

export const toEnergyView = (current: CurrentEnergy): EnergyView => ({
  energy: current.energy,
  energy_next_at: current.nextAt?.toISOString() ?? null,
});

@Injectable()
export class EnergyService {
  constructor(private readonly prisma: PrismaService) {}

  rules(client: EnergyClient = this.prisma): Promise<EnergyRules> {
    return client.energyRule.findUniqueOrThrow({
      where: { id: 1 },
      select: {
        maxEnergy: true,
        regenSeconds: true,
        battleCost: true,
        levelUpEnergy: true,
        refillEnergy: true,
        refillPearlPrice: true,
        energyCap: true,
      },
    });
  }

  /** O saldo de agora, sem gravar nada. */
  async read(userId: string, now = new Date()): Promise<CurrentEnergy> {
    const [player, rules] = await Promise.all([
      this.prisma.player.findUnique({
        where: { id: userId },
        select: { energy: true, energyAt: true },
      }),
      this.rules(),
    ]);
    if (!player) throw new ConflictException(NO_PLAYER);
    return currentEnergy(
      { energy: player.energy, at: player.energyAt },
      now,
      rules,
    );
  }

  /** Recusa com "Sem energia." quem não tem para uma luta, antes de qualquer outra conferência. */
  async requireBattle(userId: string): Promise<void> {
    const [current, rules] = await Promise.all([
      this.read(userId),
      this.rules(),
    ]);
    if (current.energy < rules.battleCost) {
      throw new ConflictException(NO_ENERGY);
    }
  }

  /** Gasta o custo de uma luta, com a linha travada: dois pedidos juntos não gastam o mesmo ponto. */
  spendBattle(userId: string): Promise<CurrentEnergy> {
    return this.prisma.$transaction(async (tx) => {
      const { current, rules, now } = await this.lock(tx, userId);
      if (current.energy < rules.battleCost) {
        throw new ConflictException(NO_ENERGY);
      }
      const next = changeEnergy(current, -rules.battleCost, now, rules);
      await this.save(tx, userId, next);
      await this.count(tx, userId, COUNTER_IDS.energy_spent, rules.battleCost);
      return next;
    });
  }

  /** A recarga com Pérolas (energy/03): pode passar do máximo, até o teto. */
  refill(userId: string): Promise<CurrentEnergy> {
    return this.prisma.$transaction(async (tx) => {
      const { current, rules, now } = await this.lock(tx, userId);
      if (current.energy + rules.refillEnergy > rules.energyCap) {
        throw new ConflictException(ENERGY_FULL);
      }
      await changePearls(tx, userId, -rules.refillPearlPrice, {
        reason: 'energy',
      });
      const next = changeEnergy(current, rules.refillEnergy, now, rules);
      await this.save(tx, userId, next);
      await this.count(
        tx,
        userId,
        COUNTER_IDS.energy_bought,
        rules.refillEnergy,
      );
      return next;
    });
  }

  /** A rota de teste: grava o saldo pedido, contando o tempo a partir de agora. */
  async set(userId: string, energy: number): Promise<void> {
    const rules = await this.rules();
    if (energy > rules.energyCap) {
      throw new BadRequestException(INVALID_ENERGY);
    }
    const { count } = await this.prisma.player.updateMany({
      where: { id: userId },
      data: { energy, energyAt: new Date() },
    });
    if (count === 0) throw new ConflictException(NO_PLAYER);
  }

  private async lock(
    tx: Prisma.TransactionClient,
    userId: string,
  ): Promise<{ current: CurrentEnergy; rules: EnergyRules; now: Date }> {
    const [row] = await tx.$queryRaw<{ energy: number; energy_at: Date }[]>`
      SELECT "energy", "energy_at" FROM "ecobeasts"."players"
      WHERE "id" = ${userId}::uuid
      FOR UPDATE`;
    if (!row) throw new ConflictException(NO_PLAYER);
    const rules = await this.rules(tx);
    const now = new Date();
    return {
      current: currentEnergy(
        { energy: row.energy, at: row.energy_at },
        now,
        rules,
      ),
      rules,
      now,
    };
  }

  private async save(
    tx: Prisma.TransactionClient,
    userId: string,
    next: CurrentEnergy,
  ): Promise<void> {
    await tx.player.update({
      where: { id: userId },
      data: { energy: next.energy, energyAt: next.at },
    });
  }

  private async count(
    tx: Prisma.TransactionClient,
    userId: string,
    counterId: number,
    amount: number,
  ): Promise<void> {
    await tx.playerCounter.upsert({
      where: {
        playerId_counterId_subjectId: { playerId: userId, counterId, subjectId: 0 },
      },
      create: { playerId: userId, counterId, subjectId: 0, value: amount },
      update: { value: { increment: amount } },
    });
  }
}
