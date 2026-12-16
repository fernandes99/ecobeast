import { RankedResultDto } from '../ranked/ranked.dto.js';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { TamerProgressDto } from '../tamer-level/tamer-level.dto.js';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsBoolean,
  IsDefined,
  IsIn,
  IsInt,
  IsOptional,
  Max,
  Min,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import {
  BattleDto,
  CreatureProgressDto,
  EnemySideDto,
  INVALID_ACTION,
  INVALID_ENEMY,
  MAX_TEST_ENEMIES,
  PlayerSideDto,
  TestEnemyDto,
  type CapturedTo,
} from '../battle/battle.dto.js';
import { MAX_SLOTS } from '../domain/battle/field.js';
import type { BattleEvent, SideSlug } from '../domain/battle/types.js';
import type { BoardAction } from '../domain/board/types.js';
import { MAX_LEVEL } from '../domain/rules/xp-curve.js';

const ACTION_TYPES: BoardAction['type'][] = [
  'skill',
  'emergency',
  'item',
  'switch',
  'capture',
  'berry',
  'flee',
  'wait',
];

export class HexCoordDto {
  @ApiProperty({ description: 'Coordenada axial q.', example: 0 })
  @IsInt({ message: INVALID_ACTION })
  q: number;

  @ApiProperty({ description: 'Coordenada axial r.', example: 5 })
  @IsInt({ message: INVALID_ACTION })
  r: number;
}

export class StartBoardBattleBodyDto {
  @ApiProperty({
    description: `A equipe inimiga, de 1 a ${MAX_TEST_ENEMIES}.`,
    type: () => [TestEnemyDto],
  })
  @IsArray({ message: INVALID_ENEMY })
  @ArrayMinSize(1, { message: INVALID_ENEMY })
  @ArrayMaxSize(MAX_TEST_ENEMIES, { message: INVALID_ENEMY })
  @ValidateNested({ each: true })
  @Type(() => TestEnemyDto)
  enemies: TestEnemyDto[];

  @ApiPropertyOptional({
    description: `Vagas de cada lado no tabuleiro, de 1 a ${MAX_SLOTS}. 1 sem ela.`,
    example: 2,
  })
  @IsOptional()
  @IsInt({ message: INVALID_ENEMY })
  @Min(1, { message: INVALID_ENEMY })
  @Max(MAX_SLOTS, { message: INVALID_ENEMY })
  slots?: number;

  @ApiPropertyOptional({
    description:
      `O lado do jogador emprestado, de 1 a ${MAX_SLOTS} (debug-panels/02). Com ele, ` +
      'a luta não usa a equipe nem grava nada; sem ele, usa a equipe e grava o fim.',
    type: () => [TestEnemyDto],
  })
  @IsOptional()
  @IsArray({ message: INVALID_ENEMY })
  @ArrayMinSize(1, { message: INVALID_ENEMY })
  @ArrayMaxSize(MAX_SLOTS, { message: INVALID_ENEMY })
  @ValidateNested({ each: true })
  @Type(() => TestEnemyDto)
  team?: TestEnemyDto[];
}

export const INVALID_SKILL_TEST = 'Técnica, espécie ou nível inválidos.';
export const SKILL_TEST_LEVEL = 50;

export const INVALID_ISLAND_TAMER = 'Domador inválido.';

export class StartSkillTestBodyDto {
  @ApiProperty({ description: 'A Técnica testada.', example: 84 })
  @IsInt({ message: INVALID_SKILL_TEST })
  skill_id: number;

  @ApiProperty({
    description: 'A espécie do Ecobeast emprestado, que usa a Técnica.',
    example: 26,
  })
  @IsInt({ message: INVALID_SKILL_TEST })
  species_id: number;

  @ApiProperty({ description: 'A espécie do oponente.', example: 1 })
  @IsInt({ message: INVALID_SKILL_TEST })
  enemy_species_id: number;

