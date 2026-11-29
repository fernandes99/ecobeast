import { ApiProperty } from '@nestjs/swagger';

export class BadgeArenaDto {
  @ApiProperty({ description: 'Id da Arena (`arenas`).', example: 1 })
  id: number;

  @ApiProperty({
    description: 'O nome, nulo numa ilha que o Domador ainda não abriu.',
    type: String,
    nullable: true,
    example: 'Arena da Brasa',
  })
  name: string | null;

  @ApiProperty({
    description: 'A ilha da Arena, nula quando ela ainda está fechada.',
    type: String,
    nullable: true,
    example: 'Liora',
  })
  island_name: string | null;

  @ApiProperty({
    description: 'O símbolo, `res://assets/ui/badges/<slug>.png`.',
    example: 'fire',
  })
  badge_slug: string;

  @ApiProperty({ example: '#E5534B' })
  badge_color: string;

  @ApiProperty({ description: 'O Domador já tem esta insígnia.' })
  won: boolean;

  @ApiProperty({
    description:
      'A avaliação com a equipe de agora, nas que faltam de ilha aberta; nula nas outras.',
    type: () => RatingDto,
    nullable: true,
  })
  rating: RatingDto | null;
}

export class BadgeMilestoneDto {
  @ApiProperty({ example: 3 })
  badges: number;

  @ApiProperty({ example: 500 })
  coins: number;

  @ApiProperty({ type: Number, nullable: true, example: 2 })
  item_id: number | null;

  @ApiProperty({ type: Number, nullable: true, example: 3 })
  item_quantity: number | null;

  @ApiProperty({ description: 'O Domador já recebeu.' })
  granted: boolean;
}

export class BadgesDto {
  @ApiProperty({ description: 'Quantas insígnias o Domador tem.', example: 3 })
  badges: number;

  @ApiProperty({
    description: 'Quantas insígnias abrem a Liga.',
    example: 12,
  })
  league_badges: number;

  @ApiProperty({
    description: 'As casas "???" das Arenas secretas, mostradas no fim.',
    example: 3,
  })
  secret_slots: number;

  @ApiProperty({
    description:
      'As Arenas das ilhas do Arquipélago, pela ordem das ilhas e pela posição na ilha.',
    type: [BadgeArenaDto],
  })
  arenas: BadgeArenaDto[];

  @ApiProperty({
    description:
      'Os marcos por número de insígnias, em ordem (arenas-league/03).',
    type: [BadgeMilestoneDto],
  })
  milestones: BadgeMilestoneDto[];

  @ApiProperty({
    description: 'A Liga, nula enquanto o dono não a criou (arenas-league/05).',
    type: () => LeagueDto,
    nullable: true,
  })
  league: LeagueDto | null;
}

export class RatingDto {
  @ApiProperty({
    description: 'A faixa (`difficulty_bands.slug`).',
    example: 'challenging',
  })
  slug: string;

  @ApiProperty({ example: 'Desafiadora' })
  name: string;

  @ApiProperty({ example: '#F2B33D' })
  color: string;
}

export class GateMarkDto {
  @ApiProperty({ description: 'A marca (`ground_effects`).', example: 3 })
  ground_effect_id: number;

  @ApiProperty({ example: 4 })
  count: number;
}

export class GateBlockerDto {
  @ApiProperty({ description: 'O `uid` do Ecobeast.', example: 'a1b2c3' })
  creature_id: string;

  @ApiProperty({ example: 1 })
  species_id: number;

  @ApiProperty({ example: 32 })
  level: number;
}

export class LeagueMemberDto {
  @ApiProperty({
    description: '1 a 4 são os Guardiões, 5 é o Campeão.',
    example: 1,
  })
  position: number;

  @ApiProperty({ description: 'O NPC do catálogo (`npcs`).', example: 21 })
  npc_id: number;

  @ApiProperty({ example: 'Dara' })
  name: string;
}

export class LeagueRunDto {
  @ApiProperty({ example: 2 })
  next_position: number;
}

export class LeagueWinTeamDto {
  @ApiProperty({ example: 1 })
  species_id: number;

  @ApiProperty({ example: 55 })
  level: number;
}

export class LeagueWinDto {
  @ApiProperty({ example: '2026-11-28T12:00:00.000Z' })
  won_at: string;

  @ApiProperty({ type: [LeagueWinTeamDto] })
  team: LeagueWinTeamDto[];
}

export class LeagueDto {
  @ApiProperty({ example: 'Liga Auralis' })
  name: string;

  @ApiProperty({ example: 7 })
  badges: number;

  @ApiProperty({ example: 12 })
  required_badges: number;

  @ApiProperty({ description: 'Faltam insígnias.' })
  locked: boolean;

  @ApiProperty({ description: 'A Liga tem os 5 membros.' })
  ready: boolean;

  @ApiProperty({ type: [LeagueMemberDto] })
  members: LeagueMemberDto[];

  @ApiProperty({ type: LeagueRunDto, nullable: true })
  run: LeagueRunDto | null;

  @ApiProperty({
    description: 'A avaliação contra o Campeão.',
    type: () => RatingDto,
    nullable: true,
  })
  rating: RatingDto | null;

  @ApiProperty({ description: 'Venceu o Campeão pelo menos uma vez.' })
  champion: boolean;

  @ApiProperty({
    description: 'O Hall da Fama, a mais recente primeiro.',
    type: [LeagueWinDto],
  })
  wins: LeagueWinDto[];
}

export class GateDto {
  @ApiProperty({
    description: 'O que a sala é: Arena, Liga ou nula numa sala comum.',
    enum: ['arena', 'league'],
    nullable: true,
    type: String,
    example: 'arena',
  })
  kind: 'arena' | 'league' | null;

  @ApiProperty({ required: false, example: 'Arena da Brasa' })
  name?: string;

  @ApiProperty({ required: false, example: 'fire' })
  badge_slug?: string;

  @ApiProperty({ required: false, example: '#E5534B' })
  badge_color?: string;

  @ApiProperty({
    required: false,
    description: 'O formato da luta do Mestre.',
    example: 2,
  })
  size?: number;

  @ApiProperty({ required: false, type: Number, nullable: true, example: 30 })
  level_cap?: number | null;

  @ApiProperty({ required: false, type: [GateMarkDto] })
  marks?: GateMarkDto[];

  @ApiProperty({
    required: false,
    description: 'Uma Arena de antes na ilha ainda falta.',
  })
  locked?: boolean;

  @ApiProperty({ required: false })
  won?: boolean;

  @ApiProperty({ required: false, type: RatingDto, nullable: true })
  rating?: RatingDto | null;

  @ApiProperty({
    required: false,
    description: 'Os Ecobeasts da equipe acima do nível máximo.',
    type: [GateBlockerDto],
  })
  blockers?: GateBlockerDto[];

  @ApiProperty({ required: false, example: 12 })
  required_badges?: number;

  @ApiProperty({ required: false, example: 7 })
  badges?: number;

  @ApiProperty({ required: false })
  ready?: boolean;

  @ApiProperty({ required: false, type: [LeagueMemberDto] })
  members?: LeagueMemberDto[];

  @ApiProperty({ required: false, type: LeagueRunDto, nullable: true })
  run?: LeagueRunDto | null;

  @ApiProperty({ required: false })
  champion?: boolean;

  @ApiProperty({ required: false, type: [LeagueWinDto] })
  wins?: LeagueWinDto[];
}
