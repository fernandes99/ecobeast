import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { GroundItemDto } from '../ground-items/ground-items.dto.js';
import { QuestPlaceDto } from '../quests/quests.dto.js';
import {
  IsBoolean,
  IsInt,
  IsOptional,
  Max,
  Min,
  ValidateBy,
  ValidateIf,
} from 'class-validator';
import { INVALID_ENEMY } from '../battle/battle.dto.js';
import { ISLAND_NOT_FOUND } from '../islands/islands.service.js';

const MINUTES_PER_DAY = 1440;
export const INVALID_DEBUG_MINUTE =
  'debug_minute precisa ser um inteiro de 0 a 1439.';

export const INVALID_TAMER = 'Domador de depuração inválido.';
import { BIOMES, MAX_HEIGHT } from '../domain/exploration/map-generator.js';
import type { Biome } from '../domain/exploration/map-generator.js';
import type { MapSpawn } from '../domain/exploration/spawns.js';
import { DEFAULT_BRIDGE_WIDTH } from '../domain/islands/island-draft.js';
import type {
  DraftBridge,
  DraftNpc,
  DraftProp,
  DraftTrail,
  DraftWall,
} from '../domain/islands/island-draft.js';

export class HexCoordDto {
  @ApiProperty({ description: 'Coluna, em coordenadas axiais.', example: 0 })
  q: number;

  @ApiProperty({ description: 'Linha, em coordenadas axiais.', example: 1 })
  r: number;
}

export class MapTileDto extends HexCoordDto {
  @ApiProperty({ enum: BIOMES, example: 'temperate' })
  biome: Biome;

  @ApiProperty({
    description: `A altura do terreno, de 0 a ${MAX_HEIGHT}, em qualquer bioma.`,
    example: 1,
  })
  height: number;

  @ApiProperty({
    description:
      'Qual sprite usar: de 1 a 3 em `hill` e `mountain`, de 1 a 6 nos outros.',
    example: 4,
  })
  variant: number;

  @ApiPropertyOptional({
    description:
      'O slug da zona (`biome_zones`), só fora da Comum do bioma (biome-zones/01).',
    example: 'temperate_woods',
  })
  zone?: string;

  @ApiPropertyOptional({
    description:
      'O slug de um `ground_types` (trilha ou piso). Só aparece nas ilhas, no hexágono com chão.',
    example: 'dirt_trail',
  })
  ground?: string;

  @ApiPropertyOptional({
    description:
      'Só nas ilhas, e só `true`: o hexágono não tem as decorações naturais sorteadas do bioma.',
    example: true,
  })
  bare?: boolean;

  @ApiPropertyOptional({
    description:
      'Só nas ilhas: o `id` da lista de `music` que toca no hexágono (area-music/01). Sem ele, toca a música de Explorar.',
    example: 1,
  })
  music?: number;
}

export class MapMusicDto {
  @ApiProperty({ description: 'De 1 em diante, só neste mapa.', example: 1 })
  id: number;

  @ApiProperty({
    type: [String],
    description:
      'Os slugs de `music_tracks`, em ordem; o jogo sorteia uma por vez.',
    example: ['town_1', 'town_2'],
  })
  tracks: string[];
}

export class MapCreatureDto extends HexCoordDto {
  @ApiProperty({ description: 'Este Ecobeast no mapa.', example: 1 })
  id: number;

  @ApiProperty({ description: 'Id da espécie, para o desenho.', example: 7 })
  species_id: number;

  @ApiProperty({
    description:
      'Persegue o Domador que chega perto (hostile-creatures/01), pelo ' +
      '`species.hostile` de quando ele nasceu.',
    example: false,
  })
  hostile: boolean;
}

export class MapTamerDto extends HexCoordDto {
  @ApiProperty({ description: 'Este Domador no mapa.', example: 1 })
  id: number;

  @ApiProperty({
    description: 'Id do nome, em `npc_tamer_names`.',
    example: 4,
  })
  name_id: number;

  @ApiProperty({
    description: 'Id da fala do desafio, em `npc_tamer_greetings`.',
    example: 2,
  })
  greeting_id: number;
}

export class MapIslandDto {
  @ApiProperty({ example: 7 })
  id: number;

  @ApiProperty({
    description: 'O nome da versão publicada.',
    example: 'Ilha das Brumas',
  })
  name: string;
}

