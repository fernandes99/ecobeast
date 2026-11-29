import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  type ArenaForm,
  arenaFormError,
  type LeagueForm,
  leagueFormError,
  lossMessage,
  trimmedName,
} from '../domain/arenas/venue.js';
import { ISLAND_NOT_FOUND } from '../islands/islands.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { EDITOR_INTERIOR_NOT_FOUND } from './interiors-editor.service.js';
import { islandName } from './tamers-editor.service.js';
import type {
  ArenaFormDto,
  ArenaVenueDto,
  LeagueFormDto,
  VenueBodyDto,
  VenueDto,
  VenueNpcDto,
} from './venues-editor.dto.js';

export const ROOM_NOT_ON_ISLAND =
  'Salve a ilha com um prédio nesta sala antes.';
export const BOSS_NOT_IN_ROOM = 'O Mestre tem de estar nesta sala.';
export const MEMBERS_NOT_IN_ROOM = 'Os 5 da Liga têm de estar nesta sala.';
export const MARK_NOT_FOUND = 'Marca não encontrada.';
export const NOT_AN_ORPHAN = 'Essa Arena não está sem prédio.';
export const ROOM_TAKEN = 'Esta sala já é uma Arena ou a Liga.';
export const MISSING_ARENA = 'Falta o `arena`.';
export const MISSING_LEAGUE = 'Falta o `league`.';
export const needsTeam = (name: string) =>
  `Faça ${name} Domador antes, com a equipe.`;
export const positionTaken = (position: number, name: string) =>
  `A ilha já tem a Arena ${position}: ${name}.`;
export const alreadyBoss = (name: string, arena: string) =>
  `${name} já é Mestre da Arena ${arena}.`;
export const alreadyInLeague = (name: string, league: string) =>
  `${name} já é da Liga ${league}.`;
export const otherIslandArena = (arena: string, island: string) =>
  `Esta sala já é a Arena ${arena}, da ilha ${island}.`;
export const oneLeague = (name: string) =>
  `Já existe a Liga ${name}: só pode haver uma.`;

const MAP_KINDS = ['draft', 'published'];

const ARENA_SELECT = {
  id: true,
  name: true,
  position: true,
  interiorId: true,
  badgeSlug: true,
  badgeColor: true,
  levelCap: true,
  marks: {
    orderBy: { groundEffectId: 'asc' },
    select: { groundEffectId: true, count: true },
  },
  bossTamer: { select: { npcId: true } },
  _count: { select: { players: true } },
} as const;
const MAX_ID = 2_147_483_647;

interface RoomTamer {
  id: number;
  islandId: number;
  creatures: number;
  bossOf: {
    id: number;
    name: string;
    islandId: number;
    interiorId: number;
  } | null;
  leagueOf: { leagueId: number; leagueName: string; interiorId: number } | null;
}

interface RoomNpc {
  npcId: number;
  name: string;
  islandName: string;
  tamer: RoomTamer | null;
}

@Injectable()
export class VenuesEditorService {
  constructor(private readonly prisma: PrismaService) {}

  async read(islandId: number, interiorId: number): Promise<VenueDto> {
    await this.found(islandId, interiorId);
    const [league, otherLeague, otherArena, islandArenas, opened, npcs] =
      await Promise.all([
        this.prisma.league.findUnique({
          where: { interiorId },
          select: {
            id: true,
            name: true,
            requiredBadges: true,
            members: {
              orderBy: { position: 'asc' },
              select: { tamer: { select: { npcId: true } } },
            },
            _count: { select: { wins: true, runs: true } },
          },
        }),
        this.prisma.league.findFirst({
          where: { interiorId: { not: interiorId } },
          orderBy: { id: 'asc' },
          select: { name: true },
        }),
        this.prisma.arena.findFirst({
          where: { interiorId, islandId: { not: islandId } },
          orderBy: { id: 'asc' },
          select: {
            name: true,
            island: {
              select: { maps: { select: { kind: true, name: true } } },
            },
          },
        }),
        this.prisma.arena.findMany({
          where: { islandId },
          orderBy: { position: 'asc' },
          select: ARENA_SELECT,
        }),
        this.openedRooms(islandId),
        this.roomNpcs(interiorId),
      ]);
    const arena = islandArenas.find((row) => row.interiorId === interiorId);
    return {
      kind: arena ? 'arena' : league ? 'league' : 'none',
      arena: arena ? toArenaDto(arena) : null,
      league: arena
        ? null
        : league && {
            id: league.id,
            name: league.name,
            required_badges: league.requiredBadges,
            members: league.members.map(({ tamer }) => tamer.npcId),
            winners: league._count.wins,
            runs: league._count.runs,
          },
      other_league: otherLeague,
      other_arena: otherArena && {
        name: otherArena.name,
        island_name: islandName(otherArena.island.maps),
      },
      positions: islandArenas
        .filter(({ id }) => id !== arena?.id)
        .map(({ id, position, name }) => ({ id, position, name })),
      orphans: islandArenas
        .filter(({ interiorId: room }) => !opened.has(room))
        .map(toArenaDto),
      npcs: npcs.map(toNpcDto),
    };
  }

