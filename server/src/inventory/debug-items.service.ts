import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Env } from '../config/env.js';
import { PlayerDto } from '../player/player.dto.js';
import { PlayerService } from '../player/player.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { BattleStore } from '../battle/battle.store.js';
import { INVALID_ITEM } from './inventory.dto.js';
import { NO_PLAYER } from './inventory.service.js';

/** O "Dar item" do F5 (new-items/01): soma itens à Mochila, sem contar nas missões. */
@Injectable()
export class DebugItemsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly players: PlayerService,
    private readonly battles: BattleStore,
    private readonly config: ConfigService<Env, true>,
  ) {}

  async give(
    userId: string,
    itemId: number,
    quantity: number,
  ): Promise<PlayerDto> {
    if (!this.config.get('ENABLE_TEST_BATTLE', { infer: true })) {
      throw new NotFoundException('Rota não encontrada.');
    }
    if (!(await this.prisma.item.findUnique({ where: { id: itemId } }))) {
      throw new BadRequestException(INVALID_ITEM);
    }
    if (!(await this.prisma.player.findUnique({ where: { id: userId } }))) {
      throw new ConflictException(NO_PLAYER);
    }
    this.battles.delete(userId);
    await this.prisma.inventoryItem.upsert({
      where: { playerId_itemId: { playerId: userId, itemId } },
      create: { playerId: userId, itemId, quantity },
      update: { quantity: { increment: quantity } },
    });
    return (await this.players.get(userId))!;
  }
}
