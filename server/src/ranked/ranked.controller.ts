import {
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  Put,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import {
  INVALID_TEAM,
  RankedHistoryResponseDto,
  RankedLeaderboardResponseDto,
  RankedMatchResponseDto,
  RankedProfileResponseDto,
  RankedResultDto,
  RankedTeamBodyDto,
} from './ranked.dto.js';
import {
  MATCH_OPEN,
  NEED_THREE,
  NO_FIGHT,
  NO_PROFILE,
  RankedService,
  TEAM_INCOMPLETE,
} from './ranked.service.js';

@ApiTags('Competitivo')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me/ranked')
export class RankedController {
  constructor(private readonly ranked: RankedService) {}

  @Get()
  @ApiOperation({
    summary: 'Ler a Glória e o time de batalha',
    description:
      'A Glória, o time de batalha de 3 e as defesas novas no histórico. Na ' +
      'primeira vez, cria o perfil com Glória 0 e o time com os 3 primeiros ' +
      '(a equipe na ordem, depois o Santuário pela captura). Só quem já abriu ' +
      'a tela de Batalha aparece na busca dos outros.',
  })
  @ApiOkResponse({ type: RankedProfileResponseDto })
  @ApiConflictResponse({ description: `Menos de 3 Ecobeasts: "${NEED_THREE}"` })
  async profile(
    @CurrentUser() userId: string,
  ): Promise<RankedProfileResponseDto> {
    return { ranked: await this.ranked.profile(userId) };
  }

  @Put('team')
  @ApiOperation({
    summary: 'Trocar o time de batalha',
    description:
      'Os 3 Ecobeasts que atacam e defendem, de qualquer lugar (equipe ou ' +
      'Santuário), em ordem. Não muda a equipe de Explorar.',
  })
  @ApiOkResponse({ type: RankedProfileResponseDto })
  @ApiBadRequestResponse({
    description: `Fora de 3 Ecobeasts distintos seus: "${INVALID_TEAM}"`,
  })
  @ApiConflictResponse({
    description: `Sem perfil: "${NO_PROFILE}". Com uma batalha aberta: "${MATCH_OPEN}"`,
  })
  async saveTeam(
    @CurrentUser() userId: string,
    @Body() body: RankedTeamBodyDto,
  ): Promise<RankedProfileResponseDto> {
    return { ranked: await this.ranked.saveTeam(userId, body.creature_uids) };
  }

  @Post('match')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Buscar um adversário',
    description:
      'Procura outro jogador com Glória e soma de níveis do time parecidas, ' +
      'abrindo a faixa aos poucos e pulando os adversários dos 3 últimos ' +
      'ataques; sem ninguém, o Domador sombra. Com uma busca ainda não jogada, ' +
      'devolve o mesmo adversário. Uma luta competitiva largada conta como ' +
      'derrota antes da busca nova.',
  })
  @ApiOkResponse({ type: RankedMatchResponseDto })
  @ApiConflictResponse({
    description: `Sem o time completo: "${TEAM_INCOMPLETE}"`,
  })
  match(@CurrentUser() userId: string): Promise<RankedMatchResponseDto> {
    return this.ranked.match(userId);
  }

  @Post('forfeit')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Desistir da luta competitiva',
    description: 'A luta em andamento termina como derrota.',
  })
  @ApiOkResponse({ type: RankedResultDto })
  @ApiConflictResponse({ description: `Sem luta em andamento: "${NO_FIGHT}"` })
  forfeit(@CurrentUser() userId: string): Promise<RankedResultDto> {
    return this.ranked.forfeit(userId);
  }

  @Get('history')
  @ApiOperation({
    summary: 'Ler o histórico',
    description:
      'As últimas 30 lutas competitivas, ataques e defesas, da mais nova para ' +
      'a mais velha. Marca as defesas como vistas.',
  })
  @ApiOkResponse({ type: RankedHistoryResponseDto })
  async history(
    @CurrentUser() userId: string,
  ): Promise<RankedHistoryResponseDto> {
    return { matches: await this.ranked.history(userId) };
  }

  @Get('leaderboard')
  @ApiOperation({
    summary: 'Ler o ranking',
    description:
      'Os 50 primeiros em Glória entre os Domadores com o time de batalha ' +
      'completo, a posição de quem pede e quem está logo à frente. Não cria ' +
      'o perfil nem muda nada.',
  })
  @ApiOkResponse({ type: RankedLeaderboardResponseDto })
  async leaderboard(
    @CurrentUser() userId: string,
  ): Promise<RankedLeaderboardResponseDto> {
    return this.ranked.leaderboard(userId);
  }
}
