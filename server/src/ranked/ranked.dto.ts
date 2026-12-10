import { ApiProperty } from '@nestjs/swagger';
import { ArrayMaxSize, ArrayMinSize, IsArray, IsUUID } from 'class-validator';

export const INVALID_TEAM = 'Escolha 3 Ecobeasts seus.';

const EXAMPLE_UID = '0b5c2f4e-8d1a-4c3b-9e7f-1a2b3c4d5e6f';

export class RankedDivisionDto {
  @ApiProperty({
    description: 'A divisão (`ranked_divisions.id`).',
    example: 2,
  })
  division_id: number;

  @ApiProperty({
    description: 'O degrau na divisão: 3 é o III, 2 o II e 1 o I.',
    example: 2,
  })
  step: number;
}

export class RankedDivisionPlaceDto extends RankedDivisionDto {
  @ApiProperty({
    description: 'A Glória em que o degrau começa.',
    example: 400,
  })
  step_min: number;

  @ApiProperty({
    description:
      'A Glória do próximo degrau; nula no último degrau da última divisão.',
    nullable: true,
    type: Number,
    example: 500,
  })
  next_glory: number | null;
}

export class RankedStakeDto {
  @ApiProperty({ description: 'A Glória ganha na vitória.', example: 34 })
  win: number;

  @ApiProperty({
    description: 'A Glória perdida na derrota, já pela divisão.',
    example: 26,
  })
  loss: number;
}

export class RankedTeamSlotDto {
  @ApiProperty({ description: 'O lugar no time, de 1 a 3.', example: 1 })
  slot: number;

  @ApiProperty({ example: EXAMPLE_UID })
  creature_uid: string;

  @ApiProperty({ example: 4 })
  species_id: number;

  @ApiProperty({ example: 31 })
  level: number;
}

export class RankedProfileDto {
  @ApiProperty({
    description: 'A Glória do Domador, de 0 para cima.',
    example: 1240,
  })
  glory: number;

  @ApiProperty({
    description: 'O time de batalha, na ordem dos lugares.',
    type: () => [RankedTeamSlotDto],
  })
  team: RankedTeamSlotDto[];

  @ApiProperty({
    description:
      'A média de nível dos 3, com uma casa; nula com o time incompleto.',
    nullable: true,
    type: Number,
    example: 31,
  })
  team_level_average: number | null;

  @ApiProperty({
    description: 'O time tem os 3, e o Domador aparece na busca dos outros.',
  })
  team_complete: boolean;

  @ApiProperty({
    description:
      'As lutas como defensor que terminaram depois da última vez que o histórico foi aberto.',
    example: 2,
  })
  unseen_defenses: number;

  @ApiProperty({
    description:
      'As lutas competitivas vencidas: os ataques vencidos e as defesas em que o atacante perdeu.',
    example: 42,
  })
  wins: number;

  @ApiProperty({
    description:
      'As defesas vencidas: o atacante perdeu para o time de batalha.',
    example: 18,
  })
  defenses_held: number;

  @ApiProperty({
    description: 'A divisão e o degrau pela Glória.',
    type: () => RankedDivisionPlaceDto,
  })
  division: RankedDivisionPlaceDto;
}

export class RankedProfileResponseDto {
  @ApiProperty({ type: () => RankedProfileDto })
  ranked: RankedProfileDto;
}

export class RankedTeamBodyDto {
  @ApiProperty({
    description: 'Os 3 Ecobeasts do time de batalha, em ordem, sem repetir.',
    example: [EXAMPLE_UID],
  })
  @IsArray({ message: INVALID_TEAM })
  @ArrayMinSize(3, { message: INVALID_TEAM })
  @ArrayMaxSize(3, { message: INVALID_TEAM })
  @IsUUID('all', { each: true, message: INVALID_TEAM })
  creature_uids: string[];
}

export class RankedCreatureDto {
  @ApiProperty({ example: 4 })
  species_id: number;

  @ApiProperty({ example: 31 })
  level: number;
}

export class RankedOpponentDto {
  @ApiProperty({ example: 'Tomás' })
  name: string;

  @ApiProperty({ example: 1262 })
  glory: number;

