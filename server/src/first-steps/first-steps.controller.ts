import {
  BadRequestException,
  Controller,
  Get,
  HttpCode,
  Param,
  ParseIntPipe,
  Post,
  UseGuards,
} from '@nestjs/common';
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
import {
  FirstStepClaimResponseDto,
  FirstStepsResponseDto,
} from './first-steps.dto.js';
import {
  FIRST_STEP_CLAIMED,
  FIRST_STEP_NOT_DONE,
  FIRST_STEP_NOT_FOUND,
  FIRST_STEPS_NO_PLAYER,
  FirstStepsService,
} from './first-steps.service.js';

const stepId = new ParseIntPipe({
  exceptionFactory: () => new BadRequestException(FIRST_STEP_NOT_FOUND),
});

@ApiTags('Primeiros passos')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me/first-steps')
export class FirstStepsController {
  constructor(private readonly firstSteps: FirstStepsService) {}

  @Get()
  @ApiOperation({
    summary: 'Ver os Primeiros passos',
    description:
      'As metas de `first_steps`, em ordem, com o progresso e o presente ' +
      '(hub-tour/03). A lista começa quando o Domador tem o Marco ' +
      '`tutorial_concluido`: cada passo conta só o que veio depois dali ' +
      '(o time de batalha conta o de agora). Antes do Marco, vem vazia.',
  })
  @ApiOkResponse({ type: FirstStepsResponseDto })
  @ApiConflictResponse({
    description: `Sem Domador: "${FIRST_STEPS_NO_PLAYER}"`,
  })
  async list(@CurrentUser() userId: string): Promise<FirstStepsResponseDto> {
    return { steps: await this.firstSteps.list(userId) };
  }

  @Post(':id/claim')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Pegar o presente de um Primeiro passo',
    description:
      'Entrega as moedas, as Pérolas e o item do passo cumprido, uma vez só, ' +
      'e devolve o passo e os saldos depois do presente.',
  })
  @ApiOkResponse({ type: FirstStepClaimResponseDto })
  @ApiBadRequestResponse({
    description: `\`id\` que não é inteiro: "${FIRST_STEP_NOT_FOUND}"`,
  })
  @ApiNotFoundResponse({
    description: `O passo não existe, ou a lista não começou: "${FIRST_STEP_NOT_FOUND}"`,
  })
  @ApiConflictResponse({
    description:
      `Antes da meta: "${FIRST_STEP_NOT_DONE}"; já pego: ` +
      `"${FIRST_STEP_CLAIMED}"; sem Domador: "${FIRST_STEPS_NO_PLAYER}"`,
  })
  async claim(
    @CurrentUser() userId: string,
    @Param('id', stepId) id: number,
  ): Promise<FirstStepClaimResponseDto> {
    return this.firstSteps.claim(userId, id);
  }
}
