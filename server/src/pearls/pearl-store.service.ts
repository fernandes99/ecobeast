import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { Prisma } from '../generated/prisma/client.js';
import { PlayerDto } from '../player/player.dto.js';
import { PlayerService } from '../player/player.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { GooglePlayApi, STORE_OFF } from './google-play.js';
import { changePearls } from './pearls.js';

export const NO_PLAYER = 'Crie seu Domador primeiro.';
export const INVALID_PURCHASE =
  'Essa compra não foi encontrada na Google Play.';
export const NOT_PAID = 'O pagamento dessa compra ainda não foi concluído.';

const PAID = 0;
const NOT_CONSUMED = 0;

/**
 * A compra de Pérolas pela Google Play (premium-currency/04): confere a compra
 * com o Google, soma as Pérolas uma vez só por pedido e consome a compra.
 */
@Injectable()
export class PearlStoreService {
  private readonly logger = new Logger(PearlStoreService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly players: PlayerService,
    private readonly google: GooglePlayApi,
  ) {}

  async purchase(
    userId: string,
    productId: string,
    token: string,
  ): Promise<PlayerDto> {
    if (!this.google.configured)
      throw new ServiceUnavailableException(STORE_OFF);
    if (!(await this.prisma.player.findUnique({ where: { id: userId } }))) {
      throw new ConflictException(NO_PLAYER);
    }
    const pack = await this.prisma.pearlPack.findUnique({
      where: { productId },
    });
    if (!pack) throw new BadRequestException(INVALID_PURCHASE);
    const purchase = await this.google.getPurchase(productId, token);
    if (!purchase) throw new BadRequestException(INVALID_PURCHASE);

    // O pedido só vem do Google, então o histórico se consulta depois dele.
    const credited = await this.prisma.pearlLedgerEntry.findFirst({
      where: { reason: 'purchase', storeOrderId: purchase.orderId },
    });
    if (credited) {
      if (credited.playerId !== userId) {
        throw new BadRequestException(INVALID_PURCHASE);
      }
    } else {
      if (purchase.purchaseState !== PAID) {
        throw new BadRequestException(NOT_PAID);
      }
      if (purchase.consumptionState !== NOT_CONSUMED) {
        throw new BadRequestException(INVALID_PURCHASE);
      }
      await this.credit(userId, pack, purchase.orderId, purchase.quantity);
    }
    if (purchase.consumptionState === NOT_CONSUMED) {
      await this.consumeQuietly(productId, token);
    }
    return (await this.players.get(userId))!;
  }

  private async credit(
    userId: string,
    pack: { pearls: number; bonusPearls: number },
    orderId: string,
    quantity: number,
  ): Promise<void> {
    try {
      await this.prisma.$transaction((tx) =>
        changePearls(tx, userId, (pack.pearls + pack.bonusPearls) * quantity, {
          reason: 'purchase',
          storeOrderId: orderId,
          quantity,
        }),
      );
    } catch (error) {
      // Dois avisos da mesma compra ao mesmo tempo: o segundo bate no único.
      const duplicated =
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002';
      if (!duplicated) throw error;
    }
  }

  /** Sem consumir, o jogo manda a compra de novo ao abrir, e ela não soma outra vez. */
  private async consumeQuietly(productId: string, token: string) {
    try {
      await this.google.consume(productId, token);
    } catch (error) {
      this.logger.warn(
        `Compra de ${productId} não consumida: ${String(error)}`,
      );
    }
  }
}
