import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiConflictResponse,
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import {
  BoardBattleResponseDto,
  StartLeagueBodyDto,
} from './board-battle.dto.js';
import {
  BoardBattleService,
  LEAGUE_LOCKED,
  LEAGUE_NOT_READY,
} from './board-battle.service.js';

@ApiTags('Arenas e Liga')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me/league')
export class LeagueController {
  constructor(private readonly battles: BoardBattleService) {}

  @Post('fight')
  @ApiOperation({
    summary: 'Desafiar a Liga',
    description:
      'Começa a luta contra o membro da vez da Liga (1 a 4 são os Guardiões e 5 o Campeão), ' +
      'criando a tentativa se não houver. Vale do Hub ou da sala da Liga. Curar a equipe, ' +
      'trazer ou guardar um Ecobeast e começar outra luta encerram a tentativa (arenas-league/04).',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiConflictResponse({
    description: `"${LEAGUE_LOCKED}"; "${LEAGUE_NOT_READY}"; sem equipe, os erros das outras lutas.`,
  })
  fight(
    @CurrentUser() userId: string,
    @Body() body: StartLeagueBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.startLeague(userId, body.god ?? false);
  }

  @Post('abandon')
  @HttpCode(204)
  @ApiOperation({
    summary: 'Desistir da tentativa da Liga',
    description:
      'Apaga a tentativa em andamento; a próxima recomeça do primeiro Guardião.',
  })
  @ApiNoContentResponse()
  async abandon(@CurrentUser() userId: string): Promise<void> {
    await this.battles.abandonLeague(userId);
  }
}
