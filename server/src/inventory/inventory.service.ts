import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { isUUID } from 'class-validator';
import { BattleStore } from '../battle/battle.store.js';
import {
  holdChange,
  isHoldable,
  NOT_HOLDABLE,
} from '../domain/items/held-item.js';
import { NO_ITEM, resolveItem } from '../domain/items/use-item.js';
import { Prisma } from '../generated/prisma/client.js';
import { PlayerDto } from '../player/player.dto.js';
import { creatureStats, PLAYER_INCLUDE } from '../player/player.mapper.js';
import { CREATURE_NOT_FOUND, PlayerService } from '../player/player.service.js';
import { CountersService } from '../counters/counters.service.js';
import { counterTotal } from '../domain/counters/counters.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { itemQuestWrite } from '../quests/item-quests.js';
import { changePearls, NO_PEARL_PRICE } from '../pearls/pearls.js';
import { INVALID_ITEM, ShopCurrency } from './inventory.dto.js';

export const NO_PLAYER = 'Crie seu Domador primeiro.';

/** Devolve 1 item para a Mochila, sem contar como item ganho nas missões. */
export async function giveItem(
  tx: Prisma.TransactionClient,
  playerId: string,
  itemId: number,
): Promise<void> {
  await tx.inventoryItem.upsert({
    where: { playerId_itemId: { playerId, itemId } },
    create: { playerId, itemId, quantity: 1 },
    update: { quantity: { increment: 1 } },
  });
}
export const NOT_ENOUGH_COINS = 'Moedas insuficientes.';
export const NOT_FOR_SALE = 'Esse item não está à venda.';
export const needsBadges = (count: number) =>
  count === 1
    ? 'Esse item pede 1 insígnia.'
    : `Esse item pede ${count} insígnias.`;
const MAX_ITEM_ID = 2_147_483_647;

/** As escolhas que alguns itens pedem (new-items). */
export interface UseOptions {
  skillSlot?: number;
}

