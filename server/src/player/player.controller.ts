import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  NotFoundException,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Put,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiConflictResponse,
  ApiCreatedResponse,
  ApiNoContentResponse,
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
  AddCoinsBodyDto,
  AddPearlsBodyDto,
  AppearanceDto,
  SetEnergyBodyDto,
  INVALID_COINS,
  ChooseStarterBodyDto,
  CreatePlayerBodyDto,
  MaybePlayerResponseDto,
  PlayerResponseDto,
  SetNameBodyDto,
  SetNicknameBodyDto,
} from './player.dto.js';
import { CREATURE_NOT_FOUND, PlayerService } from './player.service.js';
import {
  ENERGY_FULL,
  INVALID_ENERGY,
} from '../energy/energy.service.js';
import { NOT_ENOUGH_PEARLS } from '../pearls/pearls.js';

@ApiTags('Jogador')
@ApiBearerAuth()
@ApiUnauthorizedResponse({
  description: 'Sem sessão, ou sessão inválida ou vencida.',
})
@ApiTooManyRequestsResponse({
  description: 'Limite de chamadas por minuto excedido.',
})
@UseGuards(AuthGuard)
@Controller('me')
export class PlayerController {
  constructor(private readonly players: PlayerService) {}

  @Get()
  @ApiOperation({
    summary: 'Ler o jogador',
    description:
      'O Domador desta conta, com a equipe e os stats calculados pelo servidor. ' +
      '`player` é nulo se a conta ainda não tem Domador.',
  })
  @ApiOkResponse({ type: MaybePlayerResponseDto })
  async read(@CurrentUser() userId: string): Promise<MaybePlayerResponseDto> {
    return { player: await this.players.get(userId) };
  }

