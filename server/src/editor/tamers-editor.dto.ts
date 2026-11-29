import { ApiProperty } from '@nestjs/swagger';
import { IsArray, IsBoolean, IsInt } from 'class-validator';

export class TamerCreatureDto {
  @ApiProperty({ description: 'Id da espécie (`species`).', example: 1 })
  species_id: number;

  @ApiProperty({ description: 'O nível, de 1 a 100.', example: 12 })
  level: number;
}

export class TamerBodyDto {
  @ApiProperty({ description: 'A ilha do Domador (`islands`).', example: 1199 })
  @IsInt({ message: '`island_id` deve ser um número inteiro.' })
  island_id: number;

  @ApiProperty({ description: 'O formato da luta: 1, 2 ou 3.', example: 1 })
  @IsInt({ message: '`size` deve ser um número inteiro.' })
  size: number;

  @ApiProperty({
    description: 'Conta para abrir a ilha seguinte do Arquipélago.',
    example: true,
  })
  @IsBoolean({ message: '`counts_for_unlock` deve ser verdadeiro ou falso.' })
  counts_for_unlock: boolean;

  @ApiProperty({
    description: 'A equipe na ordem da luta, de 1 a 6.',
    type: [TamerCreatureDto],
  })
  @IsArray({ message: '`creatures` deve ser uma lista.' })
  creatures: TamerCreatureDto[];
}

export class TamerDto {
  @ApiProperty({ description: 'Id do Domador (`tamers`).', example: 3 })
  id: number;

  @ApiProperty({ description: 'Id do NPC (`npcs`).', example: 6 })
  npc_id: number;

  @ApiProperty({ example: 1199 })
  island_id: number;

  @ApiProperty({ example: 'Liora' })
  island_name: string;

  @ApiProperty({ example: 1 })
  size: number;

  @ApiProperty({ example: true })
  counts_for_unlock: boolean;

  @ApiProperty({
    description: 'O nome da Arena de que ele é Mestre, ou nulo.',
    type: String,
    nullable: true,
    example: null,
  })
  arena_name: string | null;

  @ApiProperty({
    description: 'O nome da Liga de que ele é um dos 5, ou nulo.',
    type: String,
    nullable: true,
    example: null,
  })
  league_name: string | null;

  @ApiProperty({ description: 'Quantos jogadores já o venceram.', example: 0 })
  winners: number;

  @ApiProperty({ type: [TamerCreatureDto] })
  creatures: TamerCreatureDto[];
}

export class TamerReadDto {
  @ApiProperty({ type: TamerDto, nullable: true })
  tamer: TamerDto | null;
}

export class IslandTamerRowDto {
  @ApiProperty({ example: 6 })
  npc_id: number;

  @ApiProperty({ example: 3 })
  tamer_id: number;
}

export class IslandTamersDto {
  @ApiProperty({ type: [IslandTamerRowDto] })
  tamers: IslandTamerRowDto[];
}

export class TamerDeleteDto {
  @ApiProperty({ example: 6 })
  npc_id: number;
}
