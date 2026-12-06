import { ApiProperty } from '@nestjs/swagger';
import { IsInt } from 'class-validator';
import { TamerProgressDto } from '../tamer-level/tamer-level.dto.js';
import type { DialogueStep } from '../domain/quests/quest-dialogue.js';
import type {
  ActiveQuest,
  CompletedQuest,
  QuestOffer,
  QuestPlace,
  QuestReward,
  TalkStage,
} from './quests.service.js';

export const INVALID_TALK = 'Informe o NPC da conversa.';
export const INVALID_REACH = 'Informe o hexágono do Domador.';
export const INVALID_ACCEPT = 'Informe a missão.';

const DIALOGUE_DESCRIPTION =
  'Os passos da conversa escrita: falas (`{type: "say", speaker: "npc" | "tamer" | "narration", text}`) ' +
  'e escolhas (`{type: "choice", options: [{text, outcome: "accept" | "decline" | null, steps}]}`).';

export class QuestAcceptBodyDto {
  @ApiProperty({ description: 'A missão oferecida (`quests`).', example: 3 })
  @IsInt({ message: INVALID_ACCEPT })
  quest_id: number;
}

export class QuestOfferDto {
  @ApiProperty({ example: 4 })
  quest_id: number;

  @ApiProperty({
    description: DIALOGUE_DESCRIPTION,
    type: 'array',
    items: { type: 'object', additionalProperties: true },
  })
  dialogue: DialogueStep[];

  @ApiProperty({
    description: 'A cena da história no lugar da conversa de início.',
    type: String,
    nullable: true,
  })
  offer_scene: string | null;
}

export function toQuestOfferDto(offer: QuestOffer): QuestOfferDto {
  return {
    quest_id: offer.questId,
    dialogue: offer.dialogue,
    offer_scene: offer.offerScene,
  };
}

export class QuestAcceptResponseDto {
  @ApiProperty({
    description: 'A fala da missão aceita; vazia se ela já estava aceita.',
    type: [String],
    example: ['Nova missão: Capture 3 Ecobeasts.'],
  })
  lines: string[];

  @ApiProperty({ type: () => [QuestPlaceDto] })
  quest_places: QuestPlaceDto[];
}

export class QuestTalkBodyDto {
  @ApiProperty({
    description: 'O NPC do catálogo (`npcs`) da conversa que terminou.',
    example: 6,
  })
  @IsInt({ message: INVALID_TALK })
  npc_id: number;
}

export class QuestReachBodyDto {
  @ApiProperty({ example: 4 })
  @IsInt({ message: INVALID_REACH })
  q: number;

  @ApiProperty({ example: -2 })
  @IsInt({ message: INVALID_REACH })
  r: number;
}

export class QuestTileDto {
  @ApiProperty({ example: 4 })
  q: number;

  @ApiProperty({ example: -2 })
  r: number;
}

export class QuestPlaceDto {
  @ApiProperty({ description: 'A missão "Vá até" (`quests`).', example: 3 })
  quest_id: number;

  @ApiProperty({ description: 'O nome do lugar.', example: 'o Farol' })
  name: string;

  @ApiProperty({ type: () => [QuestTileDto] })
  tiles: QuestTileDto[];
}

export function toQuestPlaceDto({
  questId,
  name,
  tiles,
}: QuestPlace): QuestPlaceDto {
  return { quest_id: questId, name, tiles };
}

export class QuestRewardDto {
  @ApiProperty({ description: 'As moedas pagas.', example: 50 })
  coins: number;

  @ApiProperty({ type: 'integer', nullable: true, example: 1 })
  item_id: number | null;

  @ApiProperty({ type: 'integer', nullable: true, example: 2 })
  item_quantity: number | null;

  @ApiProperty({
    description: 'O XP de Domador da missão (e da ilha aberta, se abriu).',
    example: 100,
  })
  xp: number;
}