  async save(
    islandId: number,
    interiorId: number,
    body: VenueBodyDto,
  ): Promise<VenueDto> {
    const current = await this.read(islandId, interiorId);
    if (!(await this.openedRooms(islandId)).has(interiorId)) {
      throw new ConflictException(ROOM_NOT_ON_ISLAND);
    }
    if (current.other_arena && body.kind !== 'none') {
      throw new ConflictException(
        otherIslandArena(
          current.other_arena.name,
          current.other_arena.island_name,
        ),
      );
    }
    const npcs = await this.roomNpcs(interiorId);
    const roomLeague = await this.prisma.league.findUnique({
      where: { interiorId },
      select: { id: true, _count: { select: { wins: true, runs: true } } },
    });
    const loss = { arenaWinners: 0, leagueWins: 0, leagueRuns: 0 };
    const dropLeague = () => {
      if (!roomLeague) return;
      loss.leagueWins = roomLeague._count.wins;
      loss.leagueRuns = roomLeague._count.runs;
    };
    const dropArena = () => {
      if (current.arena) loss.arenaWinners = current.arena.winners;
    };

    if (body.kind === 'arena') {
      const form = arenaForm(body.arena);
      const error = arenaFormError(form);
      if (error) throw new BadRequestException(error);
      await this.checkMarks(form);
      let targetId = current.arena?.id ?? null;
      if (body.move_arena_id !== undefined) {
        if (!current.orphans.some(({ id }) => id === body.move_arena_id)) {
          throw new ConflictException(NOT_AN_ORPHAN);
        }
        if (current.arena || roomLeague)
          throw new ConflictException(ROOM_TAKEN);
        targetId = body.move_arena_id;
      }
      const taken = await this.prisma.arena.findFirst({
        where: {
          islandId,
          position: form.position,
          ...(targetId !== null && { id: { not: targetId } }),
        },
        select: { name: true },
      });
      if (taken) {
        throw new ConflictException(positionTaken(form.position, taken.name));
      }
      const boss = npcs.find(({ npcId }) => npcId === form.bossNpcId);
      if (!boss) throw new ConflictException(BOSS_NOT_IN_ROOM);
      const tamer = boss.tamer;
      if (!tamer || tamer.islandId !== islandId || tamer.creatures === 0) {
        throw new ConflictException(needsTeam(boss.name));
      }
      if (tamer.bossOf && tamer.bossOf.id !== targetId) {
        throw new ConflictException(alreadyBoss(boss.name, tamer.bossOf.name));
      }
      if (tamer.leagueOf && tamer.leagueOf.interiorId !== interiorId) {
        throw new ConflictException(
          alreadyInLeague(boss.name, tamer.leagueOf.leagueName),
        );
      }
      dropLeague();
      this.confirm(loss, body.confirm_loss);
      const data = {
        name: trimmedName(form.name),
        position: form.position,
        badgeSlug: form.badgeSlug,
        badgeColor: form.badgeColor.toUpperCase(),
        levelCap: form.levelCap,
        interiorId,
        bossTamerId: tamer.id,
      };
      await this.prisma.$transaction(async (tx) => {
        if (roomLeague) {
          await tx.league.delete({ where: { id: roomLeague.id } });
        }
        const id =
          targetId === null
            ? (await tx.arena.create({ data: { islandId, ...data } })).id
            : (await tx.arena.update({ where: { id: targetId }, data })).id;
        await tx.arenaMark.deleteMany({ where: { arenaId: id } });
        await tx.arenaMark.createMany({
          data: form.marks.map(({ groundEffectId, count }) => ({
            arenaId: id,
            groundEffectId,
            count,
          })),
        });
      });
    } else if (body.kind === 'league') {
      const form = leagueForm(body.league);
      const error = leagueFormError(form);
      if (error) throw new BadRequestException(error);
      if (current.other_league) {
        throw new ConflictException(oneLeague(current.other_league.name));
      }
      const members = form.members.map((id) =>
        npcs.find(({ npcId }) => npcId === id),
      );
      if (members.some((member) => member === undefined)) {
        throw new ConflictException(MEMBERS_NOT_IN_ROOM);
      }
      const tamerIds: number[] = [];
      for (const member of members as RoomNpc[]) {
        const tamer = member.tamer;
        if (!tamer || tamer.creatures === 0) {
          throw new ConflictException(needsTeam(member.name));
        }
        const bossHere =
          tamer.bossOf?.islandId === islandId &&
          tamer.bossOf.interiorId === interiorId;
        if (tamer.bossOf && !bossHere) {
          throw new ConflictException(
            alreadyBoss(member.name, tamer.bossOf.name),
          );
        }
        tamerIds.push(tamer.id);
      }
      dropArena();
      this.confirm(loss, body.confirm_loss);
      await this.prisma.$transaction(async (tx) => {
        if (current.arena) {
          await tx.arena.delete({ where: { id: current.arena.id } });
        }
        const data = {
          name: trimmedName(form.name),
          requiredBadges: form.requiredBadges,
        };
        const { id } = await tx.league.upsert({
          where: { interiorId },
          create: { interiorId, ...data },
          update: data,
          select: { id: true },
        });
        await tx.leagueMember.deleteMany({ where: { leagueId: id } });
        await tx.leagueMember.createMany({
          data: tamerIds.map((tamerId, index) => ({
            leagueId: id,
            position: index + 1,
            tamerId,
          })),
        });
      });
    } else {
      dropArena();
      dropLeague();
      this.confirm(loss, body.confirm_loss);
      await this.prisma.$transaction(async (tx) => {
        if (current.arena) {
          await tx.arena.delete({ where: { id: current.arena.id } });
        }
        if (roomLeague) {
          await tx.league.delete({ where: { id: roomLeague.id } });
        }
      });
    }
    return this.read(islandId, interiorId);
  }