  @ApiProperty({
    description: 'O adversário é o Domador sombra, gerado pelo servidor.',
  })
  is_shadow: boolean;

  @ApiProperty({ type: () => [RankedCreatureDto] })
  team: RankedCreatureDto[];
}

export class RankedMatchResponseDto {
  @ApiProperty({ example: EXAMPLE_UID })
  match_id: string;

  @ApiProperty({ type: () => RankedOpponentDto })
  opponent: RankedOpponentDto;

  @ApiProperty({
    description: 'O que a luta vale para quem busca.',
    type: () => RankedStakeDto,
  })
  stake: RankedStakeDto;
}

export class RankedResultDto {
  @ApiProperty()
  won: boolean;

  @ApiProperty({
    description: 'A Glória que de fato mudou (negativa na derrota).',
    example: 28,
  })
  glory_delta: number;

  @ApiProperty({ description: 'A Glória depois da luta.', example: 1268 })
  glory: number;

  @ApiProperty({
    description: 'A divisão antes da luta.',
    type: () => RankedDivisionDto,
  })
  division_before: RankedDivisionDto;

  @ApiProperty({
    description: 'A divisão depois da luta.',
    type: () => RankedDivisionDto,
  })
  division: RankedDivisionDto;
}

export class RankedHistoryEntryDto {
  @ApiProperty({ example: EXAMPLE_UID })
  id: string;

  @ApiProperty({ enum: ['attack', 'defense'] })
  side: 'attack' | 'defense';

  @ApiProperty({ example: 'Tomás' })
  opponent_name: string;

  @ApiProperty()
  is_shadow: boolean;

  @ApiProperty({ description: 'Quem pede venceu.' })
  won: boolean;

  @ApiProperty({
    description: 'A Glória de quem pede que mudou nesta luta.',
    example: -14,
  })
  glory_delta: number;

  @ApiProperty({ type: () => [RankedCreatureDto] })
  my_team: RankedCreatureDto[];

  @ApiProperty({ type: () => [RankedCreatureDto] })
  opponent_team: RankedCreatureDto[];

  @ApiProperty({ example: '2026-11-29T12:00:00.000Z' })
  finished_at: string;
}

export class RankedHistoryResponseDto {
  @ApiProperty({ type: () => [RankedHistoryEntryDto] })
  matches: RankedHistoryEntryDto[];
}

export class RankedLeaderboardEntryDto {
  @ApiProperty({
    description: 'A posição; empates dividem a posição.',
    example: 1,
  })
  position: number;

  @ApiProperty({ example: 'Tomás' })
  name: string;

  @ApiProperty({ example: 1612 })
  glory: number;

  @ApiProperty({ example: 5 })
  division_id: number;

  @ApiProperty({ description: '3 é o III, 1 é o I.', example: 1 })
  step: number;

  @ApiProperty({
    description: 'O time de batalha, na ordem dos lugares.',
    type: () => [RankedCreatureDto],
  })
  team: RankedCreatureDto[];

  @ApiProperty({ description: 'A linha é de quem pede.' })
  is_me: boolean;
}

export class RankedAheadDto {
  @ApiProperty({ example: 'Rui' })
  name: string;

  @ApiProperty({ example: 451 })
  glory: number;
}

export class RankedLeaderboardMeDto {
  @ApiProperty({ example: 27 })
  position: number;

  @ApiProperty({ example: 440 })
  glory: number;

  @ApiProperty({ example: 2 })
  division_id: number;

  @ApiProperty({ example: 2 })
  step: number;

  @ApiProperty({
    description: 'Quem está logo à frente; nulo em 1º.',
    nullable: true,
    type: () => RankedAheadDto,
  })
  ahead: RankedAheadDto | null;
}

export class RankedLeaderboardResponseDto {
  @ApiProperty({
    description: 'Os 50 primeiros em Glória, com o time completo.',
    type: () => [RankedLeaderboardEntryDto],
  })
  entries: RankedLeaderboardEntryDto[];

  @ApiProperty({
    description:
      'A posição de quem pede; nula sem perfil ou com o time incompleto.',
    nullable: true,
    type: () => RankedLeaderboardMeDto,
  })
  me: RankedLeaderboardMeDto | null;
}
