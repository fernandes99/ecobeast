import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { playOut } from './support/board-play.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// A Liga (arenas-league/04). Cria e apaga uma ilha com a sala da Liga, os 5 Domadores,
// uma Arena por insígnia e a Liga.

const RUVO = 1;
const BASE_ORDER = 960_000;
// A rota pega a Liga de menor id: a do teste nasce com o id negativo, abaixo da do dono.
let nextLeagueId = -(Date.now() % 1_000_000) - 1_000;

interface FightBody {
  battle: {
    phase: string;
    result: string | null;
    queue: { position: number }[];
  };
  tamer_progress: { xp_gained: number } | null;
  league: { next_position: number | null; champion: boolean } | null;
}

function floorOf(width: number, height: number) {
  const tiles = [];
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      tiles.push({
        layer: 'floor',
        x,
        y,
        sheet: 'walls_floor',
        col: 4,
        row: 9,
      });
    }
  }
  return tiles;
}

describe('A Liga (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let owner: string;
  let house: number;
  const editor = randomUUID();
  const islands: number[] = [];
  const rooms: number[] = [];
  const npcs: number[] = [];
  const users: string[] = [];
  const leagues: number[] = [];

  const editorCall = (method: 'post' | 'put', path: string) =>
    request(app.getHttpServer())
      [method](`/v1/editor${path}`)
      .set('Authorization', `Bearer ${owner}`);

  async function npc(name: string): Promise<number> {
    const { id } = await prisma.npc.create({
      data: {
        slug: `zz_test_league_${randomUUID().slice(0, 8)}`,
        name,
        description: 'Teste.',
        sprite: 'ruvo',
      },
    });
    npcs.push(id);
    return id;
  }

  async function room(npcIds: number[]): Promise<number> {
    const created = await editorCall('post', '/interiors')
      .send({ name: 'Liga e2e', width: 8, height: 6 })
      .expect(201);
    const id = (created.body as { id: number }).id;
    rooms.push(id);
    await editorCall('put', `/interiors/${id}`)
      .send({
        name: 'Liga e2e',
        width: 8,
        height: 6,
        door: { x: 4, y: 5 },
        tiles: floorOf(8, 6),
        objects: [],
        blocks: [],
        npcs: npcIds.map((npc_id, index) => ({
          npc_id,
          x: 1 + index,
          y: 1,
          dialogue: 'Lute!',
          action_type_id: null,
        })),
      })
      .expect(200);
    return id;
  }

  async function island(roomIds: number[]): Promise<number> {
    const tiles = [];
    for (let q = -2; q <= 2; q++) {
      for (let r = -2; r <= 2; r++) {
        if (Math.abs(q + r) <= 2) {
          tiles.push({ q, r, biome: 'temperate', height: 1, variant: 1 });
        }
      }
    }
    const response = await editorCall('post', '/islands')
      .send({
        name: 'Liga e2e',
        start: { q: 0, r: 0 },
        tiles,
        actions: [],
        areas: [],
        props: roomIds.map((interior_id, index) => ({
          prop_type_id: house,
          q: [1, -1, 2, -2][index],
          r: 0,
          dx: 0,
          dy: 0,
          variant: 1,
          mirrored: false,
          block: [],
          interior_id,
        })),
      })
      .expect(201);
    const id = (response.body as { id: number }).id;
    islands.push(id);
    await editorCall('post', `/islands/${id}/publish`).expect(200);
    await prisma.island.update({
      where: { id },
      data: { archipelagoOrder: BASE_ORDER + islands.length },
    });
    return id;
  }

  async function tamer(npcId: number, islandId: number, level = 2) {
    return prisma.tamer.create({
      data: {
        npcId,
        islandId,
        countsForUnlock: false,
        creatures: { create: [{ position: 1, speciesId: RUVO, level }] },
      },
    });
  }

  async function setUp() {
    const names = [
      'Guardião 1',
      'Guardião 2',
      'Guardião 3',
      'Guardião 4',
      'Campeão',
    ];
    const members = [];
    for (const name of names) members.push(await npc(name));
    const badgeBoss = await npc('Mestre');
    const leagueRoom = await room(members);
    const arenaRoom = await room([badgeBoss]);
    const home = await island([leagueRoom, arenaRoom]);
    const tamers = [];
    for (const member of members) tamers.push(await tamer(member, home));
    const boss = await tamer(badgeBoss, home);
    const arena = await prisma.arena.create({
      data: {
        islandId: home,
        position: 1,
        name: 'Arena da Liga',
        interiorId: arenaRoom,
        bossTamerId: boss.id,
      },
    });
    const league = await prisma.league.create({
      data: {
        id: nextLeagueId--,
        name: 'Liga e2e',
        interiorId: leagueRoom,
        requiredBadges: 2,
        members: {
          create: tamers.map(({ id }, index) => ({
            position: index + 1,
            tamerId: id,
          })),
        },
      },
    });
    leagues.push(league.id);
    return { home, members, tamers, arena, league, leagueRoom };
  }

  async function player() {
    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    const http = () => request(app.getHttpServer());
    await http().post('/v1/me').set(auth).send({}).expect(201);
    await http()
      .post('/v1/me/starter')
      .set(auth)
      .send({ species_id: RUVO })
      .expect(200);
    await prisma.creatureInstance.updateMany({
      where: { playerId: id },
      data: { level: 100, currentHp: 300 },
    });
    const act = async (body: object) =>
      (
        await http()
          .post('/v1/me/board-battle/action')
          .set(auth)
          .send(body)
          .expect(200)
      ).body as FightBody;
    const fight = () => http().post('/v1/me/league/fight').set(auth).send({});
    return {
      id,
      auth,
      act,
      fight,
      play: async () =>
        (await playOut(
          act as never,
          (await fight().expect(201)).body as never,
        )) as FightBody,
      run: () => prisma.playerLeagueRun.findUnique({ where: { playerId: id } }),
    };
  }

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({
      tokenVerifier: tokens.verifier,
      env: { MAP_EDITOR_USER_IDS: [editor] },
    });
    owner = await tokens.sign(editor);
    house = (
      await prisma.propType.findUniqueOrThrow({ where: { slug: 'big_house' } })
    ).id;
  });

  afterAll(async () => {
    await prisma.league.deleteMany({ where: { id: { in: leagues } } });
    await prisma.island.deleteMany({ where: { id: { in: islands } } });
    await prisma.interior.deleteMany({ where: { id: { in: rooms } } });
    await prisma.tamer.deleteMany({ where: { npcId: { in: npcs } } });
    await prisma.npc.deleteMany({ where: { id: { in: npcs } } });
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('a maratona: trancada, a tentativa, o que encerra, o Campeão e a revanche', async () => {
    const { home, members, arena, league, leagueRoom } = await setUp();
    const me = await player();
    await prisma.playerIsland.create({
      data: { playerId: me.id, islandId: home },
    });
    await prisma.playerArena.create({
      data: { playerId: me.id, arenaId: arena.id },
    });

    expect((await me.fight().expect(409)).body.message).toBe(
      'A Liga ainda está trancada.',
    );

    const extra = await prisma.arena.create({
      data: {
        islandId: home,
        position: 2,
        name: 'Arena extra',
        interiorId: await room([]),
        bossTamerId: (await tamer(await npc('Extra'), home)).id,
      },
    });
    await prisma.playerArena.create({
      data: { playerId: me.id, arenaId: extra.id },
    });

    const first = await me.play();
    expect(first.battle.result).toBe('victory');
    expect(first.league).toEqual({ next_position: 2, champion: false });
    expect((await me.run())?.nextPosition).toBe(2);

    await request(app.getHttpServer())
      .post('/v1/me/heal')
      .set(me.auth)
      .expect(200);
    expect(await me.run()).toBeNull();

    await me.play();
    const party = await prisma.creatureInstance.findMany({
      where: { playerId: me.id, location: 'party' },
    });
    await request(app.getHttpServer())
      .post('/v1/me/team/order')
      .set(me.auth)
      .send({ uids: party.map(({ uid }) => uid) })
      .expect(200);
    await request(app.getHttpServer())
      .post('/v1/me/exploration')
      .set(me.auth)
      .send({ island_id: home })
      .expect(201);
    expect((await me.run())?.nextPosition).toBe(2);

    const gate = (
      await request(app.getHttpServer())
        .get(`/v1/me/interiors/${leagueRoom}/gate`)
        .set(me.auth)
        .expect(200)
    ).body as {
      kind: string;
      members: unknown[];
      run: { next_position: number };
    };
    expect(gate.kind).toBe('league');
    expect(gate.members).toHaveLength(5);
    expect(gate.run).toEqual({ next_position: 2 });
    const viaIsland = await request(app.getHttpServer())
      .post('/v1/me/board-battle/island-tamer')
      .set(me.auth)
      .send({ npc_id: members[1] })
      .expect(409);
    expect(viaIsland.body.message).toBe('Desafie a Liga pela placa.');

    const xpSource = await prisma.tamerXpSource.findUniqueOrThrow({
      where: { slug: 'league_champion' },
    });
    let last = first;
    for (let position = 2; position <= 5; position++) last = await me.play();
    expect(last.league).toEqual({ next_position: null, champion: true });
    expect(last.tamer_progress!.xp_gained).toBeGreaterThanOrEqual(
      xpSource.amount,
    );
    expect(await me.run()).toBeNull();
    const wins = await prisma.playerLeagueWin.findMany({
      where: { playerId: me.id },
    });
    expect(wins).toHaveLength(1);
    expect(wins[0]!.team).toEqual([{ species_id: RUVO, level: 100 }]);

    await prisma.playerLeagueRun.create({
      data: { playerId: me.id, leagueId: league.id, nextPosition: 5 },
    });
    const again = await me.play();
    expect(again.league?.champion).toBe(true);
    expect(again.tamer_progress!.xp_gained).toBeLessThan(xpSource.amount);
    expect(
      await prisma.playerLeagueWin.count({ where: { playerId: me.id } }),
    ).toBe(2);
  }, 300_000);

  it('a derrota e o Desistir apagam a tentativa', async () => {
    const { home, tamers, arena } = await setUp();
    const me = await player();
    await prisma.playerIsland.create({
      data: { playerId: me.id, islandId: home },
    });
    await prisma.playerArena.create({
      data: { playerId: me.id, arenaId: arena.id },
    });
    await prisma.league.updateMany({
      where: { id: { in: leagues.slice(-1) } },
      data: { requiredBadges: 1 },
    });

    await prisma.tamerCreature.updateMany({
      where: { tamerId: tamers[0]!.id },
      data: { level: 100 },
    });
    await prisma.creatureInstance.updateMany({
      where: { playerId: me.id },
      data: { level: 2, currentHp: 1 },
    });
    const lost = await me.play();
    expect(lost.battle.result).toBe('defeat');
    expect(lost.league).toEqual({ next_position: null, champion: false });
    expect(await me.run()).toBeNull();

    await prisma.playerLeagueRun.create({
      data: { playerId: me.id, leagueId: leagues.at(-1)!, nextPosition: 3 },
    });
    await request(app.getHttpServer())
      .post('/v1/me/league/abandon')
      .set(me.auth)
      .expect(204);
    expect(await me.run()).toBeNull();
  }, 180_000);

  it('a luta largada no meio conta como derrota, e o que sobra dela não vale', async () => {
    const { home, arena, league, leagueRoom } = await setUp();
    const me = await player();
    await prisma.playerIsland.create({
      data: { playerId: me.id, islandId: home },
    });
    await prisma.playerArena.create({
      data: { playerId: me.id, arenaId: arena.id },
    });
    await prisma.league.update({
      where: { id: league.id },
      data: { requiredBadges: 1 },
    });
    const http = () => request(app.getHttpServer());

    await prisma.playerLeagueRun.create({
      data: { playerId: me.id, leagueId: league.id, nextPosition: 3 },
    });
    const meBefore = (await http().get('/v1/me').set(me.auth).expect(200))
      .body as { player: { league_run: number | null } };
    expect(meBefore.player.league_run).toBe(3);
    await me.fight().expect(201);
    expect(await me.run()).toMatchObject({ nextPosition: 3, fighting: true });
    const meDuring = (await http().get('/v1/me').set(me.auth).expect(200))
      .body as { player: { league_run: number | null } };
    expect(meDuring.player.league_run).toBeNull();
    const gate = (
      await http()
        .get(`/v1/me/interiors/${leagueRoom}/gate`)
        .set(me.auth)
        .expect(200)
    ).body as { run: unknown };
    expect(gate.run).toBeNull();

    await me.fight().expect(201);
    expect(await me.run()).toMatchObject({ nextPosition: 1, fighting: true });

    await http().post('/v1/me/league/abandon').set(me.auth).expect(204);
    expect(await me.run()).toBeNull();
    await http()
      .post('/v1/me/board-battle/action')
      .set(me.auth)
      .send({ position: 1, action: { type: 'wait' } })
      .expect(404);

    await prisma.playerLeagueRun.create({
      data: { playerId: me.id, leagueId: league.id, nextPosition: 5 },
    });
    const started = (await me.fight().expect(201)).body as never;
    await prisma.playerLeagueRun.deleteMany({ where: { playerId: me.id } });
    const leftover = (await playOut(me.act as never, started)) as FightBody;
    expect(leftover.battle.result).toBe('victory');
    expect(leftover.league).toBeNull();
    expect(
      await prisma.playerLeagueWin.count({ where: { playerId: me.id } }),
    ).toBe(0);
  }, 300_000);

  it('trazer, guardar e outra luta encerram a tentativa', async () => {
    const { league } = await setUp();
    const me = await player();
    const http = () => request(app.getHttpServer());
    const starter = await prisma.creatureInstance.findFirstOrThrow({
      where: { playerId: me.id },
      include: { stats: true, skills: true },
    });
    const stored = await prisma.creatureInstance.create({
      data: {
        playerId: me.id,
        speciesId: starter.speciesId,
        level: starter.level,
        currentXp: starter.currentXp,
        currentHp: starter.currentHp,
        temperamentId: starter.temperamentId,
        traitId: starter.traitId,
        gender: starter.gender,
        bond: starter.bond,
        originalPlayerId: me.id,
        caughtAt: starter.caughtAt,
        location: 'storage',
        partySlot: null,
        stats: {
          create: starter.stats.map(({ statId, genes, trainingPoints }) => ({
            statId,
            genes,
            trainingPoints,
          })),
        },
        skills: {
          create: starter.skills.map(({ slot, skillId, currentPp }) => ({
            slot,
            skillId,
            currentPp,
          })),
        },
      },
    });
    const newRun = () =>
      prisma.playerLeagueRun.create({
        data: { playerId: me.id, leagueId: league.id, nextPosition: 2 },
      });

    await newRun();
    await http()
      .post('/v1/me/team/bring')
      .set(me.auth)
      .send({ uid: stored.uid })
      .expect(200);
    expect(await me.run()).toBeNull();

    await newRun();
    await http()
      .post('/v1/me/team/store')
      .set(me.auth)
      .send({ uid: stored.uid })
      .expect(200);
    expect(await me.run()).toBeNull();

    await newRun();
    await http()
      .post('/v1/me/board-battle/challenge')
      .set(me.auth)
      .send({})
      .expect(201);
    expect(await me.run()).toBeNull();
  }, 180_000);
});
