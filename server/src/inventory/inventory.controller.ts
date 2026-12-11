import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { NOT_HOLDABLE } from '../domain/items/held-item.js';
import { NO_ITEM } from '../domain/items/use-item.js';
import { PlayerResponseDto } from '../player/player.dto.js';
import { CareUseResponseDto } from './care-items.dto.js';
import { CareItemsService } from './care-items.service.js';
import { TamerItemsService } from './tamer-items.service.js';
import { CREATURE_NOT_FOUND } from '../player/player.service.js';
import { NO_PEARL_PRICE, NOT_ENOUGH_PEARLS } from '../pearls/pearls.js';
import {
  HoldItemBodyDto,
  INVALID_QUANTITY,
  INVALID_ITEM,
  ShopBuyBodyDto,
  UseItemBodyDto,
} from './inventory.dto.js';
import {
  InventoryService,
  NO_PLAYER,
  NOT_ENOUGH_COINS,
  NOT_FOR_SALE,
} from './inventory.service.js';

@ApiTags('Mochila e Loja')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me')
export class InventoryController {
  constructor(
    private readonly inventory: InventoryService,
    private readonly care: CareItemsService,
    private readonly tamerItems: TamerItemsService,
  ) {}

  @Post('shop/buy')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Comprar um item',
    description:
      'Compra `quantity` unidades (1 sem ela), pelo preço × a quantidade. ' +
      'O preço vem do banco, e o jogador recebe o item na ' +
      'Mochila. Moedas e Mochila mudam juntas: ou as duas, ou nenhuma. ' +
      'Um item sem preço, como os de missão, não está à venda. Com `currency` ' +
      '`pearls`, paga com Pérolas pelo `pearl_price` (premium-currency/01).',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: `Item inválido: "${INVALID_ITEM}" Quantidade fora de 1 a 99: "${INVALID_QUANTITY}"`,
  })
  @ApiConflictResponse({
    description: `Sem Domador ou sem equipe: "${NO_PLAYER}" Sem saldo: "${NOT_ENOUGH_COINS}" Item sem preço, como os de missão: "${NOT_FOR_SALE}" Sem Pérolas: "${NOT_ENOUGH_PEARLS}" Sem preço em Pérolas: "${NO_PEARL_PRICE}"`,
  })
  async buy(
    @CurrentUser() userId: string,
    @Body() body: ShopBuyBodyDto,
  ): Promise<PlayerResponseDto> {
    return {
      player: await this.inventory.buy(
        userId,
        body.item_id,
        body.quantity,
        body.currency,
      ),
    };
  }

  @Post('items/use')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Usar um item fora da luta',
    description:
      'Usa 1 unidade em um Ecobeast da equipe. Um item sem efeito não é gasto. ' +
      'A batalha aberta é descartada, sem gravar nada dela. Os itens de ' +
      'cuidado (new-items/04) devolvem também o resumo em `care`; a Evolução e ' +
      'as Técnicas pendentes da Bala se escolhem pelas rotas de progressão.',
  })
  @ApiOkResponse({ type: CareUseResponseDto })
  @ApiBadRequestResponse({ description: `Item inválido: "${INVALID_ITEM}"` })
  @ApiNotFoundResponse({
    description: `Fora da equipe do jogador: "${CREATURE_NOT_FOUND}"`,
  })
  @ApiConflictResponse({
    description:
      `Sem Domador ou sem equipe: "${NO_PLAYER}" Sem o item: "${NO_ITEM}" ` +
      'Item recusado: o motivo em pt-BR, como "Não teria efeito."',
  })
  async use(
    @CurrentUser() userId: string,
    @Body() body: UseItemBodyDto,
  ): Promise<CareUseResponseDto> {
    const { item_id: itemId, creature_uid: creatureUid } = body;
    const tamer = await this.tamerItems.use(userId, itemId);
    if (tamer) return tamer;
    const care = await this.care.use(userId, itemId, creatureUid, {
      statId: body.stat_id,
      skillId: body.skill_id,
      forgetSlot: body.forget_slot,
    });
    if (care) return care;
    return {
      care: null,
      player: await this.inventory.use(userId, itemId, creatureUid, {
        skillSlot: body.skill_slot,
      }),
    };
  }

  @Post('items/hold')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Equipar, trocar ou tirar o item de um Ecobeast',
    description:
      'Equipar tira 1 unidade da Mochila; trocar devolve o item antigo; ' +
      '`item_id` nulo tira o item e o devolve. Vale para a equipe e o ' +
      'Santuário. O mesmo item, ou tirar de quem não segura nada, não muda ' +
      'nada. A batalha aberta é descartada, sem gravar nada dela.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({ description: `Item inválido: "${INVALID_ITEM}"` })
  @ApiNotFoundResponse({
    description: `Inexistente ou de outro Domador: "${CREATURE_NOT_FOUND}"`,
  })
  @ApiConflictResponse({
    description:
      `Sem Domador: "${NO_PLAYER}" Sem o item: "${NO_ITEM}" ` +
      `Item que não se equipa: "${NOT_HOLDABLE}"`,
  })
  async hold(
    @CurrentUser() userId: string,
    @Body() body: HoldItemBodyDto,
  ): Promise<PlayerResponseDto> {
    const { creature_uid: creatureUid, item_id: itemId } = body;
    return {
      player: await this.inventory.hold(userId, creatureUid, itemId ?? null),
    };
  }
}
