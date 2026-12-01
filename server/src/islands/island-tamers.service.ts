import { ConflictException, Injectable } from '@nestjs/common';
import { arenaOpen } from '../domain/islands/archipelago.js';
import type { ArenaMark } from '../domain/arenas/arena-marks.js';
import { milestonesReached } from '../domain/arenas/milestones.js';
import {
  trainersFirstText,
  trainersLeft,
} from '../domain/arenas/trainers-first.js';
import { itemQuestWrite } from '../quests/item-quests.js';
import type { TamerCreature } from '../domain/tamers/tamers.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  IslandCompletionService,
  type UnlockedIsland,
} from './island-completion.service.js';

export type { UnlockedIsland } from './island-completion.service.js';

export const NO_ISLAND_TAMER = 'Nenhum Domador aqui.';
export const ARENA_LOCKED = 'Essa Arena ainda está trancada.';
export const LEAGUE_VIA_GATE = 'Desafie a Liga pela placa.';

export interface IslandTamer {
  id: number;
  islandId: number;
  name: string;
  size: number;
  team: TamerCreature[];
  /** A Arena de cuja sala o NPC é (arenas-league/02), com a regra da casa. */
  arena: { id: number; levelCap: number | null; marks: ArenaMark[] } | null;
}

export interface WonArena {
  id: number;
  name: string;
  /** A sala da Arena seguinte da ilha, que abre com esta vitória. */
  nextInteriorId: number | null;
}

/** O que a vitória contra um Domador da ilha grava, para a transação do fim da luta. */
export interface GrantedMilestone {
  badges: number;
  coins: number;
  itemId: number | null;
  itemQuantity: number | null;
}

export interface IslandTamerVictory {
  kind: 'first' | 'rematch' | 'arena';
  unlocked: UnlockedIsland | null;
  arena: WonArena | null;
  /** Os marcos de insígnias que esta vitória alcança (arenas-league/03). */
  milestones: GrantedMilestone[];
  writes: Prisma.PrismaPromise<unknown>[];
}

interface ArenaRow {
  id: number;
  position: number;
  name: string;
  interiorId: number;
  bossTamerId: number;
  levelCap: number | null;
  marks: { groundEffectId: number; count: number }[];
}

