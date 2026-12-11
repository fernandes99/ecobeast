import { INVALID_ENERGY } from '../energy/energy.service.js';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsInt,
  IsOptional,
  IsString,
  Max,
  Min,
  ValidateNested,
} from 'class-validator';
import type { StatBlock } from '../domain/rules/types.js';

export const INVALID_NAME = 'Use de 2 a 16 letras, números ou espaços.';

export const NAME_TAKEN = 'Seu Domador já tem nome.';

export class CreatePlayerBodyDto {
  @ApiPropertyOptional({
    description:
      'Nome do Domador. Espaços nas pontas saem e espaços repetidos viram um; depois, de 2 a 16 letras, números ou espaços. ' +
      'Sem o campo, o Domador nasce sem nome (`""`), e a introdução dá o nome depois (`PUT /v1/me/name`).',
    example: 'Ana Maria',
  })
  @IsOptional()
  @IsString({ message: INVALID_NAME })
  name?: string;
}

export class SetNameBodyDto {
  @ApiProperty({
    description:
      'Nome do Domador, com a mesma regra da criação: de 2 a 16 letras, números ou espaços.',
    example: 'Ana Maria',
  })
  @IsString({ message: INVALID_NAME })
  name: string;
}

export class ChooseStarterBodyDto {
  @ApiProperty({ description: 'Id da espécie inicial.', example: 1 })
  @IsInt({ message: '`species_id` deve ser um número inteiro.' })
  species_id: number;
}

export class SetNicknameBodyDto {
  @ApiProperty({
    description:
      'Apelido do Ecobeast, com as regras do nome do Domador. Vazio remove o apelido.',
    example: 'Chama Viva',
  })
  @IsString({ message: INVALID_NAME })
  nickname: string;
}

export const INVALID_COINS = 'Quantidade inválida.';
export const MAX_DEBUG_COINS = 1_000_000;

export class AddCoinsBodyDto {
  @ApiProperty({
    description: `Moedas somadas, de 1 a ${MAX_DEBUG_COINS}.`,
    example: 1000,
  })
  @IsInt({ message: INVALID_COINS })
  @Min(1, { message: INVALID_COINS })
  @Max(MAX_DEBUG_COINS, { message: INVALID_COINS })
  amount: number;
}

export const MAX_DEBUG_PEARLS = 100_000;

export class AddPearlsBodyDto {
  @ApiProperty({
    description: `Pérolas somadas, de 1 a ${MAX_DEBUG_PEARLS}.`,
    example: 100,
  })
  @IsInt({ message: INVALID_COINS })
  @Min(1, { message: INVALID_COINS })
  @Max(MAX_DEBUG_PEARLS, { message: INVALID_COINS })
  amount: number;
}

export const MAX_DEBUG_ENERGY = 999;

export class SetEnergyBodyDto {
  @ApiProperty({
    description:
      'O saldo de energia gravado, de 0 ao teto do catálogo (`energy_rules.energy_cap`).',
    example: 0,
  })
  @IsInt({ message: INVALID_ENERGY })
  @Min(0, { message: INVALID_ENERGY })
  @Max(MAX_DEBUG_ENERGY, { message: INVALID_ENERGY })
  energy: number;
}

const integer = (field: string) => ({
  message: `\`${field}\` deve ser um número inteiro.`,
});

export class AppearancePartDto {
  @ApiProperty({ description: 'Id da peça (`appearance_parts`).', example: 4 })
  @IsInt(integer('part_id'))
  part_id: number;

  @ApiProperty({
    description:
      'Id da paleta (`palettes`) do tipo do lugar da peça. Nulo no lugar de cor fixa.',
    type: 'integer',
    nullable: true,
    example: 2,
  })
  @IsOptional()
  @IsInt(integer('palette_id'))
  palette_id: number | null;
}

export class AppearanceDto {
  @ApiProperty({ description: 'Id do corpo (`body_types`).', example: 1 })
  @IsInt(integer('body_type_id'))
  body_type_id: number;

  @ApiProperty({
    description: 'Id da paleta de pele (`palettes` de `kind` `skin`).',
    example: 1,
  })
  @IsInt(integer('skin_palette_id'))
  skin_palette_id: number;