  private confirm(
    loss: { arenaWinners: number; leagueWins: number; leagueRuns: number },
    confirmed: boolean | undefined,
  ): void {
    const message = lossMessage(loss);
    if (message && !confirmed) throw new ConflictException(message);
  }

  private async checkMarks(form: ArenaForm): Promise<void> {
    const ids = form.marks.map(({ groundEffectId }) => groundEffectId);
    if (ids.length === 0) return;
    const found = await this.prisma.groundEffect.count({
      where: { id: { in: ids.filter((id) => id >= 1 && id <= MAX_ID) } },
    });
    if (found !== ids.length) throw new BadRequestException(MARK_NOT_FOUND);
  }

  private async found(islandId: number, interiorId: number): Promise<void> {
    const [island, interior] = await Promise.all([
      this.prisma.island.findUnique({
        where: { id: islandId },
        select: { id: true },
      }),
      this.prisma.interior.findUnique({
        where: { id: interiorId },
        select: { id: true },
      }),
    ]);
    if (!island) throw new NotFoundException(ISLAND_NOT_FOUND);
    if (!interior) throw new NotFoundException(EDITOR_INTERIOR_NOT_FOUND);
  }

  /** As salas que alguma peça do rascunho salvo ou do mapa publicado da ilha abre. */
  private async openedRooms(islandId: number): Promise<Set<number>> {
    const props = await this.prisma.islandProp.findMany({
      where: {
        interiorId: { not: null },
        islandMap: { islandId, kind: { in: MAP_KINDS } },
      },
      select: { interiorId: true },
      distinct: ['interiorId'],
    });
    return new Set(props.map(({ interiorId }) => interiorId!));
  }