export class MapActionDto {
  @ApiProperty({ description: 'Id em `action_types`.', example: 1 })
  action_type_id: number;

  @ApiProperty({ type: [HexCoordDto] })
  tiles: HexCoordDto[];
}

export class MapWallDto {
  @ApiProperty({
    description: 'O `slug` em `wall_types`.',
    example: 'wood_fence',
  })
  type: string;

  @ApiProperty({
    type: [Number],
    description:
      'x0, y0, x1, y1, …, em pixels da arte, no chão plano, a partir do centro plano do hexágono (0, 0).',
    example: [12, -40, 30, -8, 31, 40],
  })
  points: number[];
}

export class MapBridgeDto {
  @ApiProperty({
    description: 'O `slug` em `bridge_types`.',
    example: 'wood_bridge',
  })
  type: string;

  @ApiProperty({
    type: [Number],
    description:
      'x0, y0, x1, y1: as duas pontas, em pixels da arte, no chão plano, a partir do centro plano do hexágono (0, 0).',
    example: [12, -40, 140, 20],
  })
  points: number[];

  @ApiProperty({
    description: 'A largura do piso, em pixels da arte, de 16 a 64.',
    example: 28,
  })
  width: number;
}

export class MapTrailDto {
  @ApiProperty({
    description: 'O `slug` em `ground_types`.',
    example: 'gravel_trail',
  })
  ground: string;

  @ApiProperty({ description: 'A largura, em pixels da arte.', example: 22 })
  width: number;

  @ApiProperty({
    type: [Number],
    description:
      'x0, y0, x1, y1, …, em pixels da arte, no chão plano, a partir do centro plano do hexágono (0, 0).',
    example: [12, -40, 30, -8, 31, 40],
  })
  points: number[];
}

export class BlockLineDto {
  @ApiProperty({
    description: 'Liga o último ponto ao primeiro.',
    example: true,
  })
  closed: boolean;

  @ApiProperty({
    type: [Number],
    description:
      'x0, y0, x1, y1, …: de 2 a 64 pontos, em pixels da arte, no chão plano, a partir do pé da peça, sem o espelho. Cada coordenada entre −512 e 512.',
    example: [-40, -6, 40, -6, 40, 10, -40, 10],
  })
  points: number[];
}

export class MapPropDto extends HexCoordDto {
  @ApiProperty({ description: 'Id em `prop_types`.', example: 6 })
  prop_type_id: number;

  @ApiProperty({
    description: 'O pé, em pixels da arte, a partir do centro plano de (q, r).',
    example: -7,
  })
  dx: number;

  @ApiProperty({
    description: 'O pé, em pixels da arte, para baixo.',
    example: 4,
  })
  dy: number;

  @ApiProperty({
    description: 'A variante da arte, de 1 em diante.',
    example: 1,
  })
  variant: number;

  @ApiProperty({ description: 'Se a arte está espelhada.', example: false })
  mirrored: boolean;

  @ApiPropertyOptional({
    type: [BlockLineDto],
    description:
      'As linhas de bloqueio da própria peça, só quando ela foi ajustada; `[]` é uma peça ajustada que não bloqueia. Sem o campo, valem as do tipo (`prop_type_blocks`).',
  })
  block?: BlockLineDto[];

  @ApiPropertyOptional({
    description:
      'Id em `action_types`, só quando a peça tem ação: ela acontece quando o Domador encosta no bloqueio da peça.',
    example: 1,
  })
  action_type_id?: number;

  @ApiPropertyOptional({
    description:
      'Só `true`, quando a casa fica sem a fumaça da chaminé. Sem o campo, ela solta fumaça (nos tipos que têm chaminé).',
    example: true,
  })
  no_smoke?: true;

  @ApiPropertyOptional({
    description:
      'Id em `interiors`, só quando a peça tem sala: tocar nela abre a sala (`GET /v1/interiors/:id`), no lugar da tela da ação.',
    example: 1,
  })
  interior_id?: number;

  @ApiPropertyOptional({
    description:
      'A fala ao tocar na peça, só quando há: cada parágrafo é uma fala, e depois da última vem a sala ou a ação.',
    example: 'Refúgio ao norte.',
  })
  dialogue?: string;
}

export class MapNpcDto extends HexCoordDto {
  @ApiProperty({
    description: 'O NPC no mapa, de 1 em diante, na ordem da ilha.',
    example: 1,
  })
  id: number;