  @ApiProperty({
    description:
      'As peças vestidas, uma por lugar. Na resposta, na ordem de desenho (o `layer` do lugar).',
    type: () => [AppearancePartDto],
  })
  @IsArray({ message: '`parts` deve ser uma lista.' })
  @ArrayMaxSize(20, { message: '`parts` pode ter até 20 peças.' })
  @ValidateNested({ each: true })
  @Type(() => AppearancePartDto)
  parts: AppearancePartDto[];
}

export const STAT_BLOCK = {
  type: 'object',
  properties: {
    hp: { type: 'integer' },
    atk: { type: 'integer' },
    def: { type: 'integer' },
    sp_atk: { type: 'integer' },
    sp_def: { type: 'integer' },
    spd: { type: 'integer' },
  },
} as const;

export class GeneRankDto {
  @ApiProperty({
    enum: ['common', 'uncommon', 'rare', 'epic', 'exceptional'],
    example: 'rare',
  })
  slug: string;

  @ApiProperty({ example: 'Raro' })
  name: string;
}

export class SkillSlotDto {
  @ApiProperty({ example: 1 })
  skill_id: number;

  @ApiProperty({ description: 'PP restante.', example: 35 })
  current_pp: number;
}

export class CreatureDto {
  @ApiProperty({ example: '0b5c2f4e-8d1a-4c3b-9e7f-1a2b3c4d5e6f' })
  uid: string;

  @ApiProperty({ example: 1 })
  species_id: number;

  @ApiProperty({ description: 'Vazio se não tem apelido.', example: '' })
  nickname: string;

  @ApiProperty({ example: 5 })
  level: number;

  @ApiProperty({ description: 'XP total acumulado.', example: 125 })
  current_xp: number;

  @ApiProperty({
    description: 'XP total para chegar ao nível atual.',
    example: 125,
  })
  level_xp: number;

  @ApiProperty({
    description: 'XP total para chegar ao próximo nível. Nulo no nível máximo.',
    type: 'integer',
    nullable: true,
    example: 216,
  })
  next_level_xp: number | null;

  @ApiProperty({ example: 19 })
  current_hp: number;

  @ApiProperty({
    ...STAT_BLOCK,
    description: 'Calculado pelo servidor a cada resposta.',
    example: { hp: 19, atk: 10, def: 9, sp_atk: 11, sp_def: 9, spd: 11 },
  })
  stats: StatBlock;

  @ApiProperty({
    ...STAT_BLOCK,
    description: 'De 0 a 31 por stat.',
    example: { hp: 12, atk: 30, def: 4, sp_atk: 19, sp_def: 27, spd: 8 },
  })
  genes: StatBlock;

  @ApiProperty({
    description: 'A pontuação dos Genes: a soma dos 6, de 0 a 186.',
    example: 133,
  })
  genes_total: number;

  @ApiProperty({
    description: 'A raridade da pontuação dos Genes.',
    type: () => GeneRankDto,
  })
  genes_rank: GeneRankDto;

  @ApiProperty({
    ...STAT_BLOCK,
    description: 'Pontos de Treino, de 0 a 252 por stat.',
    example: { hp: 0, atk: 0, def: 0, sp_atk: 0, sp_def: 0, spd: 0 },
  })
  training_points: StatBlock;

  @ApiProperty({ example: 3 })
  temperament_id: number;

  @ApiProperty({ example: 1 })
  trait_id: number;

  @ApiProperty({ enum: ['male', 'female', 'none'], example: 'male' })
  gender: string;

  @ApiProperty({ example: false })
  is_prismatic: boolean;

  @ApiProperty({ description: 'De 0 a 255.', example: 70 })
  bond: number;

  @ApiProperty({
    description: 'De 1 a 4 Técnicas, na ordem dos slots.',
    type: () => [SkillSlotDto],
  })
  skills: SkillSlotDto[];

  @ApiProperty({ type: 'integer', nullable: true, example: null })
  status_condition_id: number | null;

  @ApiProperty({ type: 'integer', nullable: true, example: null })
  held_item_id: number | null;

  @ApiProperty({ example: '5b1d2c9e-1111-4222-8333-444455556666' })
  original_player_id: string;