  @ApiPropertyOptional({
    description: `O nível dos dois, de 1 a ${MAX_LEVEL}. ${SKILL_TEST_LEVEL} sem ele.`,
    example: SKILL_TEST_LEVEL,
  })
  @IsOptional()
  @IsInt({ message: INVALID_SKILL_TEST })
  @Min(1, { message: INVALID_SKILL_TEST })
  @Max(MAX_LEVEL, { message: INVALID_SKILL_TEST })
  level?: number;

  @ApiPropertyOptional({
    description: 'O oponente só passa a vez. `false` sem ele.',
    example: true,
  })
  @IsOptional()
  @IsBoolean({ message: INVALID_SKILL_TEST })
  enemy_idle?: boolean;

  @ApiPropertyOptional({
    description: `Vagas de cada lado, de 1 a ${MAX_SLOTS}: todos do jogador são de \`species_id\`, com a Técnica. 1 sem ela.`,
    example: 2,
  })
  @IsOptional()
  @IsInt({ message: INVALID_SKILL_TEST })
  @Min(1, { message: INVALID_SKILL_TEST })
  @Max(MAX_SLOTS, { message: INVALID_SKILL_TEST })
  slots?: number;
}

export class BoardActionDto {
  @ApiProperty({
    description:
      '`skill` usa uma Técnica; `emergency` é o golpe de quem está sem PP; ' +
      '`item` usa um item; `switch` troca o Ecobeast; `capture` tenta a ' +
      'captura com uma Semente; `berry` lança uma fruta num selvagem, que ' +
      'deixa a captura mais fácil até o fim da luta; `flee` tenta fugir; ' +
      '`wait` só passa a vez.',
    enum: ACTION_TYPES,
    example: 'skill',
  })
  @IsIn(ACTION_TYPES, { message: INVALID_ACTION })
  type: BoardAction['type'];

  @ApiPropertyOptional({
    description: 'Só em `skill`: o slot da Técnica, de 1 a 4.',
    example: 1,
  })
  @ValidateIf((body: BoardActionDto) => body.type === 'skill')
  @IsInt({ message: INVALID_ACTION })
  slot?: number;

  @ApiPropertyOptional({
    description:
      'Em `switch` e `item`: a posição do Ecobeast na equipe. Em `skill` ' +
      'com o Reviver: o caído da equipe que volta.',
    example: 1,
  })
  @ValidateIf(
    (body: BoardActionDto) =>
      ['switch', 'item'].includes(body.type) || body.team_index !== undefined,
  )
  @IsInt({ message: INVALID_ACTION })
  team_index?: number;

  @ApiPropertyOptional({
    description:
      'Só em `item` com o Néctar das Técnicas: a vaga da Técnica, de 1 a 3.',
    example: 1,
  })
  @IsOptional()
  @IsInt({ message: INVALID_ACTION })
  skill_slot?: number;

  @ApiPropertyOptional({
    description: 'Em `item`, `capture` e `berry`: o item.',
    example: 4,
  })
  @ValidateIf((body: BoardActionDto) =>
    ['item', 'capture', 'berry'].includes(body.type),
  )
  @IsInt({ message: INVALID_ACTION })
  item_id?: number;

  @ApiPropertyOptional({
    description:
      'Em `skill` e `emergency`, o hexágono alvo (obrigatório com mais de um ' +
      'selvagem no tabuleiro); em `capture` e `berry`, o hexágono do selvagem; ' +
      'em `item` com o Apito Manso, o hexágono do selvagem.',
    type: () => HexCoordDto,
  })
  @ValidateIf(
    (body: BoardActionDto) =>
      body.type === 'capture' ||
      body.type === 'berry' ||
      body.target !== undefined,
  )
  // O objeto aninhado ausente passa pela validação dele: sem isto, vira 500.
  @IsDefined({ message: INVALID_ACTION })
  @ValidateNested({ message: INVALID_ACTION })
  @Type(() => HexCoordDto)
  target?: HexCoordDto;

