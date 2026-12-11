import {
  Injectable,
  Logger,
  OnApplicationBootstrap,
  OnModuleDestroy,
} from '@nestjs/common';
import { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { GooglePlayApi } from './google-play.js';

const DAY_MS = 24 * 60 * 60 * 1000;
/** A Voided Purchases API guarda 30 dias. */
const LOOKBACK_MS = 30 * DAY_MS;
const FIRST_CHECK_MS = 60_000;

/**
 * Uma vez por dia, tira as Pérolas das compras canceladas ou reembolsadas
 * (premium-currency/04, RF-07). Rodar de novo não tira duas vezes.
 */
@Injectable()
export class PearlRefundsService
  implements OnApplicationBootstrap, OnModuleDestroy
{
  private readonly logger = new Logger(PearlRefundsService.name);
  private timers: NodeJS.Timeout[] = [];

  constructor(
    private readonly prisma: PrismaService,
    private readonly google: GooglePlayApi,
  ) {}

  onApplicationBootstrap(): void {
    if (!this.google.configured) return;
    // O Render dorme sem uso: a checagem também roda logo depois de acordar.
    const first = setTimeout(() => void this.checkQuietly(), FIRST_CHECK_MS);
    const daily = setInterval(() => void this.checkQuietly(), DAY_MS);
    first.unref();
    daily.unref();
    this.timers = [first, daily];
  }

  onModuleDestroy(): void {
    for (const timer of this.timers) clearTimeout(timer);
  }

  /** Devolve quantas compras foram estornadas agora. */
  async check(now = Date.now()): Promise<number> {
    let refunded = 0;
    for (const voided of await this.google.voidedPurchases(now - LOOKBACK_MS)) {
      if (await this.refund(voided.orderId)) refunded += 1;
    }
    return refunded;
  }

  async refund(orderId: string): Promise<boolean> {
    const bought = await this.prisma.pearlLedgerEntry.findFirst({
      where: { reason: 'purchase', storeOrderId: orderId },
    });
    if (!bought) return false;
    const already = await this.prisma.pearlLedgerEntry.findFirst({
      where: { reason: 'refund', storeOrderId: orderId },
    });
    if (already) return false;
    try {
      await this.prisma.$transaction(async (tx) => {
        // O saldo para em 0; a linha guarda o valor inteiro da compra.
        const [{ pearls }] = await tx.$queryRaw<{ pearls: number }[]>`
          UPDATE "ecobeasts"."players"
          SET "pearls" = GREATEST("pearls" - ${bought.amount}, 0)
          WHERE "id" = ${bought.playerId}::uuid
          RETURNING "pearls"`;
        await tx.pearlLedgerEntry.create({
          data: {
            playerId: bought.playerId,
            amount: -bought.amount,
            balanceAfter: pearls,
            reason: 'refund',
            storeOrderId: orderId,
            quantity: bought.quantity,
          },
        });
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        return false;
      }
      throw error;
    }
    return true;
  }

  private async checkQuietly(): Promise<void> {
    try {
      const refunded = await this.check();
      if (refunded > 0) this.logger.log(`Reembolsos de Pérolas: ${refunded}.`);
    } catch (error) {
      this.logger.warn(`Checagem de reembolsos falhou: ${String(error)}`);
    }
  }
}