@Injectable()
export class InventoryService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly players: PlayerService,
    private readonly battles: BattleStore,
    private readonly counters: CountersService,
  ) {}

  async buy(
    userId: string,
    itemId: number,
    quantity = 1,
    currency: ShopCurrency = 'coins',
  ): Promise<PlayerDto> {
    await this.requireTeam(userId);
    const item = await this.findItem(itemId);
    const unitPrice = currency === 'pearls' ? item.pearlPrice : item.price;
    if (unitPrice === null) {
      throw new ConflictException(
        currency === 'pearls' ? NO_PEARL_PRICE : NOT_FOR_SALE,
      );
    }
    const price = unitPrice * quantity;
    if (
      item.requiredBadges !== null &&
      (await this.prisma.playerArena.count({ where: { playerId: userId } })) <
        item.requiredBadges
    ) {
      throw new ConflictException(needsBadges(item.requiredBadges));
    }

    await this.prisma.$transaction(async (tx) => {
      if (currency === 'pearls') {
        await changePearls(tx, userId, -price, {
          reason: 'spend',
          itemId,
          quantity,
        });
      } else {
        const { count } = await tx.player.updateMany({
          where: { id: userId, coins: { gte: price } },
          data: { coins: { decrement: price } },
        });
        if (count === 0) throw new ConflictException(NOT_ENOUGH_COINS);
      }
      await tx.inventoryItem.upsert({
        where: { playerId_itemId: { playerId: userId, itemId } },
        create: { playerId: userId, itemId, quantity },
        update: { quantity: { increment: quantity } },
      });
      await itemQuestWrite(tx, userId, itemId, quantity);
      await Promise.all(
        this.counters.increments(
          userId,
          [
            counterTotal(
              currency === 'pearls' ? 'pearls_spent' : 'coins_spent',
              price,
            ),
          ],
          tx,
        ),
      );
    });
    return (await this.players.get(userId))!;
  }

  /**
   * Usa um item fora da luta. A batalha aberta sai antes da escrita: se
   * terminasse depois, gravaria o HP antigo por cima.
   */
  async use(
    userId: string,
    itemId: number,
    creatureUid: string,
    options: UseOptions = {},
  ): Promise<PlayerDto> {
    const player = await this.prisma.player.findUnique({
      where: { id: userId },
      include: PLAYER_INCLUDE,
    });
    if (!player || player.creatures.length === 0) {
      throw new ConflictException(NO_PLAYER);
    }
    const item = await this.findItem(itemId);
    const creature = player.creatures.find(({ uid }) => uid === creatureUid);
    if (!creature) throw new NotFoundException(CREATURE_NOT_FOUND);
    if (!player.inventory.some((slot) => slot.itemId === itemId)) {
      throw new ConflictException(NO_ITEM);
    }
    const learned = creature.skills.find(
      ({ slot }) => slot === options.skillSlot,
    );
    const maxPp = learned
      ? (
          await this.prisma.skill.findUnique({
            where: { id: learned.skillId },
            select: { maxPp: true },
          })
        )?.maxPp
      : undefined;
    const effect = resolveItem(item, {
      currentHp: creature.currentHp,
      maxHp: creatureStats(creature).hp,
      hasStatus: creature.statusConditionId !== null,
      skill: learned && maxPp ? { currentPp: learned.currentPp, maxPp } : null,
    });
    if ('error' in effect) throw new ConflictException(effect.error);

    this.battles.delete(userId);
    await this.prisma.$transaction(async (tx) => {
      await this.spendItem(tx, userId, itemId);
      await tx.creatureInstance.updateMany({
        where: { uid: creature.uid },
        data: {
          currentHp: creature.currentHp + effect.healed,
          ...(effect.curesStatus && { statusConditionId: null }),
        },
      });
      if (effect.ppRestored && learned) {
        await tx.creatureInstanceSkill.update({
          where: {
            creatureUid_slot: { creatureUid: creature.uid, slot: learned.slot },
          },
          data: { currentPp: learned.currentPp + effect.ppRestored },
        });
      }
    });
    return (await this.players.get(userId))!;
  }

  /**
   * Equipa, troca ou tira o item de um Ecobeast (held-items/01). A batalha
   * aberta sai antes da escrita: se terminasse depois, gravaria a Mochila antiga.
   */
  async hold(
    userId: string,
    creatureUid: string,
    itemId: number | null,
  ): Promise<PlayerDto> {
    await this.requireTeam(userId);
    const creature = isUUID(creatureUid)
      ? await this.prisma.creatureInstance.findFirst({
          where: { uid: creatureUid, playerId: userId },
          select: { heldItemId: true },
        })
      : null;
    if (!creature) throw new NotFoundException(CREATURE_NOT_FOUND);
    if (itemId !== null) {
      const statModifierCount = await this.prisma.itemStatModifier.count({
        where: { itemId },
      });
      if (
        !isHoldable({ ...(await this.findItem(itemId)), statModifierCount })
      ) {
        throw new ConflictException(NOT_HOLDABLE);
      }
    }
    const { take, give } = holdChange(creature.heldItemId, itemId);
    if (take === null && give === null)
      return (await this.players.get(userId))!;
    if (take !== null) {
      const owned = await this.prisma.inventoryItem.findUnique({
        where: { playerId_itemId: { playerId: userId, itemId: take } },
      });
      if (!owned) throw new ConflictException(NO_ITEM);
    }

    this.battles.delete(userId);
    await this.prisma.$transaction(async (tx) => {
      if (take !== null) await this.spendItem(tx, userId, take);
      if (give !== null) await giveItem(tx, userId, give);
      await tx.creatureInstance.update({
        where: { uid: creatureUid },
        data: { heldItemId: itemId },
      });
    });
    return (await this.players.get(userId))!;
  }

  private async spendItem(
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

  private async requireTeam(userId: string): Promise<void> {
    const player = await this.prisma.player.findUnique({
      where: { id: userId },
      select: { _count: { select: { creatures: true } } },
    });
    if (!player || player._count.creatures === 0) {
      throw new ConflictException(NO_PLAYER);
    }
  }

  private async findItem(itemId: number) {
    const item =
      itemId <= MAX_ITEM_ID
        ? await this.prisma.item.findUnique({ where: { id: itemId } })
        : null;
    if (!item) throw new BadRequestException(INVALID_ITEM);
    return item;
  }
}
