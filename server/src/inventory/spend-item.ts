import { ConflictException } from '@nestjs/common';
import { NO_ITEM } from '../domain/items/use-item.js';
import { Prisma } from '../generated/prisma/client.js';

/** Tira 1 unidade da Mochila; sem o item, recusa. */
export async function spendOne(
  tx: Prisma.TransactionClient,
  playerId: string,
  itemId: number,
): Promise<void> {
  const { count } = await tx.inventoryItem.updateMany({
    where: { playerId, itemId, quantity: { gt: 1 } },
    data: { quantity: { decrement: 1 } },
  });
  if (count > 0) return;
  const removed = await tx.inventoryItem.deleteMany({
    where: { playerId, itemId, quantity: 1 },
  });
  if (removed.count === 0) throw new ConflictException(NO_ITEM);
}