/** Os Domadores fixos das ilhas do Arquipélago (auralis/04) e as Arenas (05). */
@Injectable()
export class IslandTamersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly completion: IslandCompletionService,
  ) {}

  /**
   * O Domador do NPC, se ele é desta ilha e está posto nela, no mapa publicado
   * ou numa sala dele. Na sala de uma Arena trancada, a luta é recusada.
   */
  async find(
    userId: string,
    islandId: number,
    npcId: number,
  ): Promise<IslandTamer | null> {
    const tamer = await this.prisma.tamer.findUnique({
      where: { npcId },
      select: {
        id: true,
        islandId: true,
        size: true,
        npc: { select: { name: true } },
        leagueOf: { select: { leagueId: true } },
        creatures: {
          orderBy: { position: 'asc' },
          select: { speciesId: true, level: true },
        },
      },
    });
    if (!tamer || tamer.islandId !== islandId || tamer.creatures.length === 0) {
      return null;
    }
    if (tamer.leagueOf) throw new ConflictException(LEAGUE_VIA_GATE);
    const placed = await this.completion.placedNpcs(islandId);
    if (!this.completion.isPlaced(placed, npcId)) return null;
    const rooms = placed.inside.get(npcId) ?? new Set<number>();
    let home: ArenaRow | undefined;
    if (rooms.size > 0) {
      const [arenas, won] = await Promise.all([
        this.arenas(islandId),
        this.wonArenaIds(userId),
      ]);
      const locked = arenas.some(
        (arena) =>
          rooms.has(arena.interiorId) && !arenaOpen(arenas, won, arena.id),
      );
      if (locked) throw new ConflictException(ARENA_LOCKED);
      home = arenas.find((arena) => rooms.has(arena.interiorId));
      if (home?.bossTamerId === tamer.id) {
        const left = await this.trainersLeft(userId, islandId, home, placed);
        if (left > 0) throw new ConflictException(trainersFirstText(left));
      }
    }
    return {
      id: tamer.id,
      islandId,
      name: tamer.npc.name,
      size: tamer.size,
      team: tamer.creatures,
      arena: home
        ? { id: home.id, levelCap: home.levelCap, marks: home.marks }
        : null,
    };
  }

  /**
   * Os Domadores de treino da sala da Arena (os da ilha postos nela, menos o
   * Mestre) que o Domador ainda não venceu (first-arenas/01).
   */
  private async trainersLeft(
    userId: string,
    islandId: number,
    arena: ArenaRow,
    placed: Awaited<ReturnType<IslandCompletionService['placedNpcs']>>,
  ): Promise<number> {
    const tamers = await this.prisma.tamer.findMany({
      where: { islandId, id: { not: arena.bossTamerId } },
      select: { id: true, npcId: true },
    });
    const trainers = tamers
      .filter(({ npcId }) => placed.inside.get(npcId)?.has(arena.interiorId))
      .map(({ id }) => id);
    if (trainers.length === 0) return 0;
    const wins = await this.prisma.playerTamerWin.findMany({
      where: { playerId: userId, tamerId: { in: trainers } },
      select: { tamerId: true },
    });
    return trainersLeft(trainers, new Set(wins.map(({ tamerId }) => tamerId)));
  }

  /** Os NPCs que são Domadores da ilha, de fora e de dentro das salas. */
  async npcIds(islandId: number): Promise<Set<number>> {
    const tamers = await this.prisma.tamer.findMany({
      where: { islandId },
      select: { npcId: true },
    });
    return new Set(tamers.map(({ npcId }) => npcId));
  }

  /** As salas das Arenas que o Domador ainda não pode abrir. */
  async lockedInteriorIds(userId: string, islandId: number): Promise<number[]> {
    const [arenas, won] = await Promise.all([
      this.arenas(islandId),
      this.wonArenaIds(userId),
    ]);
    const open = new Set(
      arenas
        .filter((arena) => arenaOpen(arenas, won, arena.id))
        .map(({ interiorId }) => interiorId),
    );
    return [
      ...new Set(
        arenas
          .map(({ interiorId }) => interiorId)
          .filter((interiorId) => !open.has(interiorId)),
      ),
    ];
  }

  async victory(
    userId: string,
    tamer: Pick<IslandTamer, 'id' | 'islandId'>,
  ): Promise<IslandTamerVictory> {
    const [before, arenas] = await Promise.all([
      this.prisma.playerTamerWin.findUnique({
        where: { playerId_tamerId: { playerId: userId, tamerId: tamer.id } },
        select: { wins: true },
      }),
      this.arenas(tamer.islandId),
    ]);
    const writes: Prisma.PrismaPromise<unknown>[] = [
      this.prisma.playerTamerWin.upsert({
        where: { playerId_tamerId: { playerId: userId, tamerId: tamer.id } },
        create: { playerId: userId, tamerId: tamer.id },
        update: { wins: { increment: 1 } },
      }),
    ];
    if (before) {
      return {
        kind: 'rematch',
        unlocked: null,
        arena: null,
        milestones: [],
        writes,
      };
    }
    const bossOf = arenas.find(({ bossTamerId }) => bossTamerId === tamer.id);
    if (bossOf) {
      writes.push(
        this.prisma.playerArena.upsert({
          where: {
            playerId_arenaId: { playerId: userId, arenaId: bossOf.id },
          },
          create: { playerId: userId, arenaId: bossOf.id },
          update: {},
        }),
      );
    }
    const milestones = bossOf ? await this.milestonesFor(userId) : [];
    writes.push(
      ...milestones.flatMap((milestone) => this.grant(userId, milestone)),
    );
    const unlocked = await this.completion.unlockedBy(userId, tamer.islandId, {
      tamerId: tamer.id,
      arenaId: bossOf?.id,
    });
    if (unlocked) {
      writes.push(
        this.prisma.playerIsland.create({
          data: { playerId: userId, islandId: unlocked.id },
        }),
      );
    }
    return {
      kind: bossOf ? 'arena' : 'first',
      unlocked,
      arena: bossOf ? wonArena(arenas, bossOf) : null,
      milestones: milestones.map(({ badges, coins, itemId, itemQuantity }) => ({
        badges,
        coins,
        itemId,
        itemQuantity,
      })),
      writes,
    };
  }

  /** Os marcos ainda não pagos que a próxima insígnia alcança. */
  private async milestonesFor(userId: string) {
    const [count, all, granted] = await Promise.all([
      this.prisma.playerArena.count({ where: { playerId: userId } }),
      this.prisma.badgeMilestone.findMany(),
      this.prisma.playerBadgeMilestone.findMany({
        where: { playerId: userId },
        select: { milestoneId: true },
      }),
    ]);
    const paid = new Set(granted.map(({ milestoneId }) => milestoneId));
    return milestonesReached(0, count + 1, all).filter(
      ({ id }) => !paid.has(id),
    );
  }

  private grant(
    userId: string,
    milestone: {
      id: number;
      coins: number;
      itemId: number | null;
      itemQuantity: number | null;
    },
  ): Prisma.PrismaPromise<unknown>[] {
    const writes: Prisma.PrismaPromise<unknown>[] = [
      this.prisma.playerBadgeMilestone.create({
        data: { playerId: userId, milestoneId: milestone.id },
      }),
    ];
    if (milestone.coins > 0) {
      writes.push(
        this.prisma.player.update({
          where: { id: userId },
          data: { coins: { increment: milestone.coins } },
        }),
      );
    }
    if (milestone.itemId !== null && milestone.itemQuantity !== null) {
      const { itemId, itemQuantity: quantity } = milestone;
      writes.push(
        this.prisma.inventoryItem.upsert({
          where: { playerId_itemId: { playerId: userId, itemId } },
          create: { playerId: userId, itemId, quantity },
          update: { quantity: { increment: quantity } },
        }),
        itemQuestWrite(this.prisma, userId, itemId, quantity),
      );
    }
    return writes;
  }

  private arenas(islandId: number): Promise<ArenaRow[]> {
    return this.prisma.arena.findMany({
      where: { islandId },
      orderBy: { position: 'asc' },
      select: {
        id: true,
        position: true,
        name: true,
        interiorId: true,
        bossTamerId: true,
        levelCap: true,
        marks: { select: { groundEffectId: true, count: true } },
      },
    });
  }

  private async wonArenaIds(userId: string): Promise<Set<number>> {
    const rows = await this.prisma.playerArena.findMany({
      where: { playerId: userId },
      select: { arenaId: true },
    });
    return new Set(rows.map(({ arenaId }) => arenaId));
  }
}

function wonArena(arenas: ArenaRow[], arena: ArenaRow): WonArena {
  const next = arenas.find(({ position }) => position > arena.position);
  return {
    id: arena.id,
    name: arena.name,
    nextInteriorId: next?.interiorId ?? null,
  };
}
