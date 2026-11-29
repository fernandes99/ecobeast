import { Controller, Get, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import { AuthGuard } from '../auth/auth.guard.js';
import { ExploreIntroResponseDto } from './explore-intro.dto.js';
import { ExploreIntroService } from './explore-intro.service.js';

@ApiTags('Exploração')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('explore-intro')
export class ExploreIntroController {
  constructor(private readonly intro: ExploreIntroService) {}

  @Get()
  @ApiOperation({
    summary: 'As paisagens da apresentação do mapa sorteado',
    description:
      'As 7 paisagens que o jogo mostra antes do primeiro mapa sorteado ' +
      '(explore-intro/01): mapas do gerador por seeds fixas, recortados na janela ' +
      'que a câmera atravessa, com uma margem, cada um com a parte do dia em que ' +
      'aparece e até 4 Ecobeasts passeando, sorteados entre os que nascem nos ' +
      'biomas dela nessa parte do dia, com um raro quando houver. Só enfeite: nada ' +
      'fica guardado na exploração. O servidor gera na primeira chamada e guarda.',
  })
  @ApiOkResponse({ type: ExploreIntroResponseDto })
  showcases(): Promise<ExploreIntroResponseDto> {
    return this.intro.showcases();
  }
}
