import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { loadBattleCatalog } from '../battle/battle-catalog.js';
import {
  BattleRecordsService,
  type BattleFinish,
  type Enemy,
  type EnemyChoice,
  type Team,
} from '../battle/battle-records.service.js';
import { NO_CHALLENGER } from '../battle/battle.dto.js';
import { NO_BATTLE } from '../battle/battle.dto.js';
import {
  BattleStore,
  type BattleTamer,
  type WildCreature,
} from '../battle/battle.store.js';
import { CodexService } from '../codex/codex.service.js';
import { secureRandom } from '../common/secure-random.js';
import { Env } from '../config/env.js';
import type {
  BattleEvent,
  BattleWeather,
  Opponent,
} from '../domain/battle/types.js';
import { dayPhaseAt, minuteOfDay } from '../domain/world-clock/world-clock.js';
import { WeatherService } from '../weather/weather.service.js';
import { enemySpeciesEntered } from '../domain/codex/codex.js';
import { NO_SEEN, type SeenResult } from '../codex/codex.service.js';
import {
  applyBoardVez,
  startBoardBattle,
} from '../domain/board/board-engine.js';
import {
  type ArenaMark,
  arenaMarkCells,
} from '../domain/arenas/arena-marks.js';
import { LEAGUE_SIZE } from '../domain/arenas/league.js';
import { levelCapBlockers } from '../domain/arenas/level-cap.js';
import { rollBoard } from '../domain/board/board.js';
import { loadTamerBoosts } from '../inventory/tamer-items.service.js';
import {
  fieldBoard,
  type RoomField,
  roomFieldOf,
} from '../domain/board/room-field.js';
import { borrowedTeam, lentTeam } from '../domain/board/skill-test.js';
import type { BoardInput, BoardState } from '../domain/board/types.js';
import type { HexCoord } from '../domain/exploration/hex.js';
import { rollChallenger, type TamerCreature } from '../domain/tamers/tamers.js';
import { PARTY_SIZE } from '../domain/team/party.js';
import { minGenesTotal } from '../domain/rules/genes.js';
import {
  loadSpawnSpecies,
  loadTamerTexts,
  partyAverageLevel,
} from '../exploration/spawn-data.js';
import {
  IslandTamersService,
  NO_ISLAND_TAMER,
} from '../islands/island-tamers.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  EnergyService,
  toEnergyView,
  type EnergyView,
} from '../energy/energy.service.js';
import type { RankedResultDto } from '../ranked/ranked.dto.js';
import { RankedService } from '../ranked/ranked.service.js';
import { RANKED_TEAM_SIZE } from '../domain/ranked/glory.js';
import {
  INVALID_SKILL_TEST,
  type BoardBattleResponseDto,
} from './board-battle.dto.js';
import { toBoardBattleDto } from './board-battle.mapper.js';

const NOT_FINISHED: BattleFinish = {
  capturedTo: null,
  progression: [],
  registeredSpeciesIds: [],
  tamerProgress: null,
  islandUnlocked: null,
  arenaWon: null,
  milestones: [],
  league: null,
};

function toResponse(
  state: BoardState,
  events: BattleEvent[],
  tamer: BattleTamer | null,
  {
    capturedTo,
    progression,
    registeredSpeciesIds,
    tamerProgress,
    islandUnlocked,
    arenaWon,
    milestones,
    league,
  }: BattleFinish = NOT_FINISHED,
  ranked: RankedResultDto | null = null,
  energy: EnergyView | null = null,
): BoardBattleResponseDto {
  return {
    ranked,
    energy: energy?.energy ?? null,
    energy_next_at: energy?.energy_next_at ?? null,
    battle: toBoardBattleDto(state, tamer),
    events,
    captured_to: capturedTo,
    spawn_id: null,
    tamer_id: null,
    progression,
    registered_species_ids: registeredSpeciesIds,
    discovered_species_ids: [],
    codex_seen_count: null,
    tamer_progress: tamerProgress,
    island_unlocked: islandUnlocked,
    arena_won: arenaWon && {
      id: arenaWon.id,
      name: arenaWon.name,
      next_interior_id: arenaWon.nextInteriorId,
    },
    league: league && {
      next_position: league.nextPosition,
      champion: league.champion,
    },
    milestones: milestones.map((milestone) => ({
      badges: milestone.badges,
      coins: milestone.coins,
      item_id: milestone.itemId,
      item_quantity: milestone.itemQuantity,
    })),
  };
}

