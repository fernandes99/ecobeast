import { NO_ENERGY } from '../energy/energy.service.js';
import { NO_PENDING, TEAM_INCOMPLETE } from '../ranked/ranked.service.js';
import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiCreatedResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import {
  HOSTILE_TOO_FAR,
  INVALID_ACTION,
  INVALID_ENEMY,
  INVALID_POSITION,
  NO_CHALLENGER,
  NO_EXPLORATION,
  NO_TAMER_HERE,
  NOT_HOSTILE,
  NOTHING_HERE,
  StartWildBodyDto,
  TAMER_WAITING,
  UNREACHABLE,
} from '../battle/battle.dto.js';
import { NO_BATTLE } from '../battle/battle.dto.js';
import {
  BoardBattleResponseDto,
  BoardVezBodyDto,
  INVALID_ISLAND_TAMER,
  INVALID_SKILL_TEST,
  SKILL_TEST_LEVEL,
  StartBoardBattleBodyDto,
  StartIslandTamerBodyDto,
  StartSkillTestBodyDto,
} from './board-battle.dto.js';
import {
  ARENA_LOCKED,
  NO_ISLAND_TAMER,
} from '../islands/island-tamers.service.js';
import { toBoardInput } from './board-battle.mapper.js';
import { BoardBattleService } from './board-battle.service.js';

const NO_TEAM_RESPONSES =
  'Sem Domador ou sem equipe: "Crie seu Domador primeiro." ' +
  'Sem nenhum Ecobeast com HP: "Cure sua equipe no Refúgio."';

@ApiTags('Luta no tabuleiro')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me/board-battle')
export class BoardBattleController {
  constructor(private readonly battles: BoardBattleService) {}

  @Post()
  @ApiOperation({
    summary: 'Começar uma luta de teste no tabuleiro',
    description:
      'Começa uma luta no tabuleiro contra a equipe de `enemies`, com `slots` ' +
      'vagas de cada lado. Com `team`, o lado do jogador é emprestado e nada ' +
      'é gravado (debug-panels/02). A rota só existe com `ENABLE_TEST_BATTLE` ligada. ' +
      'Uma luta em andamento, de qualquer tipo, é descartada, sem gravar nada.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiBadRequestResponse({
    description: `Espécie, nível ou vagas inválidos: "${INVALID_ENEMY}"`,
  })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  @ApiConflictResponse({ description: NO_TEAM_RESPONSES })
  start(
    @CurrentUser() userId: string,
    @Body() body: StartBoardBattleBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.start(
      userId,
      body.enemies.map(({ species_id, level }) => ({
        speciesId: species_id,
        level,
      })),
      body.slots ?? 1,
      body.team?.map(({ species_id, level }) => ({
        speciesId: species_id,
        level,
      })),
    );
  }

  @Post('skill-test')
  @ApiOperation({
    summary: 'Começar a luta de teste de uma Técnica',
    description:
      'O Testar técnica do F1: uma luta de `slots` vagas (1×1 sem ela) com ' +
      'Ecobeasts emprestados de `species_id`, cada um com a Técnica `skill_id` ' +
      'no 1º espaço, contra `enemy_species_id`, todos no `level`. Do lado do jogador, as Técnicas ' +
      'não gastam PP nem esperam o countdown; com `enemy_idle`, o oponente só ' +
      'passa a vez. Sem itens nem moedas, e nada da luta é gravado: nem a ' +
      'equipe, nem o Bestiário. A rota só existe com `ENABLE_TEST_BATTLE` ' +
      'ligada. Uma luta em andamento, de qualquer tipo, é descartada.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiBadRequestResponse({
    description: `Técnica, espécie ou nível inválidos: "${INVALID_SKILL_TEST}"`,
  })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  startSkillTest(
    @CurrentUser() userId: string,
    @Body() body: StartSkillTestBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.startSkillTest(userId, {
      skillId: body.skill_id,
      speciesId: body.species_id,
      enemySpeciesId: body.enemy_species_id,
      level: body.level ?? SKILL_TEST_LEVEL,
      enemyIdle: body.enemy_idle === true,
      slots: body.slots ?? 1,
    });
  }