export class QuestIslandDto {
  @ApiProperty({ example: 2 })
  id: number;

  @ApiProperty({ example: 'Brisa' })
  name: string;
}

export class QuestTalkResponseDto {
  @ApiProperty({
    description:
      'Em que ponto está a primeira missão não entregue do NPC: sem missão ' +
      '(`none`), para oferecer (`offer`, ainda não aceita), em andamento ' +
      '(`ongoing`) ou entregue agora (`done`).',
    enum: ['none', 'offer', 'ongoing', 'done'],
  })
  stage: TalkStage;

  @ApiProperty({ type: 'integer', nullable: true, example: 3 })
  quest_id: number | null;

  @ApiProperty({
    description: `A conversa do momento; vazia sem conversa escrita. ${DIALOGUE_DESCRIPTION}`,
    type: 'array',
    items: { type: 'object', additionalProperties: true },
  })
  dialogue: DialogueStep[];

  @ApiProperty({
    description: 'No `offer`, a cena no lugar da conversa de início.',
    type: String,
    nullable: true,
  })
  offer_scene: string | null;

  @ApiProperty({
    description: 'No `done`, a próxima missão da fila, para oferecer.',
    type: () => QuestOfferDto,
    nullable: true,
  })
  next: QuestOfferDto | null;

  @ApiProperty({
    description:
      'As falas automáticas, depois da conversa: o progresso ou a entrega.',
    type: [String],
    example: ['Missão cumprida: Capture 3 Ecobeasts!'],
  })
  lines: string[];

  @ApiProperty({
    description: 'A recompensa paga agora; nula sem entrega.',
    type: () => QuestRewardDto,
    nullable: true,
  })
  reward: QuestRewardDto | null;

  @ApiProperty({
    description: 'O XP de Domador e os níveis subidos; nulo sem entrega.',
    type: () => TamerProgressDto,
    nullable: true,
  })
  tamer_progress: TamerProgressDto | null;

  @ApiProperty({
    description: 'A ilha que a entrega abriu, por completar esta.',
    type: () => QuestIslandDto,
    nullable: true,
  })
  island_unlocked: QuestIslandDto | null;

  @ApiProperty({
    description: 'Os lugares das missões "Vá até" que faltam nesta ilha.',
    type: () => [QuestPlaceDto],
  })
  quest_places: QuestPlaceDto[];
}

export class QuestReachResponseDto {
  @ApiProperty({
    description: 'Os nomes dos lugares alcançados agora.',
    type: [String],
    example: ['o Farol'],
  })
  reached: string[];

  @ApiProperty({ type: () => [QuestPlaceDto] })
  quest_places: QuestPlaceDto[];
}

export class ActiveQuestDto {
  @ApiProperty({ example: 3 })
  id: number;

  @ApiProperty({ example: 2 })
  island_id: number;

  @ApiProperty({ example: 'Brisa' })
  island_name: string;

  @ApiProperty({ description: 'O NPC que entrega a missão.', example: 6 })
  npc_id: number;

  @ApiProperty({ example: 'Mira' })
  npc_name: string;

  @ApiProperty({ example: 'Capture 3 Ecobeasts' })
  title: string;

  @ApiProperty({
    description: 'O `slug` do tipo (`quest_types`).',
    example: 'capture_any',
  })
  type: string;

  @ApiProperty({
    description: 'O progresso: no "Fique", em segundos; no "Explore", em %.',
    example: 2,
  })
  progress: number;

  @ApiProperty({ description: 'O alvo, na unidade do progresso.', example: 3 })
  target: number;

  @ApiProperty({
    description: 'O progresso curto: "2/3", "40%/60%" ou "3/5 min".',
    example: '2/3',
  })
  progress_text: string;

  @ApiProperty({
    description: 'Cumprida, falta falar com o NPC para entregar.',
    example: false,
  })
  done: boolean;

