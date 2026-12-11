import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiOkResponse,
  ApiOperation,
  ApiServiceUnavailableResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { PlayerResponseDto } from '../player/player.dto.js';
import { STORE_DOWN, STORE_OFF } from './google-play.js';
import {
  INVALID_PURCHASE,
  NO_PLAYER,
  NOT_PAID,
  PearlStoreService,
} from './pearl-store.service.js';
import { PearlPurchaseBodyDto } from './pearls.dto.js';

@ApiTags('Pérolas')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me/pearls')
export class PearlsController {
  constructor(private readonly store: PearlStoreService) {}

  @Post('purchase')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Receber as Pérolas de uma compra da Google Play',
    description:
      'Confere a compra com a Google Play e soma `pearls + bonus_pearls` do ' +
      'pacote, com a linha `purchase` no histórico, e consome a compra. A mesma ' +
      'compra mandada de novo devolve o jogador sem somar outra vez ' +
      '(premium-currency/04).',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: `Token falso, de outro produto ou já usado: "${INVALID_PURCHASE}" Pagamento pendente: "${NOT_PAID}"`,
  })
  @ApiConflictResponse({ description: `Sem Domador: "${NO_PLAYER}"` })
  @ApiServiceUnavailableResponse({
    description: `Sem a chave da Google Play no servidor: "${STORE_OFF}" Google fora do ar: "${STORE_DOWN}"`,
  })
  async purchase(
    @CurrentUser() userId: string,
    @Body() body: PearlPurchaseBodyDto,
  ): Promise<PlayerResponseDto> {
    return {
      player: await this.store.purchase(
        userId,
        body.product_id,
        body.purchase_token,
      ),
    };
  }
}