  @Post('wild')
  @ApiOperation({
    summary: 'Começar um encontro selvagem no tabuleiro',
    description:
      'Como `POST /v1/me/battle/wild`, com a luta no tabuleiro e 1 vaga: o ' +
      'Ecobeast sai do hexágono do Domador, e `spawn_id` diz qual foi. ' +
      'Uma luta em andamento, de qualquer tipo, é descartada, sem gravar nada.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiBadRequestResponse({
    description: `Corpo malformado: "${INVALID_POSITION}"`,
  })
  @ApiNotFoundResponse({ description: `Sem exploração: "${NO_EXPLORATION}"` })
  @ApiConflictResponse({
    description:
      `Sem energia, antes das outras conferências e sem tirar nada do mapa (energy/01): "${NO_ENERGY}" ` +
      `${NO_TEAM_RESPONSES} Longe demais para o tempo que passou: "${UNREACHABLE}" ` +
      `Nenhum Ecobeast no hexágono: "${NOTHING_HERE}" ` +
      `Um Domador NPC no hexágono, que vem primeiro: "${TAMER_WAITING}" ` +
      `Com \`spawn_id\`: o Ecobeast não é hostil, "${NOT_HOSTILE}", ou o ` +
      `Domador está fora da coleira dele, "${HOSTILE_TOO_FAR}"`,
  })
  startWild(
    @CurrentUser() userId: string,
    @Body() body: StartWildBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.startWild(
      userId,
      { q: body.q, r: body.r },
      body.god === true,
      body.debug_weather_id ?? null,
      body.spawn_id ?? null,
    );
  }

  @Post('tamer')
  @ApiOperation({
    summary: 'Começar a luta contra o Domador NPC do hexágono',
    description:
      'A luta obrigatória contra o Domador NPC do hexágono do Domador, de 1×1, ' +
      '2×2 ou 3×3, sem fuga nem Semente. O Domador sai do mapa, e `tamer_id` diz ' +
      'qual foi. A posição é conferida como em `/board-battle/wild`. Perder ' +
      'encerra a exploração. Uma luta em andamento, de qualquer tipo, é ' +
      'descartada, sem gravar nada.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiBadRequestResponse({
    description: `Corpo malformado: "${INVALID_POSITION}"`,
  })
  @ApiNotFoundResponse({ description: `Sem exploração: "${NO_EXPLORATION}"` })
  @ApiConflictResponse({
    description:
      `Sem energia, antes das outras conferências e sem tirar nada do mapa (energy/01): "${NO_ENERGY}" ` +
      `${NO_TEAM_RESPONSES} Longe demais para o tempo que passou: "${UNREACHABLE}" ` +
      `Nenhum Domador no hexágono: "${NO_TAMER_HERE}"`,
  })
  startTamer(
    @CurrentUser() userId: string,
    @Body() body: StartWildBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.startTamer(
      userId,
      { q: body.q, r: body.r },
      body.god === true,
      body.debug_weather_id ?? null,
    );
  }

