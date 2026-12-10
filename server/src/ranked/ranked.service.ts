import {
  BadRequestException,
  ConflictException,
  Injectable,
} from '@nestjs/common';
import {
  BATTLE_PLAYER_INCLUDE,
  type BattleCreatureRow,
  toCombatant,
} from '../battle/battle.mapper.js';
import { BattleStore } from '../battle/battle.store.js';
import { secureRandom } from '../common/secure-random.js';
import type { Combatant } from '../domain/battle/types.js';
import {
  divisionOf,
  type DivisionPlace,
  type DivisionRow,
} from '../domain/ranked/division.js';
import {
  applyGlory,
  defaultTeam,
  gloryResult,
  MATCH_BANDS,
  matchStake,
  pickOpponent,
  RANKED_TEAM_SIZE,
  shadowTeam,
} from '../domain/ranked/glory.js';
import { loadSpawnSpecies } from '../exploration/spawn-data.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  INVALID_TEAM,
  type RankedCreatureDto,
  type RankedDivisionDto,
  type RankedHistoryEntryDto,
  type RankedLeaderboardResponseDto,
  type RankedMatchResponseDto,
  type RankedProfileDto,
  type RankedResultDto,
} from './ranked.dto.js';
import { refreshTeamLevelSum } from './team-level.js';

export const NEED_THREE = 'Precisa de 3 Ecobeasts.';
export const NO_PROFILE = 'Abra a tela de Batalha antes.';
export const MATCH_OPEN = 'Termine a batalha antes.';
export const TEAM_INCOMPLETE = 'Monte o seu time de batalha.';
export const NO_PENDING = 'Busque uma batalha antes.';
export const NO_FIGHT = 'Nenhuma batalha em andamento.';

const HISTORY_SIZE = 30;
const LEADERBOARD_SIZE = 50;
const RECENT_OPPONENTS = 3;
const CANDIDATES = 10;
const INT_MIN = -2147483648;
const INT_MAX = 2147483647;
const DEFAULT_NAME = 'Domador';

type Tx = Prisma.TransactionClient;

interface TeamEntry {
  species_id: number;
  level: number;
}

const RANKED_CREATURE_INCLUDE = {
  ...BATTLE_PLAYER_INCLUDE.creatures.include,
  skills: {
    orderBy: { slot: 'asc' },
    include: { skill: { select: { maxPp: true } } },
  },
} satisfies Prisma.CreatureInstanceInclude;

/** A luta competitiva pronta para o tabuleiro (competitive/02, RF-06 a RF-08). */
export interface RankedBattlePlan {
  matchId: string;
  opponentName: string;
  player: Combatant[];
  /** Os 3 do defensor como estão agora, ou nulo para criar pelo `generated`. */
  enemies: Combatant[] | null;
  generated: { speciesId: number; level: number }[];
}

interface Candidate {
  player_id: string;
  glory: number;
  name: string;
}