  @ApiPropertyOptional({
    description:
      'Só em `skill` com o Teleporte: o hexágono livre para onde vai o ' +
      'Ecobeast do `target`.',
    type: () => HexCoordDto,
  })
  @ValidateIf((body: BoardActionDto) => body.destination !== undefined)
  @IsDefined({ message: INVALID_ACTION })
  @ValidateNested({ message: INVALID_ACTION })
  @Type(() => HexCoordDto)
  destination?: HexCoordDto;
}

export class BoardEntryDto {
  @ApiProperty({ description: 'A vaga que espera quem entra.', example: 0 })
  @IsInt({ message: INVALID_ACTION })
  position: number;

  @ApiProperty({
    description: 'Quem entra, pela posição na equipe.',
    example: 2,
  })
  @IsInt({ message: INVALID_ACTION })
  team_index: number;

  @ApiProperty({
    description: 'Um dos `entry_cells`.',
    type: () => HexCoordDto,
  })
  @IsDefined({ message: INVALID_ACTION })
  @ValidateNested({ message: INVALID_ACTION })
  @Type(() => HexCoordDto)
  cell: HexCoordDto;
}

export class BoardVezBodyDto {
  @ApiPropertyOptional({
    description: 'A vaga de quem joga; tem de ser o primeiro da fila.',
    example: 0,
  })
  @ValidateIf((body: BoardVezBodyDto) => body.entries === undefined)
  @IsInt({ message: INVALID_ACTION })
  position?: number;

  @ApiPropertyOptional({
    description: 'Onde o Ecobeast para, a até 3 passos por hexágonos livres.',
    type: () => HexCoordDto,
  })
  @IsOptional()
  @ValidateNested({ message: INVALID_ACTION })
  @Type(() => HexCoordDto)
  move?: HexCoordDto;

  @ApiPropertyOptional({ type: () => BoardActionDto })
  @ValidateIf((body: BoardVezBodyDto) => body.entries === undefined)
  @IsDefined({ message: INVALID_ACTION })
  @ValidateNested({ message: INVALID_ACTION })
  @Type(() => BoardActionDto)
  action?: BoardActionDto;

  @ApiPropertyOptional({
    description: 'No `choose_next`: quem entra em cada vaga pendente, e onde.',
    type: () => [BoardEntryDto],
  })
  @IsOptional()
  @IsArray({ message: INVALID_ACTION })
  @ArrayMinSize(1, { message: INVALID_ACTION })
  @ArrayMaxSize(MAX_SLOTS, { message: INVALID_ACTION })
  @ValidateNested({ each: true })
  @Type(() => BoardEntryDto)
  entries?: BoardEntryDto[];
}

export class BoardZonesDto {
  @ApiProperty({ type: () => [HexCoordDto] })
  player: HexCoordDto[];

  @ApiProperty({ type: () => [HexCoordDto] })
  enemy: HexCoordDto[];
}

export class BoardDto {
  @ApiProperty({
    description: 'Os hexágonos do tabuleiro, em coordenadas axiais.',
    type: () => [HexCoordDto],
  })
  cells: HexCoordDto[];

  @ApiProperty({
    description: 'A área de largada de cada lado, a linha da frente primeiro.',
    type: () => BoardZonesDto,
  })
  zones: BoardZonesDto;

  @ApiProperty({
    description:
      'As colunas do tabuleiro, sorteadas pelo formato da luta, ou as do campo da sala.',
    example: 7,
  })
  columns: number;

  @ApiProperty({
    description:
      'As linhas do tabuleiro, sorteadas pelo formato da luta, ou as do campo da sala.',
    example: 9,
  })
  rows: number;

