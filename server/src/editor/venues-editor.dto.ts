import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsIn, IsInt, IsObject, IsOptional } from 'class-validator';

export const VENUE_KINDS = ['none', 'arena', 'league'] as const;
export type VenueKind = (typeof VENUE_KINDS)[number];

export class VenueMarkDto {
  @ApiProperty({
    description: 'A marca no chão (`ground_effects`).',
    example: 1,
  })
  ground_effect_id: number;

  @ApiProperty({ description: 'Quantas casas, de 1 a 12.', example: 4 })
  count: number;
}

export class ArenaFormDto {
  @ApiProperty({ description: 'De 1 a 40 letras.', example: 'Arena da Brasa' })
  name: string;

  @ApiProperty({
    description: 'A ordem na ilha, a partir de 1, única.',
    example: 1,
  })
  position: number;

  @ApiProperty({
    description: 'O símbolo, `assets/ui/badges/<slug>.png` do jogo.',
    example: 'fire',
  })
  badge_slug: string;

  @ApiProperty({
    description: 'A cor da insígnia, `#RRGGBB`.',
    example: '#E8553A',
  })
  badge_color: string;

  @ApiProperty({
    description: 'O nível máximo da regra da casa, de 1 a 100; nulo é sem.',
    type: Number,
    nullable: true,
    example: null,
  })
  level_cap: number | null;

  @ApiProperty({ type: [VenueMarkDto] })
  marks: VenueMarkDto[];

  @ApiProperty({ description: 'O NPC da sala que é o Mestre.', example: 7 })
  boss_npc_id: number;
}

export class LeagueFormDto {
  @ApiProperty({ example: 'Liga de Auralis' })
  name: string;

  @ApiProperty({ description: 'Insígnias pedidas para entrar.', example: 12 })
  required_badges: number;

  @ApiProperty({
    description:
      'Os 5 NPCs da sala: os Guardiões 1 a 4 e o Campeão, nessa ordem.',
    type: [Number],
    example: [11, 12, 13, 14, 15],
  })
  members: number[];
}

export class VenueBodyDto {
  @ApiProperty({ enum: VENUE_KINDS, example: 'arena' })
  @IsIn(VENUE_KINDS, { message: '`kind` deve ser none, arena ou league.' })
  kind: VenueKind;

  @ApiProperty({ type: ArenaFormDto, required: false })
  @IsOptional()
  @IsObject({ message: '`arena` deve ser um objeto.' })
  arena?: ArenaFormDto;

  @ApiProperty({ type: LeagueFormDto, required: false })
  @IsOptional()
  @IsObject({ message: '`league` deve ser um objeto.' })
  league?: LeagueFormDto;

  @ApiProperty({
    description: 'Uma das `orphans`: a Arena sem prédio passa para esta sala.',
    required: false,
    example: 3,
  })
  @IsOptional()
  @IsInt({ message: '`move_arena_id` deve ser um número inteiro.' })
  move_arena_id?: number;

  @ApiProperty({
    description:
      'Verdadeiro para apagar insígnias, o Hall da Fama ou tentativas.',
    required: false,
    example: false,
  })
  @IsOptional()
  @IsBoolean({ message: '`confirm_loss` deve ser verdadeiro ou falso.' })
  confirm_loss?: boolean;
}

export class ArenaVenueDto extends ArenaFormDto {
  @ApiProperty({ example: 3 })
  id: number;

  @ApiProperty({ description: 'Quantos jogadores têm a insígnia.', example: 0 })
  winners: number;
}

export class LeagueVenueDto extends LeagueFormDto {
  @ApiProperty({ example: 1 })
  id: number;

  @ApiProperty({ description: 'As linhas do Hall da Fama.', example: 0 })
  winners: number;

  @ApiProperty({ description: 'As tentativas em andamento.', example: 0 })
  runs: number;
}

export class VenueNameDto {
  @ApiProperty({ example: 'Liga de Auralis' })
  name: string;
}

export class VenuePositionDto {
  @ApiProperty({ example: 3 })
  id: number;

  @ApiProperty({ example: 1 })
  position: number;

  @ApiProperty({ example: 'Arena da Brasa' })
  name: string;
}

export class OtherArenaDto {
  @ApiProperty({ example: 'Arena da Brasa' })
  name: string;

  @ApiProperty({ example: 'Liora' })
  island_name: string;
}

export class VenueNpcTamerDto {
  @ApiProperty({ example: 1199 })
  island_id: number;

  @ApiProperty({ example: 'Liora' })
  island_name: string;

  @ApiProperty({ description: 'Quantos Ecobeasts tem a equipe.', example: 3 })
  creatures: number;
}

export class VenueNpcDto {
  @ApiProperty({ example: 7 })
  npc_id: number;

  @ApiProperty({ example: 'Mestre Brasa' })
  name: string;

  @ApiProperty({ type: VenueNpcTamerDto, nullable: true })
  tamer: VenueNpcTamerDto | null;
}

export class VenueDto {
  @ApiProperty({ enum: VENUE_KINDS, example: 'arena' })
  kind: VenueKind;

  @ApiProperty({ type: ArenaVenueDto, nullable: true })
  arena: ArenaVenueDto | null;

  @ApiProperty({ type: LeagueVenueDto, nullable: true })
  league: LeagueVenueDto | null;

  @ApiProperty({
    description: 'A Liga de outra sala, se existir: só pode haver uma.',
    type: VenueNameDto,
    nullable: true,
  })
  other_league: VenueNameDto | null;

  @ApiProperty({
    description:
      'A Arena de outra ilha nesta sala, se existir: esta ilha não a marca.',
    type: OtherArenaDto,
    nullable: true,
  })
  other_arena: OtherArenaDto | null;

  @ApiProperty({
    description: 'As ordens das outras Arenas da ilha.',
    type: [VenuePositionDto],
  })
  positions: VenuePositionDto[];

  @ApiProperty({
    description: 'As Arenas da ilha cuja sala nenhum prédio dela abre mais.',
    type: [ArenaVenueDto],
  })
  orphans: ArenaVenueDto[];

  @ApiProperty({ description: 'Os NPCs postos na sala.', type: [VenueNpcDto] })
  npcs: VenueNpcDto[];
}