@Injectable()
export class RankedService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly battles: BattleStore,
  ) {}

  async profile(userId: string): Promise<RankedProfileDto> {
    const existing = await this.prisma.rankedProfile.findUnique({
      where: { playerId: userId },
    });
    if (!existing) await this.createProfile(userId);
    return this.readProfile(userId);
  }

  async saveTeam(userId: string, uids: string[]): Promise<RankedProfileDto> {
    if (new Set(uids).size !== RANKED_TEAM_SIZE) {
      throw new BadRequestException(INVALID_TEAM);
    }
    const profile = await this.prisma.rankedProfile.findUnique({
      where: { playerId: userId },
    });
    if (!profile) throw new ConflictException(NO_PROFILE);
    if (await this.openMatch(this.prisma, userId)) {
      throw new ConflictException(MATCH_OPEN);
    }
    const owned = await this.prisma.creatureInstance.count({
      where: { playerId: userId, uid: { in: uids } },
    });
    if (owned !== RANKED_TEAM_SIZE) throw new BadRequestException(INVALID_TEAM);
    await this.prisma.$transaction([
      this.prisma.rankedTeamSlot.deleteMany({ where: { playerId: userId } }),
      this.prisma.rankedTeamSlot.createMany({
        data: uids.map((creatureUid, index) => ({
          playerId: userId,
          slot: index + 1,
          creatureUid,
        })),
      }),
      refreshTeamLevelSum(this.prisma, userId),
    ]);
    return this.readProfile(userId);
  }

  /** A busca (competitive/02, RF-01 a RF-05). */
  async match(userId: string): Promise<RankedMatchResponseDto> {
    const [species, names, divisions] = await Promise.all([
      loadSpawnSpecies(this.prisma),
      this.prisma.npcTamerName.findMany({ select: { name: true } }),
      this.divisions(this.prisma),
    ]);
    const match = await this.prisma.$transaction(async (tx) => {
      const profile = await this.lockProfile(tx, userId);
      if (!profile || profile.teamLevelSum === null) {
        throw new ConflictException(TEAM_INCOMPLETE);
      }
      const open = await this.openMatch(tx, userId);
      if (open?.state === 'pending') return open;
      if (open) {
        await this.close(tx, open.id, false, divisions);
        this.discardBattle(userId, open.id);
      }
      const attacker = await tx.rankedProfile.findUniqueOrThrow({
        where: { playerId: userId },
      });
      const attackerTeam = await this.teamOf(tx, userId);
      const opponent = await this.findOpponent(
        tx,
        userId,
        attacker.glory,
        attacker.teamLevelSum!,
      );
      const player = await tx.player.findUniqueOrThrow({
        where: { id: userId },
        select: { name: true },
      });
      const base = {
        attackerId: userId,
        attackerName: player.name || DEFAULT_NAME,
        attackerGlory: attacker.glory,
        attackerTeam: attackerTeam as unknown as Prisma.InputJsonValue,
      };
      if (opponent) {
        return tx.rankedMatch.create({
          data: {
            ...base,
            defenderId: opponent.player_id,
            isShadow: false,
            defenderName: opponent.name || DEFAULT_NAME,
            defenderGlory: opponent.glory,
            defenderTeam: (await this.teamOf(
              tx,
              opponent.player_id,
            )) as unknown as Prisma.InputJsonValue,
          },
        });
      }
      const shadow = shadowTeam(
        attackerTeam.map((entry) => entry.level),
        species.map((entry) => entry.speciesId),
        secureRandom,
      );
      const name =
        names[Math.floor(secureRandom() * names.length)]?.name ?? DEFAULT_NAME;
      return tx.rankedMatch.create({
        data: {
          ...base,
          defenderId: null,
          isShadow: true,
          defenderName: name,
          defenderGlory: attacker.glory,
          defenderTeam: shadow.map(({ speciesId, level }) => ({
            species_id: speciesId,
            level,
          })),
        },
      });
    });
    return {
      match_id: match.id,
      opponent: {
        name: match.defenderName,
        glory: match.defenderGlory,
        is_shadow: match.isShadow,
        team: match.defenderTeam as unknown as RankedCreatureDto[],
      },
      stake: matchStake(
        match.attackerGlory,
        match.defenderGlory,
        divisionOf(match.attackerGlory, divisions).lossPercent,
      ),
    };
  }

  /** Passa a `pending` a `fighting` e monta os dois lados (competitive/02, RF-06). */
  async startBattle(userId: string): Promise<RankedBattlePlan> {
    const match = await this.prisma.rankedMatch.findFirst({
      where: { attackerId: userId, state: 'pending' },
    });
    if (!match) throw new ConflictException(NO_PENDING);
    const player = await this.freshTeam(userId);
    if (!player) throw new ConflictException(TEAM_INCOMPLETE);
    const live =
      match.isShadow || !match.defenderId
        ? null
        : await this.freshTeam(match.defenderId);
    const enemies = live?.map((combatant) => ({
      ...combatant,
      creatureUid: null,
    }));
    const { count } = await this.prisma.rankedMatch.updateMany({
      where: { id: match.id, state: 'pending' },
      data: { state: 'fighting' },
    });
    if (count === 0) throw new ConflictException(NO_PENDING);
    return {
      matchId: match.id,
      opponentName: match.defenderName,
      player,
      enemies: enemies ?? null,
      generated: (match.defenderTeam as unknown as TeamEntry[]).map(
        ({ species_id, level }) => ({ speciesId: species_id, level }),
      ),
    };
  }

  /** A luta não começou: volta a `pending`, sem contar derrota. */
  async cancelStart(matchId: string): Promise<void> {
    await this.prisma.rankedMatch.updateMany({
      where: { id: matchId, state: 'fighting' },
      data: { state: 'pending' },
    });
  }

  /** O fim da luta competitiva (competitive/02, RF-12). */
  async finish(
    userId: string,
    matchId: string,
    won: boolean,
  ): Promise<RankedResultDto> {
    const divisions = await this.divisions(this.prisma);
    return this.prisma.$transaction(async (tx) => {
      const owned = await tx.rankedMatch.count({
        where: { id: matchId, attackerId: userId },
      });
      if (owned === 0) throw new ConflictException(NO_FIGHT);
      return this.close(tx, matchId, won, divisions);
    });
  }

  async forfeit(userId: string): Promise<RankedResultDto> {
    const divisions = await this.divisions(this.prisma);
    const result = await this.prisma.$transaction(async (tx) => {
      const match = await tx.rankedMatch.findFirst({
        where: { attackerId: userId, state: 'fighting' },
        select: { id: true },
      });
      if (!match) throw new ConflictException(NO_FIGHT);
      const closed = await this.close(tx, match.id, false, divisions);
      return { closed, matchId: match.id };
    });
    this.discardBattle(userId, result.matchId);
    return result.closed;
  }

  async history(userId: string): Promise<RankedHistoryEntryDto[]> {
    const rows = await this.prisma.rankedMatch.findMany({
      where: {
        state: 'done',
        OR: [{ attackerId: userId }, { defenderId: userId }],
      },
      orderBy: { finishedAt: 'desc' },
      take: HISTORY_SIZE,
    });
    await this.prisma.rankedProfile.updateMany({
      where: { playerId: userId },
      data: { defensesSeenAt: new Date() },
    });
    return rows.map((row) => {
      const attack = row.attackerId === userId;
      return {
        id: row.id,
        side: attack ? 'attack' : 'defense',
        opponent_name: attack ? row.defenderName : row.attackerName,
        is_shadow: attack && row.isShadow,
        won: attack ? row.attackerWon === true : row.attackerWon === false,
        glory_delta: (attack ? row.attackerDelta : row.defenderDelta) ?? 0,
        my_team: (attack
          ? row.attackerTeam
          : row.defenderTeam) as unknown as RankedCreatureDto[],
        opponent_team: (attack
          ? row.defenderTeam
          : row.attackerTeam) as unknown as RankedCreatureDto[],
        finished_at: (row.finishedAt ?? row.createdAt).toISOString(),
      };
    });
  }

  /** O ranking (ranked-ladder/02): os 50 primeiros e a posição de quem pede. */
  async leaderboard(userId: string): Promise<RankedLeaderboardResponseDto> {
    const [top, mine, divisions] = await Promise.all([
      this.prisma.$queryRaw<Candidate[]>`
        SELECT profile."player_id", profile."glory", player."name"
        FROM "ecobeasts"."ranked_profiles" profile
        JOIN "ecobeasts"."players" player ON player."id" = profile."player_id"
        WHERE profile."team_level_sum" IS NOT NULL
        ORDER BY profile."glory" DESC, profile."player_id"
        LIMIT ${LEADERBOARD_SIZE}`,
      this.prisma.rankedProfile.findUnique({ where: { playerId: userId } }),
      this.divisions(this.prisma),
    ]);
    const slots = await this.prisma.rankedTeamSlot.findMany({
      where: { playerId: { in: top.map((row) => row.player_id) } },
      orderBy: { slot: 'asc' },
      select: {
        playerId: true,
        creature: { select: { speciesId: true, level: true } },
      },
    });
    const entries = top.map((row, index) => {
      const first = top.findIndex((other) => other.glory === row.glory);
      return {
        position: (first === -1 ? index : first) + 1,
        name: row.name || DEFAULT_NAME,
        glory: row.glory,
        ...divisionDto(divisionOf(row.glory, divisions)),
        team: slots
          .filter((slot) => slot.playerId === row.player_id)
          .map(({ creature }) => ({
            species_id: creature.speciesId,
            level: creature.level,
          })),
        is_me: row.player_id === userId,
      };
    });
    if (!mine || mine.teamLevelSum === null) return { entries, me: null };
    const [above, ahead] = await Promise.all([
      this.prisma.rankedProfile.count({
        where: { teamLevelSum: { not: null }, glory: { gt: mine.glory } },
      }),
      this.prisma.rankedProfile.findFirst({
        where: { teamLevelSum: { not: null }, glory: { gt: mine.glory } },
        orderBy: [{ glory: 'asc' }, { playerId: 'asc' }],
        select: { glory: true, player: { select: { name: true } } },
      }),
    ]);
    return {
      entries,
      me: {
        position: above + 1,
        glory: mine.glory,
        ...divisionDto(divisionOf(mine.glory, divisions)),
        ahead: ahead
          ? { name: ahead.player.name || DEFAULT_NAME, glory: ahead.glory }
          : null,
      },
    };
  }

  private async createProfile(userId: string): Promise<void> {
    const creatures = await this.prisma.creatureInstance.findMany({
      where: { playerId: userId },
      select: { uid: true, location: true, partySlot: true, caughtAt: true },
    });
    const team = defaultTeam(creatures);
    if (!team) throw new ConflictException(NEED_THREE);
    await this.prisma.$transaction([
      this.prisma.rankedProfile.upsert({
        where: { playerId: userId },
        create: { playerId: userId },
        update: {},
      }),
      this.prisma.rankedTeamSlot.createMany({
        data: team.map((creatureUid, index) => ({
          playerId: userId,
          slot: index + 1,
          creatureUid,
        })),
        skipDuplicates: true,
      }),
      refreshTeamLevelSum(this.prisma, userId),
    ]);
  }

  private async readProfile(userId: string): Promise<RankedProfileDto> {
    const profile = await this.prisma.rankedProfile.findUniqueOrThrow({
      where: { playerId: userId },
    });
    const [slots, unseen, attacksWon, defensesHeld, divisions] =
      await Promise.all([
        this.prisma.rankedTeamSlot.findMany({
          where: { playerId: userId },
          orderBy: { slot: 'asc' },
          select: {
            slot: true,
            creatureUid: true,
            creature: { select: { speciesId: true, level: true } },
          },
        }),
        this.prisma.rankedMatch.count({
          where: {
            defenderId: userId,
            state: 'done',
            finishedAt: { gt: profile.defensesSeenAt },
          },
        }),
        this.prisma.rankedMatch.count({
          where: { attackerId: userId, state: 'done', attackerWon: true },
        }),
        this.prisma.rankedMatch.count({
          where: { defenderId: userId, state: 'done', attackerWon: false },
        }),
        this.divisions(this.prisma),
      ]);
    const place = divisionOf(profile.glory, divisions);
    return {
      glory: profile.glory,
      team: slots.map(({ slot, creatureUid, creature }) => ({
        slot,
        creature_uid: creatureUid,
        species_id: creature.speciesId,
        level: creature.level,
      })),
      team_level_average:
        profile.teamLevelSum === null
          ? null
          : Math.round((profile.teamLevelSum / RANKED_TEAM_SIZE) * 10) / 10,
      team_complete: profile.teamLevelSum !== null,
      unseen_defenses: unseen,
      wins: attacksWon + defensesHeld,
      defenses_held: defensesHeld,
      division: {
        ...divisionDto(place),
        step_min: place.stepMin,
        next_glory: place.nextGlory,
      },
    };
  }

  private openMatch(tx: Pick<Tx, 'rankedMatch'>, userId: string) {
    return tx.rankedMatch.findFirst({
      where: { attackerId: userId, state: { in: ['pending', 'fighting'] } },
    });
  }

  private async lockProfile(tx: Tx, userId: string) {
    const rows = await tx.$queryRaw<{ team_level_sum: number | null }[]>`
      SELECT "team_level_sum" FROM "ecobeasts"."ranked_profiles"
      WHERE "player_id" = ${userId}::uuid
      FOR UPDATE`;
    const row = rows[0];
    return row ? { teamLevelSum: row.team_level_sum } : null;
  }

  private async teamOf(tx: Tx, playerId: string): Promise<TeamEntry[]> {
    const slots = await tx.rankedTeamSlot.findMany({
      where: { playerId },
      orderBy: { slot: 'asc' },
      select: { creature: { select: { speciesId: true, level: true } } },
    });
    return slots.map(({ creature }) => ({
      species_id: creature.speciesId,
      level: creature.level,
    }));
  }

  private async findOpponent(
    tx: Tx,
    userId: string,
    glory: number,
    levelSum: number,
  ): Promise<Candidate | null> {
    const recent = await tx.rankedMatch.findMany({
      where: { attackerId: userId, state: 'done' },
      orderBy: { finishedAt: 'desc' },
      take: RECENT_OPPONENTS,
      select: { defenderId: true },
    });
    const excluded = [
      userId,
      ...recent.flatMap(({ defenderId }) => (defenderId ? [defenderId] : [])),
    ];
    for (const band of MATCH_BANDS) {
      const [gloryMin, gloryMax] = bounds(glory, band.glory);
      const [sumMin, sumMax] = bounds(levelSum, band.levelSum);
      const candidates = await tx.$queryRaw<Candidate[]>`
        SELECT profile."player_id", profile."glory", player."name"
        FROM "ecobeasts"."ranked_profiles" AS profile
        JOIN "ecobeasts"."players" AS player ON player."id" = profile."player_id"
        WHERE profile."team_level_sum" IS NOT NULL
          AND NOT (profile."player_id" = ANY(${excluded}::uuid[]))
          AND profile."glory" BETWEEN ${gloryMin} AND ${gloryMax}
          AND profile."team_level_sum" BETWEEN ${sumMin} AND ${sumMax}
        ORDER BY abs(profile."glory" - ${glory}), profile."player_id"
        LIMIT ${CANDIDATES}`;
      const picked = pickOpponent(candidates, secureRandom);
      if (picked) return picked;
    }
    return null;
  }

  /** Fecha uma luta `fighting` com a Glória dos dois; outra luta não muda. */
  private async close(
    tx: Tx,
    matchId: string,
    won: boolean,
    divisions: readonly DivisionRow[],
  ): Promise<RankedResultDto> {
    const match = await tx.rankedMatch.findUniqueOrThrow({
      where: { id: matchId },
    });
    const attackerId = match.attackerId;
    const attacker = attackerId
      ? await tx.rankedProfile.findUnique({ where: { playerId: attackerId } })
      : null;
    if (match.state !== 'fighting' || !attacker) {
      return resultDto(
        match.attackerWon === true,
        match.attackerDelta ?? 0,
        attacker?.glory ?? 0,
        divisions,
      );
    }
    const defender =
      match.defenderId && !match.isShadow
        ? await tx.rankedProfile.findUnique({
            where: { playerId: match.defenderId },
          })
        : null;
    // A conta usa a Glória da busca, para valer o que o VS mostrou.
    const { attackerDelta, defenderDelta } = gloryResult(
      match.attackerGlory,
      match.defenderGlory,
      won,
      match.isShadow,
      {
        attacker: divisionOf(match.attackerGlory, divisions).lossPercent,
        defender: divisionOf(defender?.glory ?? 0, divisions).lossPercent,
      },
    );
    const attackerGlory = applyGlory(attacker.glory, attackerDelta);
    const defenderGlory = defender
      ? applyGlory(defender.glory, defenderDelta)
      : null;
    await tx.rankedProfile.update({
      where: { playerId: attacker.playerId },
      data: { glory: attackerGlory },
    });
    if (defender && defenderGlory !== null) {
      await tx.rankedProfile.update({
        where: { playerId: defender.playerId },
        data: { glory: defenderGlory },
      });
    }
    await tx.rankedMatch.update({
      where: { id: matchId },
      data: {
        state: 'done',
        attackerWon: won,
        attackerDelta: attackerGlory - attacker.glory,
        defenderDelta: defender ? defenderGlory! - defender.glory : 0,
        finishedAt: new Date(),
      },
    });
    return resultDto(
      won,
      attackerGlory - attacker.glory,
      attackerGlory,
      divisions,
    );
  }

  private divisions(db: Pick<Tx, 'rankedDivision'>): Promise<DivisionRow[]> {
    return db.rankedDivision.findMany({
      orderBy: { minGlory: 'asc' },
      select: { id: true, minGlory: true, stepGlory: true, lossPercent: true },
    });
  }

  /** O time de batalha com o HP e o PP cheios e sem estado; nulo sem os 3. */
  private async freshTeam(playerId: string): Promise<Combatant[] | null> {
    const slots = await this.prisma.rankedTeamSlot.findMany({
      where: { playerId },
      orderBy: { slot: 'asc' },
      select: { creature: { include: RANKED_CREATURE_INCLUDE } },
    });
    if (slots.length !== RANKED_TEAM_SIZE) return null;
    return slots.map(({ creature }) => {
      const combatant = toCombatant(creature as unknown as BattleCreatureRow);
      const maxPp = new Map(
        creature.skills.map(({ skillId, skill }) => [skillId, skill.maxPp]),
      );
      return {
        ...combatant,
        currentHp: combatant.stats.hp,
        statusSlug: null,
        skills: combatant.skills.map((skill) => ({
          skillId: skill.skillId,
          currentPp: maxPp.get(skill.skillId) ?? skill.currentPp,
        })),
      };
    });
  }

  private discardBattle(userId: string, matchId: string): void {
    if (this.battles.get(userId)?.ranked?.matchId === matchId) {
      this.battles.delete(userId);
    }
  }
}

function bounds(center: number, band: number): [number, number] {
  if (!Number.isFinite(band)) return [INT_MIN, INT_MAX];
  return [center - band, center + band];
}

function divisionDto(place: DivisionPlace): RankedDivisionDto {
  return { division_id: place.divisionId, step: place.step };
}

function resultDto(
  won: boolean,
  delta: number,
  glory: number,
  divisions: readonly DivisionRow[],
): RankedResultDto {
  return {
    won,
    glory_delta: delta,
    glory,
    division_before: divisionDto(divisionOf(glory - delta, divisions)),
    division: divisionDto(divisionOf(glory, divisions)),
  };
}