export const LEAGUE_LOCKED = 'A Liga ainda está trancada.';
export const LEAGUE_NOT_READY = 'Monte a Liga no painel antes.';

export const overLevelCap = (name: string, cap: number) =>
  `${name} passa do nível máximo desta Arena (${cap}).`;

interface BeginOptions {
  godMode?: boolean;
  /** Gasta a energia de uma luta antes de começar (energy/01). */
  spendsEnergy?: boolean;
  slots?: number;
  opponent?: Opponent;
  tamer?: BattleTamer | null;
  sandbox?: boolean;
  /** Sem ela, vale o `sandbox`: o teste de Técnica não gasta PP. */
  freeSkills?: boolean;
  idleEnemies?: boolean;
  arenaMarks?: ArenaMark[];
  ranked?: { matchId: string } | null;
  /** A sala com campo de luta, que dá o tabuleiro fixo (arena-field/01). */
  room?: RoomPlace | null;
  /** O tempo preso no começo, só nas lutas de Explorar (weather/04). */
  weather?: BattleWeather | null;
}

interface RoomPlace {
  interiorId: number;
  field: RoomField;
}

const FIELD_SELECT = {
  id: true,
  fieldColumns: true,
  fieldRows: true,
  fieldX: true,
  fieldY: true,
  fieldSlab: true,
} as const;

function roomPlaceOf(
  interior: { id: number } & Parameters<typeof roomFieldOf>[0],
): RoomPlace | null {
  const field = roomFieldOf(interior);
  return field && { interiorId: interior.id, field };
}

/** O inimigo sem `creature` é o Ecobeast vivo de outro jogador, que não se captura. */
type BeginEnemy = Pick<Enemy, 'combatant'> & Partial<WildCreature>;

export interface SkillTest {
  skillId: number;
  speciesId: number;
  enemySpeciesId: number;
  level: number;
  enemyIdle: boolean;
  slots: number;
}

function withSeen(
  response: BoardBattleResponseDto,
  seen: SeenResult,
): BoardBattleResponseDto {
  return {
    ...response,
    discovered_species_ids: seen.discovered,
    codex_seen_count: seen.seenCount,
  };
}

@Injectable()
export class BoardBattleService {
  private readonly logger = new Logger(BoardBattleService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly store: BattleStore,
    private readonly records: BattleRecordsService,
    private readonly codex: CodexService,
    private readonly config: ConfigService<Env, true>,
    private readonly islandTamers: IslandTamersService,
    private readonly ranked: RankedService,
    private readonly weather: WeatherService,
    private readonly energy: EnergyService,
  ) {}

  async start(
    userId: string,
    choices: EnemyChoice[],
    slots = 1,
    lent?: EnemyChoice[],
  ): Promise<BoardBattleResponseDto> {
    this.requireTestBattle();
    const enemies = await this.records.createEnemies(choices);
    if (!lent) {
      const team = await this.records.loadTeam(userId);
      return this.begin(userId, team, enemies, { slots });
    }
    const users = await this.records.createEnemies(lent);
    const team: Team = {
      creatures: lentTeam(users.map(({ combatant }) => combatant)),
      bag: [],
      coins: 0,
    };
    return this.begin(userId, team, enemies, {
      slots,
      sandbox: true,
      freeSkills: false,
    });
  }

  /**
   * A luta de teste da Técnica (skill-test/01): um Ecobeast emprestado, fora da
   * equipe, contra o oponente pedido. Nada dela é gravado.
   */
  async startSkillTest(
    userId: string,
    test: SkillTest,
  ): Promise<BoardBattleResponseDto> {
    this.requireTestBattle();
    const skill = await this.prisma.skill.findUnique({
      where: { id: test.skillId },
      select: { id: true, maxPp: true },
    });
    if (!skill) throw new BadRequestException(INVALID_SKILL_TEST);
    const create = (speciesId: number) =>
      Array.from({ length: test.slots }, () =>
        this.records.createEnemy(speciesId, test.level),
      );
    const [users, enemies] = await Promise.all([
      Promise.all(create(test.speciesId)),
      Promise.all(create(test.enemySpeciesId)),
    ]).catch((error: unknown) => {
      if (error instanceof BadRequestException) {
        throw new BadRequestException(INVALID_SKILL_TEST);
      }
      throw error;
    });
    const team: Team = {
      creatures: borrowedTeam(
        users.map(({ combatant }) => combatant),
        skill,
      ),
      bag: [],
      coins: 0,
    };
    return this.begin(userId, team, enemies, {
      slots: test.slots,
      sandbox: true,
      idleEnemies: test.enemyIdle,
    });
  }