  @Post('island-tamer')
  @ApiOperation({
    summary: 'Começar a luta contra o Domador de um NPC da ilha',
    description:
      'A luta contra o Domador fixo da ilha explorada (auralis/04): o NPC do ' +
      'catálogo com uma linha em `tamers`, posto na versão publicada da ilha. A ' +
      'equipe é a de `tamer_creatures`, no formato do Domador, sem fuga nem ' +
      'Semente. A distância até o NPC não é conferida. A primeira vitória conta ' +
      'para abrir a ilha seguinte, e a resposta do fim traz `island_unlocked` ' +
      'quando ela abre. Perder encerra a exploração. Uma luta em andamento, de ' +
      'qualquer tipo, é descartada, sem gravar nada.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiBadRequestResponse({
    description: `Corpo malformado: "${INVALID_ISLAND_TAMER}"`,
  })
  @ApiConflictResponse({
    description:
      `Sem energia (energy/01): "${NO_ENERGY}" ` +
      `${NO_TEAM_RESPONSES} Sem exploração numa ilha, ou o NPC não é um ` +
      `Domador dela na versão publicada, ou sem equipe: "${NO_ISLAND_TAMER}" ` +
      `O NPC está na sala de uma Arena trancada: "${ARENA_LOCKED}"`,
  })
  startIslandTamer(
    @CurrentUser() userId: string,
    @Body() body: StartIslandTamerBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.startIslandTamer(
      userId,
      body.npc_id,
      body.god === true,
      body.debug_weather_id ?? null,
    );
  }

  @Post('challenge')
  @ApiOperation({
    summary: 'Desafiar um Domador NPC sorteado',
    description:
      'O Desafiar do Hub: sorteia um Domador NPC na hora, pelas taxas de todos ' +
      'os biomas e pela média de nível da equipe, e começa a luta contra ele, ' +
      'sem fuga nem Semente. Não lê nem muda a exploração. Uma luta em ' +
      'andamento, de qualquer tipo, é descartada, sem gravar nada.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiConflictResponse({
    description:
      `Sem energia (energy/01): "${NO_ENERGY}" ` +
      `${NO_TEAM_RESPONSES} Nenhuma espécie com taxa, ou sem nomes ou falas: ` +
      `"${NO_CHALLENGER}"`,
  })
  startChallenge(
    @CurrentUser() userId: string,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.startChallenge(userId);
  }

  @Post('ranked')
  @ApiOperation({
    summary: 'Começar a luta competitiva',
    description:
      'A luta 3×3 da busca em aberto (POST /v1/me/ranked/match): o time de ' +
      'batalha do jogador contra o do adversário como está agora (ou o Domador ' +
      'sombra), os dois com HP e PP cheios, sem Mochila, fuga nem Semente. ' +
      'Nada da luta é gravado nos Ecobeasts; o fim grava a Glória e o histórico ' +
      'e vem em `ranked`. Encerra a tentativa na Liga.',
  })
  @ApiCreatedResponse({ type: BoardBattleResponseDto })
  @ApiConflictResponse({
    description:
      `Sem busca em aberto: "${NO_PENDING}". Sem o time completo: ` +
      `"${TEAM_INCOMPLETE}"`,
  })
  startRanked(@CurrentUser() userId: string): Promise<BoardBattleResponseDto> {
    return this.battles.startRanked(userId);
  }

  @Post('action')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Jogar a vez no tabuleiro',
    description:
      'No `choose_action`, a vez do Ecobeast do jogador que é o primeiro da ' +
      'fila: `position`, `move` (opcional, até 3 hexágonos livres) e `action`. ' +
      'No `choose_next`, `entries`: quem entra em cada vaga e em qual dos ' +
      '`entry_cells`. O servidor joga as vezes dos selvagens até a próxima vez ' +
      'do jogador, e a resposta traz todos os eventos. Quando `phase` é ' +
      '`ended`, a equipe, os itens, as moedas e os capturados já estão gravados.',
  })
  @ApiOkResponse({ type: BoardBattleResponseDto })
  @ApiBadRequestResponse({
    description:
      `Corpo malformado: "${INVALID_ACTION}" Vez recusada: o motivo em pt-BR, ` +
      'como "Não dá para chegar lá." ou "Esse hexágono está fora do alcance."',
  })
  @ApiNotFoundResponse({
    description: `Sem luta no tabuleiro: "${NO_BATTLE}"`,
  })
  act(
    @CurrentUser() userId: string,
    @Body() body: BoardVezBodyDto,
  ): Promise<BoardBattleResponseDto> {
    return this.battles.act(userId, toBoardInput(body));
  }
}