  @ApiProperty({
    description: 'Id em `npcs`. (q, r) é o hexágono onde ele nasce.',
    example: 1,
  })
  npc_id: number;

  @ApiProperty({
    description: 'Parado; com `true`, o passeio é ignorado.',
    example: false,
  })
  still: boolean;

  @ApiProperty({
    type: [HexCoordDto],
    description:
      'Os hexágonos do passeio, sem o de nascimento, que sempre faz parte dele.',
  })
  tiles: HexCoordDto[];

  @ApiProperty({
    description: 'Cada parágrafo é uma fala; vazio é sem diálogo.',
    example: 'Bem-vindo!\n\nO Refúgio fica ali.',
  })
  dialogue: string;

  @ApiProperty({
    description:
      'Id em `action_types`, que roda depois da última fala; `null` é sem ação.',
    example: 1,
    nullable: true,
    type: Number,
  })
  action_type_id: number | null;

  @ApiPropertyOptional({
    description:
      'Só na exploração: o NPC é um Domador desta ilha (`tamers`, auralis/04), ' +
      'e a luta contra ele começa depois da última fala, no lugar da ação.',
    example: false,
  })
  tamer?: boolean;
}

export class ExplorationMapDto {
  @ApiProperty({ description: 'Reproduz o terreno.', example: 1234567 })
  seed: number;

  @ApiProperty({
    type: HexCoordDto,
    description: 'Onde o jogador começa: sempre terra plana.',
  })
  start: HexCoordDto;

  @ApiProperty({ type: [MapTileDto] })
  tiles: MapTileDto[];

  @ApiPropertyOptional({
    type: [MapMusicDto],
    description:
      'Só nas ilhas: as listas de música usadas pelos hexágonos (area-music/01).',
  })
  music?: MapMusicDto[];

  @ApiProperty({
    type: [MapCreatureDto],
    description: 'Os Ecobeasts do mapa. O nível só aparece na luta.',
  })
  creatures: MapCreatureDto[];

  @ApiProperty({
    type: [MapTamerDto],
    description:
      'Os Domadores NPC do mapa, um por hexágono. A equipe e o tamanho da ' +
      'luta só aparecem nela.',
  })
  tamers: MapTamerDto[];

  @ApiProperty({
    type: MapIslandDto,
    nullable: true,
    description: 'A ilha, ou `null` no mapa sorteado.',
  })
  island: MapIslandDto | null;

  @ApiProperty({
    type: [MapActionDto],
    description: 'As ações da ilha; vazio no mapa sorteado.',
  })
  actions: MapActionDto[];

  @ApiProperty({
    type: [MapPropDto],
    description: 'As peças soltas da ilha, só enfeite; vazio no mapa sorteado.',
  })
  props: MapPropDto[];

  @ApiProperty({
    type: [MapTrailDto],
    description:
      'Os traços de caminho da ilha, só desenho, na ordem de desenho; vazio no mapa sorteado.',
  })
  trails: MapTrailDto[];

  @ApiProperty({
    type: [MapWallDto],
    description:
      'As paredes da ilha, na ordem: cercas e a parede invisível, que bloqueiam o Domador; vazio no mapa sorteado.',
  })
  walls: MapWallDto[];

  @ApiProperty({
    type: [MapBridgeDto],
    description:
      'As pontes da ilha, na ordem, de terra a terra; vazio no mapa sorteado.',
  })
  bridges: MapBridgeDto[];

  @ApiProperty({
    type: [MapNpcDto],
    description: 'Os NPCs da ilha; vazio no mapa sorteado.',
  })
  npcs: MapNpcDto[];
}

export class StartExplorationBodyDto {
  @ApiPropertyOptional({
    description:
      'A ilha publicada onde entrar. Sem ele, o servidor sorteia um mapa novo.',
    example: 7,
  })
  @IsOptional()
  // Uma conferência só: com @IsInt e @Min, "x" daria a mensagem duas vezes, numa
  // frase só, porque a validação junta as mensagens.
  @ValidateBy(
    {
      name: 'isIslandId',
      validator: {
        validate: (value: unknown) =>
          typeof value === 'number' && Number.isInteger(value) && value >= 1,
      },
    },
    { message: ISLAND_NOT_FOUND },
  )
  island_id?: number;

