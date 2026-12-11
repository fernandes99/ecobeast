import { ConflictException, Injectable } from '@nestjs/common';
import { NO_ITEM } from '../domain/items/use-item.js';
import {
  boostOf,
  extendEffect,
  isTamerItem,
} from '../domain/items/tamer-effects.js';
import { PlayerService } from '../player/player.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { CareUseResponseDto } from './care-items.dto.js';
import { NO_PLAYER } from './inventory.service.js';
import { spendOne } from './spend-item.js';

const MAX_INT = 2_147_483_647;
const XP = 'xp';
const COINS = 'coins';

/** O XP e as moedas da luta pelos efeitos do Domador ligados agora (new-items/06). */
export async function loadTamerBoosts(
  prisma: PrismaService,
  playerId: string,
  now: Date = new Date(),
): Promise<{ xp: number; coins: number }> {
  const rows = await prisma.playerTamerEffect.findMany({
    where: { playerId, endsAt: { gt: now } },
    select: {
      value: true,
      endsAt: true,
      tamerEffect: { select: { slug: true } },
    },
  });
  const of = (slug: string) =>
    boostOf(
      rows.find((row) => row.tamerEffect.slug === slug),
      now,
    );
  return { xp: of(XP), coins: of(COINS) };
}

/** Os itens do Domador: agem no jogador, sem escolher Ecobeast (new-items/06). */
@Injectable()
export class TamerItemsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly players: PlayerService,
  ) {}

  /** Nulo quando o item não é do Domador. */
  async use(
    userId: string,
    itemId: number,
  ): Promise<CareUseResponseDto | null> {
    if (itemId < 1 || itemId > MAX_INT) return null;
    const item = await this.prisma.item.findUnique({
      where: { id: itemId },
      select: { tamerEffectId: true, effectMinutes: true, effectValue: true },
    });
    if (!item || !isTamerItem(item)) return null;
    const player = await this.prisma.player.findUnique({
      where: { id: userId },
      select: {
        inventory: { where: { itemId }, select: { quantity: true } },
        tamerEffects: { where: { tamerEffectId: item.tamerEffectId! } },
      },
    });
    if (!player) throw new ConflictException(NO_PLAYER);
    if (player.inventory.length === 0) throw new ConflictException(NO_ITEM);
    const now = new Date();
    const next = extendEffect(
      player.tamerEffects[0] ?? null,
      item.effectMinutes!,
      item.effectValue!,
      now,
    );
    if ('error' in next) throw new ConflictException(next.error);
    const key = { playerId: userId, tamerEffectId: item.tamerEffectId! };
    await this.prisma.$transaction(async (tx) => {
      await spendOne(tx, userId, itemId);
      await tx.playerTamerEffect.deleteMany({
        where: { playerId: userId, endsAt: { lte: now } },
      });
      await tx.playerTamerEffect.upsert({
        where: { playerId_tamerEffectId: key },
        create: { ...key, value: next.value, endsAt: next.endsAt },
        update: { value: next.value, endsAt: next.endsAt },
      });
    });
    return { player: (await this.players.get(userId))!, care: null };
  }
}
