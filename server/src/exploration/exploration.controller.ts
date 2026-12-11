import { NO_ENERGY } from '../energy/energy.service.js';
import { Body, Controller, Delete, Post, Put, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiConflictResponse,
  ApiBadRequestResponse,
  ApiCreatedResponse,
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { EditorGuard, NOT_AN_EDITOR } from '../editor/editor.guard.js';
import {
  INVALID_ENEMY,
  NO_CHALLENGER,
  NO_EXPLORATION,
} from '../battle/battle.dto.js';
import {
  DebugClearResponseDto,
  DebugSpawnBodyDto,
  DebugSpawnResponseDto,
  DebugTamerBodyDto,
  DebugTamerResponseDto,
  ExplorationPositionDto,
  ExplorationResponseDto,
  HexCoordDto,
  INVALID_DEBUG_MINUTE,
  INVALID_POSITION,
  INVALID_TAMER,
  StartExplorationBodyDto,
} from './exploration.dto.js';
import { ISLAND_LOCKED } from '../islands/archipelago.service.js';
import { ISLAND_NOT_FOUND } from '../islands/islands.service.js';
import {
  ExplorationService,
  NO_PLAYER,
  NO_TEAM,
} from './exploration.service.js';

const CLOSED =
  '`ENABLE_TEST_BATTLE` desligada, ou sem exploração: "' + NO_EXPLORATION + '"';

@ApiTags('Exploração')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me/exploration')
export class ExplorationController {
  constructor(private readonly exploration: ExplorationService) {}

  @Post()
  @ApiOperation({
    summary: 'Começar uma exploração',
    description:
      'Sem corpo, gera um mapa hexagonal novo, com seed sorteada pelo servidor, e ' +
      'sorteia os Ecobeasts e os Domadores NPC dele pelas taxas de cada bioma e ' +
      'pela média de nível da equipe; cada chamada devolve outro mapa. Com ' +
      '`{island_id}`, devolve a versão publicada da ilha, com as construções, ' +
      'sem Domadores NPC e com os Ecobeasts sorteados pelas áreas: a quantidade ' +
      'de cada área, cada um num hexágono dela fora de construção, a espécie ' +
      'pelo peso e o nível entre o mínimo e o máximo. Nos dois casos, o servidor ' +
      'guarda os Ecobeasts, os Domadores e a posição do Domador até a próxima ' +
      'exploração. Só nascem os Ecobeasts selvagens da parte do dia do momento ' +
      'da entrada (`species_day_phases`); os Domadores NPC levam qualquer um.',
  })
  @ApiCreatedResponse({ type: ExplorationResponseDto })
  @ApiBadRequestResponse({
    description:
      `\`island_id\` que não é um inteiro maior que 0: "${ISLAND_NOT_FOUND}"; ` +
      `\`debug_minute\` fora de 0 a 1439: "${INVALID_DEBUG_MINUTE}"`,
  })
  @ApiNotFoundResponse({
    description: `A ilha não existe ou nunca foi publicada: "${ISLAND_NOT_FOUND}"`,
  })
  @ApiForbiddenResponse({
    description: `Ilha do Arquipélago que o Domador ainda não abriu: "${ISLAND_LOCKED}"`,
  })
  @ApiConflictResponse({
    description:
      `Sem Domador: "${NO_PLAYER}"; sem equipe, fora da ilha casa: "${NO_TEAM}"; ` +
      `sem energia para uma luta, antes de gerar o mapa: "${NO_ENERGY}" (energy/01). ` +
      'Sem equipe, a ilha casa abre (é onde a introdução escolhe o primeiro Ecobeast).',
  })
  start(
    @CurrentUser() userId: string,
    @Body() body: StartExplorationBodyDto,
  ): Promise<ExplorationResponseDto> {
    return this.exploration.start(userId, body?.island_id, body?.debug_minute);
  }

  @Post('spawns')
  @ApiOperation({
    summary: 'Spawn de depuração',
    description:
      'Põe um Ecobeast da espécie escolhida num hexágono da exploração guardada, ' +
      'para Procurar enfrentá-lo. Sem `level`, usa a média de nível da equipe. ' +
      'A rota só existe com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiCreatedResponse({ type: DebugSpawnResponseDto })
  @ApiBadRequestResponse({
    description: `Espécie que não existe ou nível fora de 1 a 100: "${INVALID_ENEMY}"`,
  })
  @ApiNotFoundResponse({ description: CLOSED })
  debugSpawn(
    @CurrentUser() userId: string,
    @Body() body: DebugSpawnBodyDto,
  ): Promise<DebugSpawnResponseDto> {
    return this.exploration.debugSpawn(userId, body);
  }

  @Post('tamers')
  @ApiOperation({
    summary: 'Domador de depuração',
    description:
      'Põe um Domador NPC do tamanho pedido (1, 2 ou 3) num hexágono da ' +
      'exploração guardada, no lugar do que houver ali. A equipe é sorteada com ' +
      'as taxas de todos os biomas, como a do Desafiar. A rota só existe com ' +
      '`ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiCreatedResponse({ type: DebugTamerResponseDto })
  @ApiBadRequestResponse({
    description: `Posição ou tamanho inválidos: "${INVALID_TAMER}"`,
  })
  @ApiNotFoundResponse({ description: CLOSED })
  @ApiConflictResponse({
    description: `Nenhuma espécie com taxa, ou sem nomes ou falas: "${NO_CHALLENGER}"`,
  })
  debugTamer(
    @CurrentUser() userId: string,
    @Body() body: DebugTamerBodyDto,
  ): Promise<DebugTamerResponseDto> {
    return this.exploration.debugTamer(userId, body);
  }

  @Delete('spawns')
  @ApiOperation({
    summary: 'Remover os Ecobeasts e os Domadores da depuração',
    description:
      'Tira da exploração todos os Ecobeasts postos pelo spawn de depuração e ' +
      'todos os Domadores postos pela rota de Domador de depuração, e só eles. A ' +
      'rota só existe com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiOkResponse({ type: DebugClearResponseDto })
  @ApiNotFoundResponse({ description: CLOSED })
  debugClear(@CurrentUser() userId: string): DebugClearResponseDto {
    return this.exploration.debugClear(userId);
  }

  @Put('position')
  @UseGuards(EditorGuard)
  @ApiOperation({
    summary: 'Teleporte de depuração',
    description:
      'Troca a posição conferida da exploração guardada pelo hexágono dado, ' +
      'como se o Domador tivesse andado até ele, e o Procurar e o Domador NPC ' +
      'valem nele na hora. O servidor não confere se o hexágono é andável. Só ' +
      'para quem está em `MAP_EDITOR_USER_IDS`.',
  })
  @ApiOkResponse({ type: HexCoordDto })
  @ApiBadRequestResponse({ description: `"${INVALID_POSITION}"` })
  @ApiForbiddenResponse({
    description: `Quem chama não está em \`MAP_EDITOR_USER_IDS\`: "${NOT_AN_EDITOR}"`,
  })
  @ApiNotFoundResponse({
    description: `Com \`MAP_EDITOR_USER_IDS\` vazia, "Rota não encontrada."; sem exploração: "${NO_EXPLORATION}"`,
  })
  setPosition(
    @CurrentUser() userId: string,
    @Body() body: ExplorationPositionDto,
  ): HexCoordDto {
    return this.exploration.setPosition(userId, body);
  }
}