  @ApiProperty({
    description:
      'A sala cujo campo de luta é este tabuleiro, com as colunas e as linhas fixas dele, ' +
      'desenhada no lugar do chão de Explorar (GET /v1/interiors/:id). Nula fora de uma sala com campo.',
    type: Number,
    nullable: true,
    example: 1169,
  })
  field_interior_id: number | null;
}

export class GroundMarkDto extends HexCoordDto {
  @ApiProperty({ example: 1 })
  ground_effect_id: number;

  @ApiProperty({ description: 'Vezes da fila que ainda faltam.', example: 5 })
  remaining: number;
}

export class QueueSpotDto {
  @ApiProperty({ enum: ['player', 'enemy'], example: 'player' })
  side: SideSlug;

  @ApiProperty({ example: 0 })
  position: number;
}

const CELLS_BY_SLOT = {
  description:
    'Por vaga: onde está quem ocupa a vaga, ou nulo fora do tabuleiro.',
  type: 'array',
  items: {
    type: 'object',
    nullable: true,
    properties: { q: { type: 'integer' }, r: { type: 'integer' } },
  },
  example: [{ q: 0, r: 5 }],
} as const;

export class BoardPlayerSideDto extends PlayerSideDto {
  @ApiProperty(CELLS_BY_SLOT)
  cells: (HexCoordDto | null)[];

  @ApiProperty({
    description:
      'No `choose_next`: onde quem entra pode ficar. Vazio nas outras fases.',
    type: () => [HexCoordDto],
  })
  entry_cells: HexCoordDto[];
}

export class BoardEnemySideDto extends EnemySideDto {
  @ApiProperty(CELLS_BY_SLOT)
  cells: (HexCoordDto | null)[];
}

export class BattleTamerDto {
  @ApiProperty({
    description: 'Id do nome, em `npc_tamer_names`.',
    example: 4,
  })
  name_id: number;

  @ApiProperty({
    description:
      'De onde o Domador veio: `map`, do hexágono do jogador; `challenge`, ' +
      'do Desafiar do Hub; `island`, um Domador fixo da ilha (auralis/04); ' +
      '`league`, um membro da Liga; ou `ranked`, o time de batalha de outro ' +
      'jogador ou o Domador sombra (competitive/02).',
    enum: ['map', 'challenge', 'island', 'league', 'ranked'],
    example: 'map',
  })
  source: 'map' | 'challenge' | 'island' | 'league' | 'ranked';

  @ApiProperty({
    type: String,
    nullable: true,
    description:
      'O nome do Domador da ilha, o do NPC; nulo nos outros, que usam o `name_id`.',
    example: 'Caio',
  })
  name: string | null;
}

export class IslandUnlockedDto {
  @ApiProperty({ example: 1200 })
  id: number;

  @ApiProperty({
    description: 'O nome da versão publicada.',
    example: 'Brumas',
  })
  name: string;
}

export class ArenaWonDto {
  @ApiProperty({ example: 3 })
  id: number;

  @ApiProperty({ example: 'Arena das Brumas' })
  name: string;

  @ApiProperty({
    type: Number,
    nullable: true,
    description: 'A sala da Arena seguinte da ilha, que esta vitória abriu.',
    example: 42,
  })
  next_interior_id: number | null;
}

export class MilestoneDto {
  @ApiProperty({
    description: 'Com quantas insígnias o marco vem.',
    example: 3,
  })
  badges: number;

  @ApiProperty({ example: 500 })
  coins: number;

  @ApiProperty({ type: Number, nullable: true, example: 2 })
  item_id: number | null;

  @ApiProperty({ type: Number, nullable: true, example: 3 })
  item_quantity: number | null;
}

export class LeagueResultDto {
  @ApiProperty({
    type: Number,
    nullable: true,
    description:
      'O próximo membro da Liga (1 a 5); nulo quando a tentativa acabou.',
    example: 2,
  })
  next_position: number | null;

  @ApiProperty({ description: 'A vitória contra o Campeão.' })
  champion: boolean;
}