  async startWild(
    userId: string,
    position: HexCoord,
    god = false,
    debugWeatherId: number | null = null,
    hostileSpawnId: number | null = null,
  ): Promise<BoardBattleResponseDto> {
    const godMode = this.godMode(god);
    if (!godMode) await this.energy.requireBattle(userId);
    const team = await this.records.loadTeam(userId);
    const spawn =
      hostileSpawnId === null
        ? this.records.takeSpawn(userId, position)
        : this.records.takeHostile(userId, position, hostileSpawnId);
    const owned = await this.prisma.creatureInstance.count({
      where: { playerId: userId },
    });
    const enemy = await this.records.createEnemy(
      spawn.speciesId,
      spawn.level,
      minGenesTotal(owned),
    );
    return {
      ...(await this.begin(userId, team, [enemy], {
        godMode,
        spendsEnergy: !godMode,
        weather: await this.exploreWeather(userId, debugWeatherId),
      })),
      spawn_id: spawn.id,
    };
  }

  async startTamer(
    userId: string,
    position: HexCoord,
    god = false,
    debugWeatherId: number | null = null,
  ): Promise<BoardBattleResponseDto> {
    const godMode = this.godMode(god);
    if (!godMode) await this.energy.requireBattle(userId);
    const team = await this.records.loadTeam(userId);
    const tamer = this.records.takeTamer(userId, position);
    const enemies = await this.tamerTeam(tamer.team);
    return {
      ...(await this.begin(userId, team, enemies, {
        godMode,
        spendsEnergy: !godMode,
        weather: await this.exploreWeather(userId, debugWeatherId),
        slots: tamer.size,
        opponent: 'tamer',
        tamer: { nameId: tamer.nameId, source: 'map' },
      })),
      tamer_id: tamer.id,
    };
  }

  /** O Domador fixo de um NPC da ilha explorada (auralis/04). */
  async startIslandTamer(
    userId: string,
    npcId: number,
    god = false,
    debugWeatherId: number | null = null,
  ): Promise<BoardBattleResponseDto> {
    const godMode = this.godMode(god);
    if (!godMode) await this.energy.requireBattle(userId);
    const team = await this.records.loadTeam(userId);
    const islandId = this.records.currentIslandId(userId);
    const tamer =
      islandId === null
        ? null
        : await this.islandTamers.find(userId, islandId, npcId);
    if (!tamer) throw new ConflictException(NO_ISLAND_TAMER);
    await this.checkLevelCap(team, tamer.arena?.levelCap ?? null);
    const enemies = await this.tamerTeam(tamer.team);
    const room = await this.npcRoom(npcId);
    return this.begin(userId, team, enemies, {
      godMode,
      spendsEnergy: !godMode,
      weather: room ? null : await this.exploreWeather(userId, debugWeatherId),
      slots: tamer.size,
      opponent: 'tamer',
      tamer: {
        nameId: 0,
        source: 'island',
        name: tamer.name,
        islandTamer: {
          id: tamer.id,
          islandId: tamer.islandId,
          levelCap: tamer.arena?.levelCap ?? null,
        },
      },
      arenaMarks: tamer.arena?.marks ?? [],
      room,
    });
  }

  /** A sala com campo onde o NPC do Domador está posto, a primeira pelo id (arena-field/01). */
  private async npcRoom(npcId: number): Promise<RoomPlace | null> {
    const placed = await this.prisma.interiorNpc.findFirst({
      where: { npcId },
      orderBy: { id: 'asc' },
      select: { interior: { select: FIELD_SELECT } },
    });
    return placed ? roomPlaceOf(placed.interior) : null;
  }

