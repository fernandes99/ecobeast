import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { QUEST_TYPES } from '../domain/quests/quests.js';
import {
  MAX_TAMER_CREATURES,
  TEAM_SIZE,
  tamerTeamError,
} from '../domain/tamers/tamer-team.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { NPC_NOT_FOUND } from './npcs-editor.service.js';
import type {
  IslandTamersDto,
  TamerBodyDto,
  TamerDeleteDto,
  TamerDto,
  TamerReadDto,
} from './tamers-editor.dto.js';

export const NOT_A_TAMER = 'Esse NPC não é Domador.';
export const TAMER_ISLAND_MISSING = 'Essa ilha não existe.';
export const otherIsland = (name: string) =>
  `Esse NPC já é Domador de ${name}.`;
export const arenaBoss = (npc: string, arena: string) =>
  `${npc} é Mestre da Arena ${arena}: tire pela janela Arena / Liga.`;
export const leagueMember = (npc: string, league: string) =>
  `${npc} é da Liga ${league}: tire pela janela Arena / Liga.`;
export const defeatQuests = (count: number) =>
  count === 1
    ? 'Uma missão pede para derrotar este Domador: mude-a antes de tirá-lo.'
    : `${count} missões pedem para derrotar este Domador: mude-as antes de tirá-lo.`;
const MAX_ID = 2_147_483_647;

const TAMER_SELECT = {
  id: true,
  npcId: true,
  islandId: true,
  size: true,
  countsForUnlock: true,
  island: { select: { maps: { select: { kind: true, name: true } } } },
  bossOf: { select: { name: true } },
  leagueOf: { select: { league: { select: { name: true } } } },
  creatures: {
    select: { speciesId: true, level: true },
    orderBy: { position: 'asc' },
  },
  _count: { select: { wins: true } },
} as const;

@Injectable()
export class TamersEditorService {
  constructor(private readonly prisma: PrismaService) {}

  async listOfIsland(islandId: number): Promise<IslandTamersDto> {
    const tamers = await this.prisma.tamer.findMany({
      where: { islandId },
      select: { id: true, npcId: true },
      orderBy: { id: 'asc' },
    });
    return {
      tamers: tamers.map(({ id, npcId }) => ({ npc_id: npcId, tamer_id: id })),
    };
  }

  async read(npcId: number): Promise<TamerReadDto> {
    await this.npcFound(npcId);
    return { tamer: await this.tamerOf(npcId) };
  }

  async save(npcId: number, body: TamerBodyDto): Promise<TamerDto> {
    await this.npcFound(npcId);
    const island =
      body.island_id >= 1 && body.island_id <= MAX_ID
        ? await this.prisma.island.findUnique({
            where: { id: body.island_id },
            select: { id: true },
          })
        : null;
    if (!island) throw new BadRequestException(TAMER_ISLAND_MISSING);
    if (body.creatures.length > MAX_TAMER_CREATURES) {
      throw new BadRequestException(TEAM_SIZE);
    }
    const creatures = body.creatures.map((creature) => ({
      speciesId: (creature as Partial<typeof creature> | null)?.species_id,
      level: (creature as Partial<typeof creature> | null)?.level,
    })) as { speciesId: number; level: number }[];
    const ids = creatures
      .map(({ speciesId }) => speciesId)
      .filter((id) => Number.isInteger(id) && id >= 1 && id <= MAX_ID);
    const species = await this.prisma.species.findMany({
      where: { id: { in: ids } },
      select: { id: true },
    });
    const error = tamerTeamError(
      { size: body.size, creatures },
      new Set(species.map(({ id }) => id)),
    );
    if (error) throw new BadRequestException(error);

    const current = await this.tamerOf(npcId);
    if (current) this.checkEditable(current, body.island_id);
    const fields = {
      islandId: body.island_id,
      size: body.size,
      countsForUnlock: body.counts_for_unlock,
    };
    await this.prisma.$transaction(async (tx) => {
      const before = await tx.tamer.findUnique({
        where: { npcId },
        select: { islandId: true },
      });
      if (before && before.islandId !== body.island_id) {
        throw new ConflictException(otherIsland(current?.island_name ?? '?'));
      }
      const { id } = await tx.tamer.upsert({
        where: { npcId },
        create: { npcId, ...fields },
        update: fields,
        select: { id: true },
      });
      await tx.tamerCreature.deleteMany({ where: { tamerId: id } });
      await tx.tamerCreature.createMany({
        data: creatures.map((creature, index) => ({
          tamerId: id,
          position: index + 1,
          ...creature,
        })),
      });
    });
    return (await this.tamerOf(npcId))!;
  }

  async remove(npcId: number): Promise<TamerDeleteDto> {
    await this.npcFound(npcId);
    const current = await this.tamerOf(npcId);
    if (!current) throw new NotFoundException(NOT_A_TAMER);
    const { name } = await this.prisma.npc.findUniqueOrThrow({
      where: { id: npcId },
      select: { name: true },
    });
    if (current.arena_name !== null) {
      throw new ConflictException(arenaBoss(name, current.arena_name));
    }
    if (current.league_name !== null) {
      throw new ConflictException(leagueMember(name, current.league_name));
    }
    const quests = await this.prisma.quest.count({
      where: { targetNpcId: npcId, questTypeId: QUEST_TYPES.defeat_tamer },
    });
    if (quests > 0) throw new ConflictException(defeatQuests(quests));
    const { count } = await this.prisma.tamer.deleteMany({
      where: { id: current.id, bossOf: { is: null }, leagueOf: { is: null } },
    });
    if (count === 0) throw new ConflictException(arenaBoss(name, '?'));
    return { npc_id: npcId };
  }

  private checkEditable(current: TamerDto, islandId: number): void {
    if (current.island_id !== islandId) {
      throw new ConflictException(otherIsland(current.island_name));
    }
  }

  private async tamerOf(npcId: number): Promise<TamerDto | null> {
    const tamer = await this.prisma.tamer.findUnique({
      where: { npcId },
      select: TAMER_SELECT,
    });
    if (!tamer) return null;
    return {
      id: tamer.id,
      npc_id: tamer.npcId,
      island_id: tamer.islandId,
      island_name: islandName(tamer.island.maps),
      size: tamer.size,
      counts_for_unlock: tamer.countsForUnlock,
      arena_name: tamer.bossOf?.name ?? null,
      league_name: tamer.leagueOf?.league.name ?? null,
      winners: tamer._count.wins,
      creatures: tamer.creatures.map(({ speciesId, level }) => ({
        species_id: speciesId,
        level,
      })),
    };
  }

  private async npcFound(id: number): Promise<void> {
    const npc =
      id >= 1 && id <= MAX_ID
        ? await this.prisma.npc.findUnique({
            where: { id },
            select: { id: true },
          })
        : null;
    if (!npc) throw new NotFoundException(NPC_NOT_FOUND);
  }
}

export function islandName(maps: { kind: string; name: string }[]): string {
  return (
    (
      maps.find(({ kind }) => kind === 'draft') ??
      maps.find(({ kind }) => kind === 'published')
    )?.name ?? '?'
  );
}