  @ApiPropertyOptional({
    description:
      'Só para testes: o minuto do dia (0 a 1439) que decide quem nasce, no ' +
      'lugar do relógio do servidor. Só vale com as rotas de teste ligadas; ' +
      'sem elas, é ignorado.',
    example: 1200,
  })
  @IsOptional()
  @ValidateBy(
    {
      name: 'isDebugMinute',
      validator: {
        validate: (value: unknown) =>
          typeof value === 'number' &&
          Number.isInteger(value) &&
          value >= 0 &&
          value < MINUTES_PER_DAY,
      },
    },
    { message: INVALID_DEBUG_MINUTE },
  )
  debug_minute?: number;
}

export class ExplorationResponseDto {
  @ApiProperty({ type: ExplorationMapDto })
  map: ExplorationMapDto;

  @ApiProperty({
    type: [HexCoordDto],
    description:
      'Numa ilha, os hexágonos que o Domador já descobriu e que existem na ' +
      'versão publicada (fog-of-war). No mapa sorteado, sempre vazia.',
  })
  discovered: HexCoordDto[];

  @ApiProperty({
    type: [Number],
    description:
      'Numa ilha, as salas (`interiors`) das Arenas que o Domador ainda não ' +
      'pode abrir (auralis/05). No mapa sorteado, sempre vazia.',
    example: [],
  })
  locked_interior_ids: number[];

  @ApiProperty({
    type: [Number],
    description:
      'Numa ilha, os NPCs do catálogo que são Domadores dela, fora e dentro das ' +
      'salas (auralis/05). No mapa sorteado, sempre vazia.',
    example: [],
  })
  tamer_npc_ids: number[];

  @ApiProperty({
    type: () => [QuestPlaceDto],
    description:
      'Numa ilha, os lugares das missões "Vá até" aceitas e não alcançadas ' +
      'dela (auralis/06); pisar num hexágono avisa `POST /v1/me/quests/reach`. ' +
      'No mapa sorteado, sempre vazia.',
  })
  quest_places: QuestPlaceDto[];

  @ApiProperty({
    type: () => [GroundItemDto],
    description:
      'Numa ilha, os itens no chão que o Domador ainda pode pegar (auralis/09); ' +
      'pisar no hexágono de um chama `POST /v1/me/ground-items/pick`. No mapa ' +
      'sorteado, sempre vazia.',
  })
  ground_items: GroundItemDto[];
}

export class DebugSpawnBodyDto {
  @ApiProperty({ description: 'Id da espécie.', example: 2 })
  @IsInt({ message: INVALID_ENEMY })
  species_id: number;

  @ApiProperty({
    description: 'Coluna do hexágono, em coordenadas axiais.',
    example: 0,
  })
  // Um erro por vez: a validação junta as mensagens numa frase só.
  @ValidateIf((body: DebugSpawnBodyDto) => Number.isInteger(body.species_id))
  @IsInt({ message: INVALID_ENEMY })
  q: number;

  @ApiProperty({
    description: 'Linha do hexágono, em coordenadas axiais.',
    example: 0,
  })
  @ValidateIf(
    (body: DebugSpawnBodyDto) =>
      Number.isInteger(body.species_id) && Number.isInteger(body.q),
  )
  @IsInt({ message: INVALID_ENEMY })
  r: number;

  @ApiPropertyOptional({
    description: 'Nível, de 1 a 100. Sem ele, a média de nível da equipe.',
    example: 16,
  })
  @IsOptional()
  @ValidateIf(
    (body: DebugSpawnBodyDto) =>
      Number.isInteger(body.species_id) &&
      Number.isInteger(body.q) &&
      Number.isInteger(body.r),
  )
  @IsInt({ message: INVALID_ENEMY })
  @Min(1, { message: INVALID_ENEMY })
  @Max(100, { message: INVALID_ENEMY })
  level?: number;

  @ApiPropertyOptional({
    description:
      'Hostil ou não, no lugar do `species.hostile` da espécie (hostile-creatures/01).',
    example: true,
  })
  @IsOptional()
  @IsBoolean({ message: INVALID_ENEMY })
  hostile?: boolean;
}

export class DebugSpawnResponseDto {
  @ApiProperty({ type: MapCreatureDto })
  creature: MapCreatureDto;
}