export class StartLeagueBodyDto {
  @ApiPropertyOptional({
    description:
      'Depuração: todo golpe do jogador que acerta derruba o inimigo. Só vale com ' +
      '`ENABLE_TEST_BATTLE` ligada; sem ela, é ignorado.',
    example: false,
  })
  @IsOptional()
  @IsBoolean({ message: '`god` deve ser verdadeiro ou falso.' })
  god?: boolean;
}

export class StartIslandTamerBodyDto {
  @ApiProperty({
    description:
      'O NPC do catálogo (`npcs`) que é o Domador, como vem na exploração.',
    example: 17,
  })
  @IsInt({ message: INVALID_ISLAND_TAMER })
  npc_id: number;

  @ApiPropertyOptional({
    description:
      'Depuração: todo golpe do jogador que acerta derruba o inimigo. Só vale com ' +
      '`ENABLE_TEST_BATTLE` ligada; sem ela, é ignorado.',
    example: false,
  })
  @IsOptional()
  @IsBoolean({ message: INVALID_ISLAND_TAMER })
  god?: boolean;

  @ApiPropertyOptional({
    description:
      'Depuração: o tempo da luta (`weathers`) no lugar do tempo do hexágono ' +
      '(weather/04). Só vale com `ENABLE_TEST_BATTLE` ligada; sem ela, é ignorado.',
    example: 4,
  })
  @IsOptional()
  @IsInt({ message: INVALID_ISLAND_TAMER })
  debug_weather_id?: number;
}

export class BattleWeatherDto {
  @ApiProperty({ description: 'O tempo (`weathers`).', example: 4 })
  id: number;

  @ApiProperty({
    description: 'O Elemento que ganha o bônus, ou nulo.',
    example: 2,
    nullable: true,
    type: Number,
  })
  element_id: number | null;

  @ApiProperty({
    description: 'O bônus no dano das Técnicas do Elemento, em %.',
    example: 5,
  })
  bonus_percent: number;
}

export class BoardBattleDto extends BattleDto {
  @ApiProperty({ example: 1 })
  round: number;

  @ApiProperty({ type: () => BoardDto })
  board: BoardDto;

  @ApiProperty({ type: () => [GroundMarkDto] })
  marks: GroundMarkDto[];

  @ApiProperty({
    description:
      'O que falta da rodada, na ordem. O primeiro é quem joga agora.',
    type: () => [QueueSpotDto],
  })
  queue: QueueSpotDto[];

  @ApiProperty({ type: () => BoardPlayerSideDto })
  declare player: BoardPlayerSideDto;

  @ApiProperty({ type: () => BoardEnemySideDto })
  declare enemy: BoardEnemySideDto;

  @ApiProperty({
    description: 'O Domador NPC adversário; nulo contra selvagem.',
    type: () => BattleTamerDto,
    nullable: true,
  })
  tamer: BattleTamerDto | null;

  @ApiProperty({
    description:
      'O tempo preso no começo da luta (weather/04): só nas lutas de Explorar fora das ' +
      'salas; nulo nas outras.',
    type: () => BattleWeatherDto,
    nullable: true,
  })
  weather: BattleWeatherDto | null;
}

export class BoardBattleResponseDto {
  @ApiProperty({ type: () => BoardBattleDto })
  battle: BoardBattleDto;

  @ApiProperty({
    description:
      'O que aconteceu, em ordem, desde a vez anterior do jogador, com as ' +
      'vezes dos selvagens. Os eventos estão em `.specs/board-battle/architecture.md`.',
    type: 'array',
    items: { type: 'object' },
    example: [
      { type: 'vez_started', side: 'player', position: 0 },
      { type: 'moved', side: 'player', position: 0, path: [{ q: 0, r: 4 }] },
    ],
  })
  events: BattleEvent[];