  /** A luta do membro da vez da Liga, criando a tentativa (arenas-league/04). */
  async startLeague(
    userId: string,
    god = false,
  ): Promise<BoardBattleResponseDto> {
    const team = await this.records.loadTeam(userId);
    const league = await this.prisma.league.findFirst({
      orderBy: { id: 'asc' },
      select: {
        id: true,
        requiredBadges: true,
        interior: { select: FIELD_SELECT },
        members: {
          orderBy: { position: 'asc' },
          select: {
            position: true,
            tamer: {
              select: {
                id: true,
                islandId: true,
                size: true,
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
    if (
      !league ||
      league.members.length < LEAGUE_SIZE ||
      league.members.some(({ tamer }) => tamer.creatures.length === 0)
    ) {
      throw new ConflictException(LEAGUE_NOT_READY);
    }
    const badges = await this.prisma.playerArena.count({
      where: { playerId: userId },
    });
    if (badges < league.requiredBadges) {
      throw new ConflictException(LEAGUE_LOCKED);
    }
    const run = await this.claimLeagueRun(userId, league.id);
    const member =
      league.members.find(({ position }) => position === run.nextPosition) ??
      league.members[0]!;
    try {
      const enemies = await this.tamerTeam(member.tamer.creatures);
      return await this.begin(userId, team, enemies, {
        godMode: this.godMode(god),
        slots: member.tamer.size,
        opponent: 'tamer',
        tamer: {
          nameId: 0,
          source: 'league',
          name: member.tamer.npc.name,
          islandTamer: {
            id: member.tamer.id,
            islandId: member.tamer.islandId,
            league: { leagueId: league.id, position: member.position },
          },
        },
        room: roomPlaceOf(league.interior),
      });
    } catch (error) {
      await this.prisma.playerLeagueRun.updateMany({
        where: { playerId: userId },
        data: { fighting: false },
      });
      throw error;
    }
  }

  /**
   * Marca a luta da vez como começada. Uma tentativa já marcada é de uma luta que não
   * terminou (o app fechou ou a luta expirou): conta como derrota, e a Liga recomeça do 1.
   */
  private async claimLeagueRun(
    userId: string,
    leagueId: number,
  ): Promise<{ nextPosition: number }> {
    const [claimed] = await this.prisma.playerLeagueRun.updateManyAndReturn({
      where: { playerId: userId, fighting: false },
      data: { fighting: true },
      select: { nextPosition: true },
    });
    if (claimed) return claimed;
    await this.prisma.playerLeagueRun.deleteMany({
      where: { playerId: userId },
    });
    return this.prisma.playerLeagueRun.create({
      data: { playerId: userId, leagueId, fighting: true },
      select: { nextPosition: true },
    });
  }

  async abandonLeague(userId: string): Promise<void> {
    if (this.store.get(userId)?.tamer?.source === 'league') {
      this.store.delete(userId);
    }
    await this.prisma.playerLeagueRun.deleteMany({
      where: { playerId: userId },
    });
  }

  async startChallenge(userId: string): Promise<BoardBattleResponseDto> {
    await this.energy.requireBattle(userId);
    const team = await this.records.loadTeam(userId);
    const [species, texts, teamAverage] = await Promise.all([
      loadSpawnSpecies(this.prisma),
      loadTamerTexts(this.prisma),
      partyAverageLevel(this.prisma, userId),
    ]);
    const tamer = rollChallenger(
      species,
      teamAverage ?? 1,
      texts,
      secureRandom,
    );
    if (!tamer) throw new ConflictException(NO_CHALLENGER);
    const enemies = await this.tamerTeam(tamer.team);
    return this.begin(userId, team, enemies, {
      spendsEnergy: true,
      slots: tamer.size,
      opponent: 'tamer',
      tamer: { nameId: tamer.nameId, source: 'challenge' },
    });
  }

  /** A luta competitiva da busca em aberto (competitive/02, RF-06 a RF-11). */
  async startRanked(userId: string): Promise<BoardBattleResponseDto> {
    const plan = await this.ranked.startBattle(userId);
    try {
      const enemies: BeginEnemy[] = plan.enemies
        ? plan.enemies.map((combatant) => ({ combatant }))
        : await this.records.createEnemies(plan.generated);
      return await this.begin(
        userId,
        { creatures: plan.player, bag: [], coins: 0 },
        enemies,
        {
          slots: RANKED_TEAM_SIZE,
          opponent: 'tamer',
          tamer: { nameId: 0, source: 'ranked', name: plan.opponentName },
          ranked: { matchId: plan.matchId },
        },
      );
    } catch (error) {
      await this.ranked.cancelStart(plan.matchId);
      throw error;
    }
  }

  private async finishRanked(
    userId: string,
    matchId: string,
    state: BoardState,
    events: BattleEvent[],
    tamer: BattleTamer | null,
  ): Promise<BoardBattleResponseDto> {
    const result = await this.ranked.finish(
      userId,
      matchId,
      state.result === 'victory',
    );
    return toResponse(state, events, tamer, NOT_FINISHED, result);
  }

  async act(
    userId: string,
    input: BoardInput,
  ): Promise<BoardBattleResponseDto> {
    const battle = this.store.get(userId);
    if (!battle) {
      throw new NotFoundException(NO_BATTLE);
    }
    const tamer = battle.tamer ?? null;
    const outcome = applyBoardVez(
      battle.state as BoardState,
      input,
      battle.catalog,
      secureRandom,
    );
    if ('error' in outcome) throw new BadRequestException(outcome.error);

    if (outcome.state.phase !== 'ended') {
      this.store.set(userId, { ...battle, state: outcome.state });
      const seen =
        battle.sandbox || battle.ranked
          ? NO_SEEN
          : await this.recordSeen(userId, outcome.events);
      return withSeen(toResponse(outcome.state, outcome.events, tamer), seen);
    }
    this.store.delete(userId);
    if (battle.sandbox) return toResponse(outcome.state, outcome.events, tamer);
    if (battle.ranked) {
      return this.finishRanked(
        userId,
        battle.ranked.matchId,
        outcome.state,
        outcome.events,
        tamer,
      );
    }
    const seen = await this.recordSeen(userId, outcome.events);
    const finish = await this.finish(
      userId,
      outcome.state,
      battle.wilds,
      tamer,
    );
    return withSeen(
      toResponse(
        outcome.state,
        outcome.events,
        tamer,
        finish,
        null,
        toEnergyView(await this.energy.read(userId)),
      ),
      seen,
    );
  }

  /**
   * O Bestiário (.specs/codex/01-codex-records.md, RF-04): quem do lado inimigo
   * entrou em campo nesta resposta fica visto. Vem depois de a luta ser
   * guardada, e uma falha aqui não atrapalha a luta.
   */
  private async recordSeen(
    userId: string,
    events: BattleEvent[],
  ): Promise<SeenResult> {
    try {
      return await this.codex.recordSeen(userId, enemySpeciesEntered(events));
    } catch (error) {
      this.logger.error('Não deu para gravar o visto no Bestiário.', error);
      return NO_SEEN;
    }
  }

  private requireTestBattle(): void {
    if (!this.config.get('ENABLE_TEST_BATTLE', { infer: true })) {
      throw new NotFoundException('Rota não encontrada.');
    }
  }

  /**
   * O tempo que aparece no hexágono do Domador agora (weather/04), ou o pedido pela
   * depuração com `ENABLE_TEST_BATTLE` ligada. Fora de uma exploração, nenhum.
   */
  private async exploreWeather(
    userId: string,
    debugWeatherId: number | null,
  ): Promise<BattleWeather | null> {
    const biome = this.records.weatherBiomeAt(userId);
    if (biome === null) return null;
    const now = Date.now();
    let row;
    if (debugWeatherId !== null && this.godMode(true)) {
      row = (await this.weather.table()).weathers.get(debugWeatherId) ?? null;
    } else {
      const phases = await this.prisma.dayPhase.findMany();
      const phase = dayPhaseAt(minuteOfDay(now), phases);
      row = await this.weather.shownAt(now, biome, phase.slug);
    }
    return (
      row && {
        id: row.id,
        elementId: row.elementId,
        bonusPercent: row.bonusPercent,
      }
    );
  }

  private godMode(requested: boolean): boolean {
    return requested && this.config.get('ENABLE_TEST_BATTLE', { infer: true });
  }

  private async checkLevelCap(team: Team, cap: number | null): Promise<void> {
    const [blocker] = levelCapBlockers(
      team.creatures.map((creature) => ({
        id: creature.creatureUid ?? '',
        speciesId: creature.speciesId,
        level: creature.level,
        fainted: creature.currentHp === 0,
      })),
      cap,
    );
    if (!blocker) return;
    const species = await this.prisma.species.findUnique({
      where: { id: blocker.speciesId },
      select: { name: true },
    });
    throw new ConflictException(overLevelCap(species?.name ?? '?', cap!));
  }

  private tamerTeam(team: TamerCreature[]): Promise<Enemy[]> {
    return this.records.createEnemies(
      team.map(({ speciesId, level }) => ({ speciesId, level })),
    );
  }

  private async finish(
    userId: string,
    state: BoardState,
    wilds: WildCreature[],
    tamer: BattleTamer | null,
  ): Promise<BattleFinish> {
    const finish = await this.records.finish(
      userId,
      state,
      wilds,
      tamer?.islandTamer ?? null,
    );
    if (
      state.result === 'defeat' &&
      (tamer?.source === 'map' ||
        tamer?.source === 'island' ||
        tamer?.source === 'league')
    ) {
      this.records.endExploration(userId);
    }
    return finish;
  }

  private async begin(
    userId: string,
    team: Team,
    enemies: BeginEnemy[],
    {
      godMode = false,
      spendsEnergy = false,
      slots = 1,
      opponent = 'wild',
      tamer = null,
      sandbox = false,
      freeSkills = sandbox,
      idleEnemies = false,
      arenaMarks = [],
      ranked = null,
      room = null,
      weather = null,
    }: BeginOptions = {},
  ): Promise<BoardBattleResponseDto> {
    // Logo antes da luta: as conferências de cada rota já passaram e não gastam nada.
    const spent = spendsEnergy
      ? toEnergyView(await this.energy.spendBattle(userId))
      : null;
    if (!sandbox && tamer?.source !== 'league') {
      await this.prisma.playerLeagueRun.deleteMany({
        where: { playerId: userId },
      });
    }
    const catalog = { ...(await loadBattleCatalog(this.prisma)), weather };
    const board = room
      ? fieldBoard(room.field, room.interiorId)
      : rollBoard(slots, secureRandom);
    const standing = team.creatures.filter(
      (creature) => creature.currentHp > 0,
    ).length;
    const sides = { player: Math.min(slots, standing), enemy: slots };
    const { state, events } = startBoardBattle(
      team.creatures,
      enemies.map(({ combatant }) => combatant),
      catalog,
      secureRandom,
      team.bag,
      {
        godMode,
        coins: team.coins,
        slots: sides,
        partyFree: sandbox || ranked ? 0 : PARTY_SIZE - team.creatures.length,
        opponent,
        board,
        freeSkills,
        idleEnemies,
        noRewards: sandbox || ranked !== null,
        marks: arenaMarkCells(board, arenaMarks, secureRandom, sides),
        tamerBoosts: await loadTamerBoosts(this.prisma, userId),
      },
    );
    state.weather = weather;
    const wilds = enemies.flatMap(({ creature, statIds }) =>
      creature && statIds ? [{ creature, statIds }] : [],
    );
    // Os inimigos podem jogar antes e acabar com a luta já na abertura: o fim
    // é gravado aqui, e não fica luta nenhuma, nem a anterior.
    if (state.phase === 'ended') {
      this.store.delete(userId);
      if (sandbox) return toResponse(state, events, tamer);
      if (ranked) {
        return this.finishRanked(userId, ranked.matchId, state, events, tamer);
      }
      const seen = await this.recordSeen(userId, events);
      const finish = await this.finish(userId, state, wilds, tamer);
      return withSeen(
        toResponse(
          state,
          events,
          tamer,
          finish,
          null,
          toEnergyView(await this.energy.read(userId)),
        ),
        seen,
      );
    }
    this.store.set(userId, {
      state,
      catalog,
      wilds,
      tamer,
      sandbox,
      ...(ranked && { ranked }),
    });
    const seen =
      sandbox || ranked ? NO_SEEN : await this.recordSeen(userId, events);
    return withSeen(
      toResponse(state, events, tamer, NOT_FINISHED, null, spent),
      seen,
    );
  }
}