export class DebugClearResponseDto {
  @ApiProperty({
    type: [Number],
    description: 'Os ids que saíram da exploração.',
    example: [501, 502],
  })
  removed_ids: number[];

  @ApiProperty({
    type: [Number],
    description: 'Os ids dos Domadores da depuração que saíram da exploração.',
    example: [26],
  })
  removed_tamer_ids: number[];
}

export class DebugTamerBodyDto {
  @ApiProperty({
    description: 'Coluna do hexágono, em coordenadas axiais.',
    example: 0,
  })
  @IsInt({ message: INVALID_TAMER })
  q: number;

  @ApiProperty({
    description: 'Linha do hexágono, em coordenadas axiais.',
    example: 0,
  })
  // Um erro por vez: a validação junta as mensagens numa frase só.
  @ValidateIf((body: DebugTamerBodyDto) => Number.isInteger(body.q))
  @IsInt({ message: INVALID_TAMER })
  r: number;

  @ApiProperty({ description: 'O tamanho da luta: 1, 2 ou 3.', example: 3 })
  @ValidateIf(
    (body: DebugTamerBodyDto) =>
      Number.isInteger(body.q) && Number.isInteger(body.r),
  )
  @IsInt({ message: INVALID_TAMER })
  @Min(1, { message: INVALID_TAMER })
  @Max(3, { message: INVALID_TAMER })
  size: number;
}

export class DebugTamerResponseDto {
  @ApiProperty({ type: MapTamerDto })
  tamer: MapTamerDto;
}

export function toTrailDto({ ground, width, points }: DraftTrail): MapTrailDto {
  return { ground, width, points: [...points] };
}

export function toWallDto({ type, points }: DraftWall): MapWallDto {
  return { type, points: [...points] };
}

export function toBridgeDto({
  type,
  points,
  width,
}: DraftBridge): MapBridgeDto {
  return { type, points: [...points], width: width ?? DEFAULT_BRIDGE_WIDTH };
}

export function toNpcDto(npc: DraftNpc): Omit<MapNpcDto, 'id'> {
  return {
    npc_id: npc.npcId,
    q: npc.q,
    r: npc.r,
    still: npc.still,
    tiles: npc.tiles.map(({ q, r }) => ({ q, r })),
    dialogue: npc.dialogue,
    action_type_id: npc.actionTypeId,
  };
}

export function toMapCreatureDto({
  id,
  speciesId,
  q,
  r,
  hostile,
}: MapSpawn): MapCreatureDto {
  return { id, species_id: speciesId, q, r, hostile: hostile === true };
}

export function toPropDto(prop: DraftProp): MapPropDto {
  return {
    prop_type_id: prop.propTypeId,
    q: prop.q,
    r: prop.r,
    dx: prop.dx,
    dy: prop.dy,
    variant: prop.variant,
    mirrored: prop.mirrored,
    ...(prop.block === undefined
      ? {}
      : {
          block: prop.block.map(({ closed, points }) => ({
            closed,
            points: [...points],
          })),
        }),
    ...(prop.actionTypeId === undefined
      ? {}
      : { action_type_id: prop.actionTypeId }),
    ...(prop.noSmoke ? { no_smoke: true as const } : {}),
    ...(prop.interiorId === undefined ? {} : { interior_id: prop.interiorId }),
    ...(prop.dialogue ? { dialogue: prop.dialogue } : {}),
  };
}

export const INVALID_POSITION = 'q e r precisam ser inteiros de -1000 a 1000.';

const MAX_POSITION = 1000;

const IsPositionCoord = () =>
  ValidateBy(
    {
      name: 'isPositionCoord',
      validator: {
        validate: (value: unknown) =>
          typeof value === 'number' &&
          Number.isInteger(value) &&
          Math.abs(value) <= MAX_POSITION,
      },
    },
    { message: INVALID_POSITION },
  );

export class ExplorationPositionDto {
  @ApiProperty({
    description: 'Coluna do hexágono, em coordenadas axiais.',
    example: 3,
  })
  @IsPositionCoord()
  q: number;

  @ApiProperty({
    description: 'Linha do hexágono, em coordenadas axiais.',
    example: -2,
  })
  // Um erro por vez: a validação junta as mensagens numa frase só.
  @ValidateIf((body: ExplorationPositionDto) => Number.isInteger(body.q))
  @IsPositionCoord()
  r: number;
}
