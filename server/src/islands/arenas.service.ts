import { Injectable } from '@nestjs/common';
import {
  badgeCase,
  LEAGUE_BADGES,
  SECRET_SLOTS,
} from '../domain/arenas/badges.js';
import {
  arenaDifficulty,
  type Band,
  type RatedCreature,
} from '../domain/arenas/difficulty.js';
import { LEAGUE_SIZE } from '../domain/arenas/league.js';
import { levelCapBlockers } from '../domain/arenas/level-cap.js';
import { arenaOpen } from '../domain/islands/archipelago.js';
import { calculateStats } from '../domain/rules/stat-calculator.js';
import type { StatBlock, StatSlug } from '../domain/rules/types.js';
import { CREATURE_INCLUDE, creatureStats } from '../player/player.mapper.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { ArchipelagoService } from './archipelago.service.js';
import type { BadgesDto, GateDto, LeagueDto } from './arenas.dto.js';

/** O Mestre é avaliado com os Genes do meio da faixa e sem Treino nem Temperamento. */
const MASTER_GENES = 15;
const NEUTRAL = { increasedStat: 'hp', decreasedStat: 'hp' } as const;

const ELEMENTS = {
  elements: { select: { elementId: true }, orderBy: { slot: 'asc' } },
} as const;

@Injectable()
export class ArenasService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly archipelago: ArchipelagoService,
  ) {}

  async badgeCount(userId: string): Promise<number> {
    return this.prisma.playerArena.count({ where: { playerId: userId } });
  }

  async badgesOf(userId: string): Promise<BadgesDto> {
    const [islands, locked, arenas, won] = await Promise.all([
      this.archipelago.publishedIslands(),
      this.archipelago.lockedIds(userId),
      this.prisma.arena.findMany({
        select: {
          id: true,
          islandId: true,
          position: true,
          name: true,
          badgeSlug: true,
          badgeColor: true,
          bossTamer: {
            select: {
              creatures: {
                orderBy: { position: 'asc' },
                select: { speciesId: true, level: true },
              },
            },
          },
        },
      }),
      this.prisma.playerArena.findMany({
        where: { playerId: userId },
        select: { arenaId: true },
      }),
    ]);
    const entries = badgeCase(
      arenas,
      islands.map((island) => ({ ...island, open: !locked.has(island.id) })),
      new Set(won.map(({ arenaId }) => arenaId)),
    );
    const [party, milestones, granted] = await Promise.all([
      this.partyOf(userId),
      this.prisma.badgeMilestone.findMany({ orderBy: { badges: 'asc' } }),
      this.prisma.playerBadgeMilestone.findMany({
        where: { playerId: userId },
        select: { milestoneId: true },
      }),
    ]);
    const paid = new Set(granted.map(({ milestoneId }) => milestoneId));
    const teams = new Map(
      arenas.map(({ id, bossTamer }) => [id, bossTamer.creatures]),
    );
    const rated = await Promise.all(
      entries.map((entry) =>
        entry.won || entry.name === null || party.length === 0
          ? null
          : this.rating(party, teams.get(entry.id) ?? []),
      ),
    );
    return {
      badges: won.length,
      league_badges: LEAGUE_BADGES,
      secret_slots: SECRET_SLOTS,
      arenas: entries.map((entry, index) => ({
        id: entry.id,
        name: entry.name,
        island_name: entry.islandName,
        badge_slug: entry.badgeSlug,
        badge_color: entry.badgeColor,
        won: entry.won,
        rating: rated[index] ?? null,
      })),
      milestones: milestones.map((milestone) => ({
        badges: milestone.badges,
        coins: milestone.coins,
        item_id: milestone.itemId,
        item_quantity: milestone.itemQuantity,
        granted: paid.has(milestone.id),
      })),
      league: await this.leagueOf(userId),
    };
  }

  /** A placa da porta (arenas-league/02): a regra, a avaliação e quem barra. */
  async gate(userId: string, interiorId: number): Promise<GateDto> {
    const arena = await this.prisma.arena.findFirst({
      where: { interiorId },
      orderBy: { id: 'asc' },
      select: {
        id: true,
        islandId: true,
        name: true,
        badgeSlug: true,
        badgeColor: true,
        levelCap: true,
        marks: { select: { groundEffectId: true, count: true } },
        bossTamer: {
          select: {
            size: true,
            creatures: {
              orderBy: { position: 'asc' },
              select: { speciesId: true, level: true },
            },
          },
        },
      },
    });
    if (!arena) {
      const league = await this.prisma.league.findUnique({
        where: { interiorId },
        select: { id: true },
      });
      return league
        ? { kind: 'league', ...(await this.leagueOf(userId, league.id)) }
        : { kind: null };
    }
    const [siblings, won, party] = await Promise.all([
      this.prisma.arena.findMany({
        where: { islandId: arena.islandId },
        select: { id: true, position: true },
      }),
      this.wonIds(userId),
      this.partyOf(userId),
    ]);
    const blockers = levelCapBlockers(
      party.map(({ uid, speciesId, level, currentHp }) => ({
        id: uid,
        speciesId,
        level,
        fainted: currentHp === 0,
      })),
      arena.levelCap,
    );
    return {
      kind: 'arena',
      name: arena.name,
      badge_slug: arena.badgeSlug,
      badge_color: arena.badgeColor,
      size: arena.bossTamer.size,
      level_cap: arena.levelCap,
      marks: arena.marks.map(({ groundEffectId, count }) => ({
        ground_effect_id: groundEffectId,
        count,
      })),
      locked: !arenaOpen(siblings, won, arena.id),
      won: won.has(arena.id),
      rating: await this.rating(party, arena.bossTamer.creatures),
      blockers: blockers.map(({ id, speciesId, level }) => ({
        creature_id: id,
        species_id: speciesId,
        level,
      })),
    };
  }

  /** A Liga para o Domador (arenas-league/04): os 5, a tentativa e o Hall da Fama. */
  async leagueOf(userId: string, leagueId?: number): Promise<LeagueDto | null> {
    const league = await this.prisma.league.findFirst({
      where: leagueId ? { id: leagueId } : {},
      orderBy: { id: 'asc' },
      select: {
        id: true,
        name: true,
        requiredBadges: true,
        members: {
          orderBy: { position: 'asc' },
          select: {
            position: true,
            tamer: {
              select: {
                npcId: true,
                npc: { select: { name: true } },
                creatures: {
                  orderBy: { position: 'asc' },
                  select: { speciesId: true, level: true },
                },
              },
            },
          },
        },
      },
    });
    if (!league) return null;
    const [badges, run, wins, party] = await Promise.all([
      this.badgeCount(userId),
      this.prisma.playerLeagueRun.findUnique({
        where: { playerId: userId },
        select: { leagueId: true, nextPosition: true, fighting: true },
      }),
      this.prisma.playerLeagueWin.findMany({
        where: { playerId: userId, leagueId: league.id },
        orderBy: { wonAt: 'desc' },
        select: { wonAt: true, team: true },
      }),
      this.partyOf(userId),
    ]);
    const champion = league.members.find(
      ({ position }) => position === LEAGUE_SIZE,
    );
    return {
      name: league.name,
      badges,
      required_badges: league.requiredBadges,
      locked: badges < league.requiredBadges,
      ready:
        league.members.length >= LEAGUE_SIZE &&
        league.members.every(({ tamer }) => tamer.creatures.length > 0),
      members: league.members.map(({ position, tamer }) => ({
        position,
        npc_id: tamer.npcId,
        name: tamer.npc.name,
      })),
      run:
        run && run.leagueId === league.id && !run.fighting
          ? { next_position: run.nextPosition }
          : null,
      rating:
        champion && party.length > 0
          ? await this.rating(party, champion.tamer.creatures)
          : null,
      champion: wins.length > 0,
      wins: wins.map(({ wonAt, team }) => ({
        won_at: wonAt.toISOString(),
        team: team as { species_id: number; level: number }[],
      })),
    };
  }

  /** A avaliação da equipe do Domador contra uma equipe de Domador NPC. */
  async rating(
    party: Awaited<ReturnType<ArenasService['partyOf']>>,
    opponents: { speciesId: number; level: number }[],
  ): Promise<{ slug: string; name: string; color: string }> {
    const [bands, efficacy, species] = await Promise.all([
      this.prisma.difficultyBand.findMany(),
      this.prisma.elementEfficacy.findMany(),
      this.prisma.species.findMany({
        where: { id: { in: opponents.map(({ speciesId }) => speciesId) } },
        select: {
          id: true,
          ...ELEMENTS,
          stats: {
            select: { baseValue: true, stat: { select: { slug: true } } },
          },
        },
      }),
    ]);
    const byId = new Map(species.map((row) => [row.id, row]));
    const master: RatedCreature[] = opponents.flatMap(
      ({ speciesId, level }) => {
        const row = byId.get(speciesId);
        if (!row) return [];
        const base = block(
          row.stats.map(({ stat, baseValue }) => [stat.slug, baseValue]),
        );
        const genes = block(
          row.stats.map(({ stat }) => [stat.slug, MASTER_GENES]),
        );
        const training = block(row.stats.map(({ stat }) => [stat.slug, 0]));
        return [
          {
            stats: calculateStats(base, genes, training, level, NEUTRAL),
            elementIds: row.elements.map(({ elementId }) => elementId),
            fainted: false,
          },
        ];
      },
    );
    const mine: RatedCreature[] = party.map((row) => ({
      stats: creatureStats(row),
      elementIds: row.species.elements.map(({ elementId }) => elementId),
      fainted: row.currentHp === 0,
    }));
    const band = arenaDifficulty(
      mine,
      master,
      new Map(
        efficacy.map((row) => [
          `${row.attackerElementId}:${row.defenderElementId}`,
          row.multiplier,
        ]),
      ),
      bands as Band[],
    );
    return { slug: band.slug, name: band.name, color: band.color };
  }

  partyOf(userId: string) {
    return this.prisma.creatureInstance.findMany({
      where: { playerId: userId, location: 'party' },
      orderBy: { partySlot: 'asc' },
      include: {
        ...CREATURE_INCLUDE,
        species: {
          select: { ...CREATURE_INCLUDE.species.select, ...ELEMENTS },
        },
      },
    });
  }

  private async wonIds(userId: string): Promise<Set<number>> {
    const rows = await this.prisma.playerArena.findMany({
      where: { playerId: userId },
      select: { arenaId: true },
    });
    return new Set(rows.map(({ arenaId }) => arenaId));
  }
}

function block(entries: [string, number][]): StatBlock {
  return Object.fromEntries(entries) as Record<StatSlug, number>;
}
