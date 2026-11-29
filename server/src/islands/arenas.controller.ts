import {
  BadRequestException,
  Controller,
  Get,
  Param,
  ParseIntPipe,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { BadgesDto, GateDto } from './arenas.dto.js';
import { ArenasService } from './arenas.service.js';

const interiorId = new ParseIntPipe({
  exceptionFactory: () => new BadRequestException('Sala inválida.'),
});

@ApiTags('Arenas e Liga')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me')
export class ArenasController {
  constructor(private readonly arenas: ArenasService) {}

  @Get('badges')
  @ApiOperation({
    summary: 'Ver o Estojo de Insígnias',
    description:
      'As insígnias do Domador e as Arenas das ilhas do Arquipélago, em ordem: ' +
      'as de ilha fechada vêm sem nome nem ilha (arenas-league/01).',
  })
  @ApiOkResponse({ type: BadgesDto })
  badges(@CurrentUser() userId: string): Promise<BadgesDto> {
    return this.arenas.badgesOf(userId);
  }

  @Get('interiors/:id/gate')
  @ApiOperation({
    summary: 'Ver a placa da porta',
    description:
      'Antes de entrar numa sala: na de uma Arena, a regra da casa (o formato, as marcas e o ' +
      'nível máximo), se está trancada, a avaliação com a equipe de agora e quem passa do ' +
      'nível máximo (arenas-league/02). Numa sala comum, `kind` é nulo.',
  })
  @ApiOkResponse({ type: GateDto })
  gate(
    @CurrentUser() userId: string,
    @Param('id', interiorId) id: number,
  ): Promise<GateDto> {
    return this.arenas.gate(userId, id);
  }
}
