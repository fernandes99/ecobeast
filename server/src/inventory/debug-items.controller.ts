import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiOperation,
  ApiProperty,
  ApiTags,
} from '@nestjs/swagger';
import { IsIn, IsInt } from 'class-validator';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { PlayerResponseDto } from '../player/player.dto.js';
import { DebugItemsService } from './debug-items.service.js';
import {
  INVALID_ITEM,
  INVALID_QUANTITY,
  MAX_BUY_QUANTITY,
} from './inventory.dto.js';
import { NO_PLAYER } from './inventory.service.js';

const QUANTITIES = Array.from({ length: MAX_BUY_QUANTITY }, (_, i) => i + 1);

export class DebugItemsBodyDto {
  @ApiProperty({ description: 'Id do item.', example: 22 })
  @IsInt({ message: INVALID_ITEM })
  item_id: number;

  @ApiProperty({
    description: `Quantas, de 1 a ${MAX_BUY_QUANTITY}.`,
    example: 5,
  })
  @IsIn(QUANTITIES, { message: INVALID_QUANTITY })
  quantity: number;
}

@ApiTags('Mochila e Loja')
@ApiBearerAuth()
@UseGuards(AuthGuard)
@Controller('me')
export class DebugItemsController {
  constructor(private readonly items: DebugItemsService) {}

  @Post('debug/items')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Depuração: pôr itens na Mochila',
    description:
      'Soma `quantity` do item à Mochila, sem contar como item ganho nas ' +
      'missões (new-items/01). Descarta a batalha aberta. A rota só existe ' +
      'com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: `Item inválido: "${INVALID_ITEM}" Quantidade fora de 1 a 99: "${INVALID_QUANTITY}"`,
  })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  @ApiConflictResponse({ description: `Sem Domador: "${NO_PLAYER}"` })
  async give(
    @CurrentUser() userId: string,
    @Body() body: DebugItemsBodyDto,
  ): Promise<PlayerResponseDto> {
    return {
      player: await this.items.give(userId, body.item_id, body.quantity),
    };
  }
}