  @ApiProperty({
    description: 'ISO 8601 em UTC.',
    example: '2026-10-30T12:01:00.000Z',
  })
  caught_at: string;

  @ApiProperty({
    description: 'O inicial não tem zona.',
    type: 'integer',
    nullable: true,
    example: null,
  })
  caught_zone_id: number | null;
}

export class InventorySlotDto {
  @ApiProperty({ example: 4 })
  item_id: number;

  @ApiProperty({ description: 'Sempre 1 ou mais.', example: 2 })
  quantity: number;
}

export class TamerEffectDto {
  @ApiProperty({ description: 'O id em `tamer_effects`.', example: 1 })
  tamer_effect_id: number;

  @ApiProperty({
    description: 'O multiplicador (XP, moedas, passo) ou os hexágonos de luz.',
    example: 2,
  })
  value: number;

  @ApiProperty({
    description: 'Quando o efeito acaba (ISO 8601).',
    example: '2027-03-28T12:30:00.000Z',
  })
  ends_at: string;
}

export class PlayerDto {
  @ApiProperty({
    description: 'O id do usuário no login.',
    example: '5b1d2c9e-1111-4222-8333-444455556666',
  })
  id: string;

  @ApiProperty({ example: 'Ana Maria' })
  name: string;

  @ApiProperty({ description: 'O nível do Domador.', example: 1 })
  level: number;

  @ApiProperty({ description: 'O XP total do Domador.', example: 0 })
  xp: number;

  @ApiProperty({
    description: 'O XP total do começo do nível atual do Domador.',
    example: 0,
  })
  level_xp: number;

  @ApiProperty({
    description: 'O XP total do próximo nível do Domador; nulo no máximo.',
    type: 'integer',
    nullable: true,
    example: 41,
  })
  next_level_xp: number | null;

  @ApiProperty({ example: 1000 })
  coins: number;

  @ApiProperty({ description: 'A moeda paga.', example: 0 })
  pearls: number;

  @ApiProperty({
    description:
      'Os efeitos do Domador ligados agora (new-items/06); os vencidos não vêm.',
    type: [TamerEffectDto],
  })
  tamer_effects: TamerEffectDto[];

  @ApiProperty({
    description:
      'A energia agora, com o tempo que passou (energy/01). Pode passar do ' +
      'máximo depois de uma recarga com Pérolas.',
    example: 7,
  })
  energy: number;

  @ApiProperty({
    description:
      'Quando volta o próximo ponto de energia (ISO 8601 em UTC); nulo no máximo ou acima.',
    type: String,
    nullable: true,
    example: '2026-12-11T12:10:00.000Z',
  })
  energy_next_at: string | null;

  @ApiProperty({
    description: 'Quantas insígnias de Arena o Domador tem.',
    example: 3,
  })
  badges: number;

  @ApiProperty({
    description:
      'A luta da vez da tentativa na Liga (1 a 5), ou nulo sem tentativa.',
    example: 3,
    nullable: true,
    type: Number,
  })
  league_run: number | null;

  @ApiProperty({
    description: 'ISO 8601 em UTC.',
    example: '2026-10-30T12:00:00.000Z',
  })
  created_at: string;

  @ApiProperty({
    description: 'A equipe, na ordem dos slots.',
    type: () => [CreatureDto],
  })
  party: CreatureDto[];

  @ApiProperty({
    description: 'A Mochila, em ordem de item.',
    type: () => [InventorySlotDto],
  })
  inventory: InventorySlotDto[];

  @ApiProperty({
    description: 'A aparência do Domador: corpo, pele e peças vestidas.',
    type: () => AppearanceDto,
  })
  appearance: AppearanceDto;

  @ApiProperty({
    description:
      'Os Marcos da história que o Domador ligou, em ordem alfabética. O servidor ' +
      'não sabe o que eles significam: o roteiro mora no jogo.',
    example: ['avo_chega', 'sabe_da_mira'],
  })
  story_marks: string[];
}

export class PlayerResponseDto {
  @ApiProperty({ type: () => PlayerDto })
  player: PlayerDto;
}

export class MaybePlayerResponseDto {
  @ApiProperty({
    description: 'Nulo se esta conta ainda não tem Domador.',
    type: () => PlayerDto,
    nullable: true,
  })
  player: PlayerDto | null;
}
