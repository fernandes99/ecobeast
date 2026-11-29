import {
  Body,
  Controller,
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
import { EDITOR_INTERIOR_NOT_FOUND } from './interiors-editor.service.js';
import { VenueBodyDto, VenueDto } from './venues-editor.dto.js';
import { VenuesEditorService } from './venues-editor.service.js';

const islandId = new ParseIntPipe({
  exceptionFactory: () => new NotFoundException(ISLAND_NOT_FOUND),
});
const interiorId = new ParseIntPipe({
  exceptionFactory: () => new NotFoundException(EDITOR_INTERIOR_NOT_FOUND),
});
const NOT_FOUND = `Com \`MAP_EDITOR_USER_IDS\` vazia, "Rota não encontrada."; senão, "${ISLAND_NOT_FOUND}" ou "${EDITOR_INTERIOR_NOT_FOUND}"`;

@ApiTags('Editor de Arenas e Liga')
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
@Controller('editor/islands/:islandId/venues')
export class VenuesEditorController {
  constructor(private readonly venues: VenuesEditorService) {}

  @Get(':interiorId')
  @ApiOperation({
    summary: 'A Arena ou a Liga de uma sala',
    description:
      'O que a sala é na ilha (Arena, Liga ou nada), com a insígnia, a regra da casa e o ' +
      'Mestre, ou o nome, as insígnias pedidas e os 5 da Liga; as ordens das outras Arenas, ' +
      'as Arenas sem prédio e os NPCs da sala, com o Domador de cada um (arena-editor/01).',
  })
  @ApiOkResponse({ type: VenueDto })
  @ApiNotFoundResponse({ description: NOT_FOUND })
  read(
    @Param('islandId', islandId) island: number,
    @Param('interiorId', interiorId) interior: number,
  ): Promise<VenueDto> {
    return this.venues.read(island, interior);
  }

  @Put(':interiorId')
  @ApiOperation({
    summary: 'Gravar a Arena ou a Liga de uma sala',
    description:
      'Marca a sala como Arena, Liga ou nada, numa transação. Apagar insígnias, o Hall da ' +
      'Fama ou tentativas pede `confirm_loss`. Vale na próxima entrada no prédio.',
  })
  @ApiOkResponse({ type: VenueDto })
  @ApiNotFoundResponse({ description: NOT_FOUND })
  @ApiBadRequestResponse({
    description:
      'O nome fora de 1 a 40 letras; a ordem menor que 1; o símbolo ou a cor fora do formato; ' +
      'o nível máximo fora de 1 a 100; uma marca repetida, que não existe ou fora de 1 a 12 ' +
      'casas; a Liga sem 5 NPCs diferentes ou pedindo menos de 1 insígnia.',
  })
  @ApiConflictResponse({
    description:
      '"Salve a ilha com um prédio nesta sala antes."; "A ilha já tem a Arena <n>: <nome>."; ' +
      '"O Mestre tem de estar nesta sala."; "Faça <nome> Domador antes, com a equipe."; ' +
      '"<nome> já é Mestre da Arena <nome>."; "Já existe a Liga <nome>: só pode haver uma."; ' +
      '"Isso apaga a insígnia de N jogadores." (sem `confirm_loss`).',
  })
  save(
    @Param('islandId', islandId) island: number,
    @Param('interiorId', interiorId) interior: number,
    @Body() body: VenueBodyDto,
  ): Promise<VenueDto> {
    return this.venues.save(island, interior, body);
  }
}