  @ApiProperty({
    description:
      'Para onde foi o último capturado, no fim da luta. Nulo nas outras.',
    enum: ['party', 'storage'],
    nullable: true,
    example: null,
  })
  captured_to: CapturedTo | null;

  @ApiProperty({
    description:
      'No começo de um encontro selvagem, o Ecobeast que saiu do mapa.',
    type: 'integer',
    nullable: true,
    example: null,
  })
  spawn_id: number | null;

  @ApiProperty({
    description:
      'No começo de uma luta contra Domador do mapa, o Domador que saiu do mapa.',
    type: 'integer',
    nullable: true,
    example: null,
  })
  tamer_id: number | null;

  @ApiProperty({
    description: 'Na vitória, quem recebeu XP. Vazio nas outras respostas.',
    type: () => [CreatureProgressDto],
  })
  progression: CreatureProgressDto[];

  @ApiProperty({
    description:
      'As espécies que ficaram capturadas pela primeira vez no Bestiário nesta ' +
      'resposta: só no fim de uma luta com captura. Vazio nas outras.',
    type: [Number],
    example: [],
  })
  registered_species_ids: number[];

  @ApiProperty({
    description:
      'As espécies inimigas que entraram em campo nesta resposta e foram vistas ' +
      'pela primeira vez no Bestiário (codex/04). Vazio nas outras.',
    type: [Number],
    example: [],
  })
  discovered_species_ids: number[];

  @ApiProperty({
    description:
      'Quantas espécies o jogador já viu, contando as de discovered_species_ids. ' +
      'Nulo quando a lista vem vazia.',
    type: 'integer',
    nullable: true,
    example: null,
  })
  codex_seen_count: number | null;

  @ApiProperty({
    description:
      'No fim da luta, o XP que o Domador ganhou e os níveis que subiu. Nulo ' +
      'nas outras respostas e quando ele não ganhou XP.',
    type: () => TamerProgressDto,
    nullable: true,
  })
  tamer_progress: TamerProgressDto | null;

  @ApiProperty({
    description:
      'No fim de uma vitória contra um Domador da ilha, a ilha seguinte que ela ' +
      'abriu (auralis/04). Nulo nas outras respostas.',
    type: () => IslandUnlockedDto,
    nullable: true,
  })
  island_unlocked: IslandUnlockedDto | null;

  @ApiProperty({
    description:
      'No fim da primeira vitória contra o Mestre de uma Arena, a Arena ganha ' +
      '(o emblema, auralis/05). Nulo nas outras respostas.',
    type: () => ArenaWonDto,
    nullable: true,
  })
  arena_won: ArenaWonDto | null;

  @ApiProperty({
    description:
      'Os marcos de insígnias pagos nesta vitória (arenas-league/03).',
    type: () => [MilestoneDto],
  })
  milestones: MilestoneDto[];

  @ApiProperty({
    description: 'A tentativa da Liga depois desta luta (arenas-league/04).',
    type: () => LeagueResultDto,
    nullable: true,
  })
  league: LeagueResultDto | null;

  @ApiProperty({
    description:
      'No fim da luta competitiva, a Glória ganha ou perdida (competitive/02). ' +
      'Nulo nas outras e antes do fim.',
    type: () => RankedResultDto,
    nullable: true,
  })
  ranked: RankedResultDto | null;

  @ApiProperty({
    description:
      'A energia depois do começo de uma luta que gasta (selvagem e Domadores ' +
      'NPC) e depois do fim de toda luta que grava, já com os pontos do nível ' +
      '(energy/01). Nula nas outras respostas.',
    type: 'integer',
    nullable: true,
    example: 9,
  })
  energy: number | null;

  @ApiProperty({
    description:
      'Junto com `energy`: quando volta o próximo ponto (ISO 8601 em UTC); ' +
      'nulo no máximo ou acima e quando `energy` é nula.',
    type: String,
    nullable: true,
    example: '2026-12-11T12:10:00.000Z',
  })
  energy_next_at: string | null;
}