  private async roomNpcs(interiorId: number): Promise<RoomNpc[]> {
    const rows = await this.prisma.interiorNpc.findMany({
      where: { interiorId },
      orderBy: { id: 'asc' },
      select: {
        npc: {
          select: {
            id: true,
            name: true,
            tamer: {
              select: {
                id: true,
                islandId: true,
                island: {
                  select: { maps: { select: { kind: true, name: true } } },
                },
                bossOf: {
                  select: {
                    id: true,
                    name: true,
                    islandId: true,
                    interiorId: true,
                  },
                },
                leagueOf: {
                  select: {
                    leagueId: true,
                    league: { select: { name: true, interiorId: true } },
                  },
                },
                _count: { select: { creatures: true } },
              },
            },
          },
        },
      },
    });
    const seen = new Set<number>();
    const npcs: RoomNpc[] = [];
    for (const { npc } of rows) {
      if (seen.has(npc.id)) continue;
      seen.add(npc.id);
      const tamer = npc.tamer;
      npcs.push({
        npcId: npc.id,
        name: npc.name,
        islandName: tamer ? islandName(tamer.island.maps) : '',
        tamer: tamer && {
          id: tamer.id,
          islandId: tamer.islandId,
          creatures: tamer._count.creatures,
          bossOf: tamer.bossOf,
          leagueOf: tamer.leagueOf && {
            leagueId: tamer.leagueOf.leagueId,
            leagueName: tamer.leagueOf.league.name,
            interiorId: tamer.leagueOf.league.interiorId,
          },
        },
      });
    }
    return npcs;
  }
}

function toArenaDto(arena: {
  id: number;
  name: string;
  position: number;
  badgeSlug: string;
  badgeColor: string;
  levelCap: number | null;
  marks: { groundEffectId: number; count: number }[];
  bossTamer: { npcId: number };
  _count: { players: number };
}): ArenaVenueDto {
  return {
    id: arena.id,
    name: arena.name,
    position: arena.position,
    badge_slug: arena.badgeSlug,
    badge_color: arena.badgeColor,
    level_cap: arena.levelCap,
    marks: arena.marks.map(({ groundEffectId, count }) => ({
      ground_effect_id: groundEffectId,
      count,
    })),
    boss_npc_id: arena.bossTamer.npcId,
    winners: arena._count.players,
  };
}

function toNpcDto(npc: RoomNpc): VenueNpcDto {
  return {
    npc_id: npc.npcId,
    name: npc.name,
    tamer: npc.tamer && {
      island_id: npc.tamer.islandId,
      island_name: npc.islandName,
      creatures: npc.tamer.creatures,
    },
  };
}

const intOr = (value: unknown, fallback: number): number =>
  typeof value === 'number' && Number.isInteger(value) ? value : fallback;

function arenaForm(dto: ArenaFormDto | undefined): ArenaForm {
  if (!dto) throw new BadRequestException(MISSING_ARENA);
  return {
    name: typeof dto.name === 'string' ? dto.name : '',
    position: intOr(dto.position, 0),
    badgeSlug: typeof dto.badge_slug === 'string' ? dto.badge_slug : '',
    badgeColor: typeof dto.badge_color === 'string' ? dto.badge_color : '',
    levelCap: dto.level_cap === null ? null : intOr(dto.level_cap, 0),
    marks: Array.isArray(dto.marks)
      ? dto.marks.map((mark) => ({
          groundEffectId: intOr(mark?.ground_effect_id, 0),
          count: intOr(mark?.count, 0),
        }))
      : [],
    bossNpcId: intOr(dto.boss_npc_id, 0),
  };
}

function leagueForm(dto: LeagueFormDto | undefined): LeagueForm {
  if (!dto) throw new BadRequestException(MISSING_LEAGUE);
  return {
    name: typeof dto.name === 'string' ? dto.name : '',
    requiredBadges: intOr(dto.required_badges, 0),
    members: Array.isArray(dto.members)
      ? dto.members.map((id) => intOr(id, 0))
      : [],
  };
}
