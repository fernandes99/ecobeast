import {
  Body,
  Controller,
  Delete,
  Get,
  NotFoundException,
  Param,
  ParseIntPipe,
  Put,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiForbiddenResponse,
  ApiNotFoundResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { ISLAND_NOT_FOUND } from '../islands/islands.service.js';
import { EditorGuard } from './editor.guard.js';
import { NPC_NOT_FOUND } from './npcs-editor.service.js';
import {
  IslandTamersDto,
  TamerBodyDto,
  TamerDeleteDto,
  TamerDto,
  TamerReadDto,
} from './tamers-editor.dto.js';
import { NOT_A_TAMER, TamersEditorService } from './tamers-editor.service.js';

const npcId = new ParseIntPipe({
  exceptionFactory: () => new NotFoundException(NPC_NOT_FOUND),
});
const islandId = new ParseIntPipe({
  exceptionFactory: () => new NotFoundException(ISLAND_NOT_FOUND),
});

@ApiTags('Editor de Domadores')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiForbiddenResponse({
  description: 'Quem chama não está em `MAP_EDITOR_USER_IDS`.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard, EditorGuard)
@Controller('editor')
export class TamersEditorController {
  constructor(private readonly tamers: TamersEditorService) {}

  @Get('islands/:id/tamers')
  @ApiOperation({
    summary: 'Os Domadores de uma ilha',
    description: 'Os NPCs que são Domadores fixos da ilha (`tamers`).',
  })
  @ApiOkResponse({ type: IslandTamersDto })
  @ApiNotFoundResponse({
    description: `Com \`MAP_EDITOR_USER_IDS\` vazia, "Rota não encontrada."; id que não é número, "${ISLAND_NOT_FOUND}"`,
  })
  listOfIsland(@Param('id', islandId) id: number): Promise<IslandTamersDto> {
    return this.tamers.listOfIsland(id);
  }

  @Get('tamers/:npcId')
  @ApiOperation({
    summary: 'O Domador de um NPC',
    description:
      'O Domador fixo do NPC, com a ilha, o formato, a equipe, a Arena de que ele é Mestre ' +
      'e quantos jogadores já o venceram; `tamer` nulo quando o NPC não é Domador.',
  })
  @ApiOkResponse({ type: TamerReadDto })
  @ApiNotFoundResponse({ description: `"${NPC_NOT_FOUND}"` })
  read(@Param('npcId', npcId) id: number): Promise<TamerReadDto> {
    return this.tamers.read(id);
  }

  @Put('tamers/:npcId')
  @ApiOperation({
    summary: 'Pôr ou trocar o Domador de um NPC',
    description:
      'Cria o Domador ou troca o formato, o "conta para abrir" e a equipe inteira, numa ' +
      'transação, mantendo o id dele (e as vitórias). Vale na próxima luta.',
  })
  @ApiOkResponse({ type: TamerDto })
  @ApiNotFoundResponse({ description: `"${NPC_NOT_FOUND}"` })
  @ApiBadRequestResponse({
    description:
      '"Essa ilha não existe."; o formato fora de 1 a 3; a equipe vazia, com mais de 6 ou menor ' +
      'que o formato; uma espécie que não existe; um nível fora de 1 a 100.',
  })
  @ApiConflictResponse({
    description:
      '"Esse NPC já é Domador de <ilha>."; "Esse Domador é o Mestre da Arena <nome>: edite pelo painel do Supabase."',
  })
  save(
    @Param('npcId', npcId) id: number,
    @Body() body: TamerBodyDto,
  ): Promise<TamerDto> {
    return this.tamers.save(id, body);
  }

  @Delete('tamers/:npcId')
  @ApiOperation({
    summary: 'Tirar o Domador de um NPC',
    description:
      'Apaga o Domador, a equipe e as vitórias dele. As ilhas que elas abriram continuam abertas.',
  })
  @ApiOkResponse({ type: TamerDeleteDto })
  @ApiNotFoundResponse({ description: `"${NPC_NOT_FOUND}"; "${NOT_A_TAMER}"` })
  @ApiConflictResponse({
    description:
      '"Esse Domador é o Mestre da Arena <nome>: edite pelo painel do Supabase."',
  })
  remove(@Param('npcId', npcId) id: number): Promise<TamerDeleteDto> {
    return this.tamers.remove(id);
  }
}
