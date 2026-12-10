import { ConflictException } from '@nestjs/common';
import { PearlReason, Prisma } from '../generated/prisma/client.js';

export const NOT_ENOUGH_PEARLS = 'Pérolas insuficientes.';
export const NO_PEARL_PRICE = 'Esse item não se compra com Pérolas.';

export interface PearlEntry {
  reason: PearlReason;
  itemId?: number;
  quantity?: number;
  storeOrderId?: string;
}

/**
 * Soma `amount` às Pérolas e grava a linha do histórico, na transação de quem
 * chama (premium-currency/01). Devolve o saldo novo; sem saldo, lança.
 */
export async function changePearls(
  tx: Prisma.TransactionClient,
  playerId: string,
  amount: number,
  entry: PearlEntry,
): Promise<number> {
  const { count } = await tx.player.updateMany({
    where:
      amount < 0
        ? { id: playerId, pearls: { gte: -amount } }
        : { id: playerId },
    data: { pearls: { increment: amount } },
  });
  if (count === 0) throw new ConflictException(NOT_ENOUGH_PEARLS);
  const { pearls } = await tx.player.findUniqueOrThrow({
    where: { id: playerId },
    select: { pearls: true },
  });
  await tx.pearlLedgerEntry.create({
    data: { playerId, amount, balanceAfter: pearls, ...entry },
  });
  return pearls;
}