  @Post()
  @ApiOperation({
    summary: 'Criar o Domador',
    description:
      'Cria o Domador desta conta, no nível 1, com 1000 moedas e sem equipe. ' +
      'Sem `name` (ou sem corpo), ele nasce sem nome (`""`): a introdução de Liora ' +
      'dá o nome pelo `PUT /v1/me/name`.',
  })
  @ApiCreatedResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: 'Nome inválido: "Use de 2 a 16 letras, números ou espaços."',
  })
  @ApiConflictResponse({
    description: 'A conta já tem Domador: "Você já tem um Domador."',
  })
  async create(
    @CurrentUser() userId: string,
    @Body() body: CreatePlayerBodyDto,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.create(userId, body?.name) };
  }

  @Put('name')
  @ApiOperation({
    summary: 'Dar o nome ao Domador',
    description:
      'Dá o nome ao Domador que nasceu sem nome. Só vale uma vez: renomear não existe.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: 'Nome inválido: "Use de 2 a 16 letras, números ou espaços."',
  })
  @ApiConflictResponse({
    description:
      'Sem Domador: "Crie seu Domador primeiro." Com nome: "Seu Domador já tem nome."',
  })
  async setName(
    @CurrentUser() userId: string,
    @Body() body: SetNameBodyDto,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.setName(userId, body.name) };
  }

  @Post('starter')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Escolher o Ecobeast inicial',
    description:
      'O servidor gera a criatura no nível 5 (Genes, Temperamento, Traço e gênero ' +
      'sorteados) e a põe no slot 1 da equipe. Só pode ser feito uma vez.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description:
      'A espécie não está entre os iniciais: "Esse Ecobeast não pode ser escolhido."',
  })
  @ApiConflictResponse({
    description:
      'Sem Domador: "Crie seu Domador primeiro." Já escolheu: "Você já escolheu seu Ecobeast."',
  })
  async chooseStarter(
    @CurrentUser() userId: string,
    @Body() body: ChooseStarterBodyDto,
  ): Promise<PlayerResponseDto> {
    return {
      player: await this.players.chooseStarter(userId, body.species_id),
    };
  }

  @Post('heal')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Curar a equipe',
    description:
      'O Refúgio: devolve HP e PP ao máximo e tira os status de toda a equipe, ' +
      'de graça. Descarta a batalha aberta, sem gravar nada dela. Com a equipe ' +
      'já curada, responde sem mudar nada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiConflictResponse({
    description: 'Sem Domador ou sem equipe: "Crie seu Domador primeiro."',
  })
  async heal(@CurrentUser() userId: string): Promise<PlayerResponseDto> {
    return { player: await this.players.heal(userId) };
  }

  @Post('debug/xp')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Depuração: quase subir de nível',
    description:
      'Deixa cada Ecobeast da equipe abaixo do nível 100 a 1 XP do próximo nível, ' +
      'para a próxima vitória subir. A rota só existe com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  @ApiConflictResponse({
    description: 'Sem Domador ou sem equipe: "Crie seu Domador primeiro."',
  })
  async almostLevelUp(
    @CurrentUser() userId: string,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.almostLevelUp(userId) };
  }

  @Post('debug/coins')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Depuração: pôr moedas na conta',
    description:
      'Soma `amount` às moedas do Domador, sem contar nas moedas ganhas do Perfil ' +
      '(debug-panels/02). A rota só existe com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: `Fora de 1 a 1.000.000: "${INVALID_COINS}"`,
  })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  @ApiConflictResponse({
    description: 'Sem Domador: "Crie seu Domador primeiro."',
  })
  async addCoins(
    @CurrentUser() userId: string,
    @Body() body: AddCoinsBodyDto,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.addCoins(userId, body.amount) };
  }

  @Post('debug/pearls')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Depuração: pôr Pérolas na conta',
    description:
      'Soma `amount` às Pérolas do Domador, com a linha `debug` no histórico ' +
      '(premium-currency/01). A rota só existe com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: `Fora de 1 a 100.000: "${INVALID_COINS}"`,
  })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  @ApiConflictResponse({
    description: 'Sem Domador: "Crie seu Domador primeiro."',
  })
  async addPearls(
    @CurrentUser() userId: string,
    @Body() body: AddPearlsBodyDto,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.addPearls(userId, body.amount) };
  }

  @Post('debug/energy')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Depuração: gravar a energia',
    description:
      'Grava `energy` como o saldo de energia, contando o tempo a partir de agora, ' +
      'sem mexer nos contadores (energy/01). A rota só existe com `ENABLE_TEST_BATTLE` ligada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description: `Fora de 0 ao teto do catálogo: "${INVALID_ENERGY}"`,
  })
  @ApiNotFoundResponse({ description: '`ENABLE_TEST_BATTLE` desligada.' })
  @ApiConflictResponse({
    description: 'Sem Domador: "Crie seu Domador primeiro."',
  })
  async setEnergy(
    @CurrentUser() userId: string,
    @Body() body: SetEnergyBodyDto,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.setEnergy(userId, body.energy) };
  }

  @Post('energy/refill')
  @HttpCode(200)
  @ApiOperation({
    summary: 'Recarregar a energia com Pérolas',
    description:
      'Troca `energy_rules.refill_pearl_price` Pérolas por `refill_energy` de ' +
      'energia, que pode passar do máximo até `energy_cap` (energy/03). Grava a ' +
      'linha `energy` no histórico das Pérolas e soma o contador `energy_bought`.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiConflictResponse({
    description:
      `Pérolas a menos: "${NOT_ENOUGH_PEARLS}"; a recarga passaria do teto: ` +
      `"${ENERGY_FULL}"; sem Domador: "Crie seu Domador primeiro."`,
  })
  async refillEnergy(
    @CurrentUser() userId: string,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.refillEnergy(userId) };
  }

  @Put('appearance')
  @ApiOperation({
    summary: 'Trocar a aparência do Domador',
    description:
      'Troca a aparência inteira: o corpo, a pele e as peças vestidas, uma por lugar, ' +
      'cada uma com a paleta do tipo do lugar. Toda peça do catálogo está liberada.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description:
      'Aparência inválida, com a mensagem do primeiro erro: "Esse corpo não existe.", ' +
      '"Essa cor de pele não existe.", "A peça 9 não existe.", ' +
      '"A peça Saia não serve no corpo Masculino.", "Duas peças no mesmo lugar: Cabelo.", ' +
      '"Escolha um Rosto.", "Escolha uma cor para Cabelo." ou "A cor 30 não serve para Cabelo."',
  })
  @ApiConflictResponse({
    description: 'Sem Domador: "Crie seu Domador primeiro."',
  })
  async setAppearance(
    @CurrentUser() userId: string,
    @Body() body: AppearanceDto,
  ): Promise<PlayerResponseDto> {
    return { player: await this.players.setAppearance(userId, body) };
  }

  @Patch('creatures/:uid')
  @ApiOperation({
    summary: 'Dar apelido a um Ecobeast',
    description:
      'Grava o apelido de uma criatura deste Domador, da equipe ou do Santuário. Vazio remove o apelido.',
  })
  @ApiOkResponse({ type: PlayerResponseDto })
  @ApiBadRequestResponse({
    description:
      'Apelido inválido: "Use de 2 a 16 letras, números ou espaços."',
  })
  @ApiNotFoundResponse({
    description: `Criatura inexistente ou de outro Domador: "${CREATURE_NOT_FOUND}"`,
  })
  async setNickname(
    @CurrentUser() userId: string,
    // Um uid malformado é só uma criatura que não existe; sem o pipe, viraria erro do banco.
    @Param(
      'uid',
      new ParseUUIDPipe({
        exceptionFactory: () => new NotFoundException(CREATURE_NOT_FOUND),
      }),
    )
    uid: string,
    @Body() body: SetNicknameBodyDto,
  ): Promise<PlayerResponseDto> {
    return {
      player: await this.players.setNickname(userId, uid, body.nickname),
    };
  }

  @Delete()
  @HttpCode(204)
  @ApiOperation({
    summary: 'Apagar o progresso',
    description:
      'Apaga o Domador e tudo que é dele. A conta continua; responde `204` mesmo sem Domador.',
  })
  @ApiNoContentResponse({ description: 'Progresso apagado.' })
  async remove(@CurrentUser() userId: string): Promise<void> {
    await this.players.remove(userId);
  }
}