  @ApiProperty({
    type: String,
    nullable: true,
    description: 'A primeira fala do NPC na conversa de início.',
    example: 'Os Ecobeasts da praia sumiram. Me ajuda a achar?',
  })
  description: string | null;

  @ApiProperty({
    description: 'Como cumprir, pelo tipo.',
    example: 'Capture Ecobeasts selvagens em qualquer mapa.',
  })
  hint: string;

  @ApiProperty({
    description:
      'A ordem entre as missões do mesmo NPC na ilha, de 1 em diante.',
    example: 2,
  })
  part: number;

  @ApiProperty({ description: 'Quantas missões o NPC dá na ilha.', example: 3 })
  parts: number;

  @ApiProperty({
    description: 'Conta para abrir a ilha seguinte.',
    example: true,
  })
  counts_for_unlock: boolean;

  @ApiProperty({
    type: () => QuestRewardDto,
    description: 'A recompensa da entrega, com o XP da missão.',
  })
  reward: QuestRewardDto;
}

export class CompletedQuestDto {
  @ApiProperty({ example: 3 })
  id: number;

  @ApiProperty({ example: 2 })
  island_id: number;

  @ApiProperty({ example: 'Brisa' })
  island_name: string;

  @ApiProperty({ example: 6 })
  npc_id: number;

  @ApiProperty({ example: 'Mira' })
  npc_name: string;

  @ApiProperty({ example: 'Capture 3 Ecobeasts' })
  title: string;

  @ApiProperty({ example: 'capture_any' })
  type: string;

  @ApiProperty({ example: 1 })
  part: number;

  @ApiProperty({ example: 3 })
  parts: number;

  @ApiProperty({ type: () => QuestRewardDto })
  reward: QuestRewardDto;

  @ApiProperty({ example: '2026-12-06T12:00:00.000Z' })
  claimed_at: string;
}

export function toActiveQuestDto(quest: ActiveQuest): ActiveQuestDto {
  return {
    id: quest.id,
    island_id: quest.islandId,
    island_name: quest.islandName,
    npc_id: quest.npcId,
    npc_name: quest.npcName,
    title: quest.title,
    type: quest.type,
    progress: quest.progress,
    target: quest.target,
    progress_text: quest.progressText,
    done: quest.done,
    description: quest.description,
    hint: quest.hint,
    part: quest.part,
    parts: quest.parts,
    counts_for_unlock: quest.countsForUnlock,
    reward: toRewardDto(quest.reward),
  };
}

export function toCompletedQuestDto(quest: CompletedQuest): CompletedQuestDto {
  return {
    id: quest.id,
    island_id: quest.islandId,
    island_name: quest.islandName,
    npc_id: quest.npcId,
    npc_name: quest.npcName,
    title: quest.title,
    type: quest.type,
    part: quest.part,
    parts: quest.parts,
    reward: toRewardDto(quest.reward),
    claimed_at: quest.claimedAt.toISOString(),
  };
}

function toRewardDto(reward: QuestReward): QuestRewardDto {
  return {
    coins: reward.coins,
    item_id: reward.itemId,
    item_quantity: reward.itemQuantity,
    xp: reward.xp,
  };
}

export class QuestOfferMarkDto {
  @ApiProperty({ example: 3 })
  island_id: number;

  @ApiProperty({ example: 6 })
  npc_id: number;
}

export class ActiveQuestsResponseDto {
  @ApiProperty({ type: () => [ActiveQuestDto] })
  quests: ActiveQuestDto[];

  @ApiProperty({
    description:
      'Os NPCs com uma missão para oferecer (a primeira não entregue da fila ' +
      'dele ainda não aceita), para o "!" em cima deles.',
    type: () => [QuestOfferMarkDto],
  })
  offers: QuestOfferMarkDto[];

  @ApiProperty({
    description:
      'As 50 missões entregues mais recentes, da mais nova à mais velha (hub-start/28).',
    type: () => [CompletedQuestDto],
  })
  completed: CompletedQuestDto[];
}
