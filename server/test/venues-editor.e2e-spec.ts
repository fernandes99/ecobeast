import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// A janela Arena / Liga do F2 (arena-editor/01). Cria e apaga as ilhas, as salas, os NPCs,
// os Domadores, as Arenas e a Liga.

const RUVO = 1;
const BASE_ORDER = 970_000;

interface VenueBody {
  kind: 'none' | 'arena' | 'league';
  arena: {
    id: number;
    name: string;
    position: number;
    badge_slug: string;
    badge_color: string;
    level_cap: number | null;
    marks: { ground_effect_id: number; count: number }[];
    boss_npc_id: number;
    winners: number;
  } | null;
  league: {
    id: number;
    name: string;
    required_badges: number;
    members: number[];
    winners: number;
    runs: number;
  } | null;
  other_league: { name: string } | null;
  positions: { id: number; position: number; name: string }[];
  other_arena: { name: string; island_name: string } | null;
  orphans: { id: number; name: string; winners: number }[];
  npcs: {
    npc_id: number;
    name: string;
    tamer: { island_id: number; island_name: string; creatures: number } | null;
  }[];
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

describe('A janela Arena / Liga do editor (e2e)', () => {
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

  const call = (method: 'get' | 'post' | 'put', path: string) =>
    request(app.getHttpServer())
      [method](`/v1/editor${path}`)
      .set('Authorization', `Bearer ${owner}`);

  async function npc(name: string): Promise<number> {
    const { id } = await prisma.npc.create({
      data: {
        slug: `zz_test_venue_${randomUUID().slice(0, 8)}`,
        name,
        description: 'Teste.',
        sprite: 'ruvo',
      },
    });
    npcs.push(id);
    return id;
  }

  async function room(npcIds: number[]): Promise<number> {
    const created = await call('post', '/interiors')
      .send({ name: 'Sala e2e', width: 8, height: 6 })
      .expect(201);
    const id = (created.body as { id: number }).id;
    rooms.push(id);
    await call('put', `/interiors/${id}`)
      .send({
        name: 'Sala e2e',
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
          dialogue: 'Oi!',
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
    const response = await call('post', '/islands')
      .send({
        name: 'Arenas do editor',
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
    await call('post', `/islands/${id}/publish`).expect(200);
    await prisma.island.update({
      where: { id },
      data: { archipelagoOrder: BASE_ORDER + islands.length },
    });
    return id;
  }

  const makeTamer = (npcId: number, islandId: number) =>
    call('put', `/tamers/${npcId}`)
      .send({
        island_id: islandId,
        size: 1,
        counts_for_unlock: false,
        creatures: [{ species_id: RUVO, level: 10 }],
      })
      .expect(200);

  const venue = (islandId: number, roomId: number) =>
    call('get', `/islands/${islandId}/venues/${roomId}`);
  const save = (islandId: number, roomId: number, body: object) =>
    call('put', `/islands/${islandId}/venues/${roomId}`).send(body);

  const arenaBody = (bossNpcId: number, extra: object = {}) => ({
    kind: 'arena',
    arena: {
      name: 'Arena da Brasa',
      position: 1,
      badge_slug: 'fire',
      badge_color: '#E8553A',
      level_cap: null,
      marks: [{ ground_effect_id: 1, count: 4 }],
      boss_npc_id: bossNpcId,
      ...extra,
    },
  });

  async function playerId(): Promise<string> {
    const id = randomUUID();
    users.push(id);
    await request(app.getHttpServer())
      .post('/v1/me')
      .set('Authorization', `Bearer ${await tokens.sign(id)}`)
      .send({})
      .expect(201);
    return id;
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
    await prisma.league.deleteMany({ where: { interiorId: { in: rooms } } });
    await prisma.island.deleteMany({ where: { id: { in: islands } } });
    await prisma.interior.deleteMany({ where: { id: { in: rooms } } });
    await prisma.tamer.deleteMany({ where: { npcId: { in: npcs } } });
    await prisma.npc.deleteMany({ where: { id: { in: npcs } } });
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('a sala sem nada', async () => {
    const [ana, bia] = [await npc('Ana'), await npc('Bia')];
    const plain = await room([ana, bia]);
    const home = await island([plain]);
    const body = (await venue(home, plain).expect(200)).body as VenueBody;
    expect(body).toMatchObject({ kind: 'none', arena: null, league: null });
    expect(body.npcs).toEqual([
      { npc_id: ana, name: 'Ana', tamer: null },
      { npc_id: bia, name: 'Bia', tamer: null },
    ]);
  });

  it('cria e edita a Arena, recusa o Mestre sem equipe e a ordem repetida', async () => {
    const [boss, other] = [await npc('Mestre Brasa'), await npc('Mestre Onda')];
    const first = await room([boss]);
    const second = await room([other]);
    const home = await island([first, second]);

    expect(
      (await save(home, first, arenaBody(boss)).expect(409)).body.message,
    ).toBe('Faça Mestre Brasa Domador antes, com a equipe.');
    await makeTamer(boss, home);
    const created = (await save(home, first, arenaBody(boss)).expect(200))
      .body as VenueBody;
    expect(created.kind).toBe('arena');
    expect(created.arena).toMatchObject({
      name: 'Arena da Brasa',
      position: 1,
      marks: [{ ground_effect_id: 1, count: 4 }],
      boss_npc_id: boss,
      winners: 0,
    });

    const edited = (
      await save(
        home,
        first,
        arenaBody(boss, { badge_slug: 'water', position: 2 }),
      ).expect(200)
    ).body as VenueBody;
    expect(edited.arena).toMatchObject({
      id: created.arena!.id,
      badge_slug: 'water',
      position: 2,
    });
    const row = await prisma.arena.findUniqueOrThrow({
      where: { id: created.arena!.id },
    });
    expect(row).toMatchObject({ badgeSlug: 'water', position: 2 });

    await makeTamer(other, home);
    expect(
      (
        await save(
          home,
          second,
          arenaBody(other, { name: 'Arena da Onda', position: 2 }),
        ).expect(409)
      ).body.message,
    ).toBe('A ilha já tem a Arena 2: Arena da Brasa.');
    expect((await venue(home, second).expect(200)).body.positions).toEqual([
      { id: created.arena!.id, position: 2, name: 'Arena da Brasa' },
    ]);
    expect(
      (await save(home, second, arenaBody(boss, { position: 3 })).expect(409))
        .body.message,
    ).toBe('O Mestre tem de estar nesta sala.');
    expect(
      await prisma.arena.findUniqueOrThrow({
        where: { id: created.arena!.id },
      }),
    ).toMatchObject({ badgeSlug: 'water', position: 2, interiorId: first });
  }, 120_000);

  it('a Arena vira Liga com a confirmação, a Liga é uma só e sai pelo Nada', async (ctx) => {
    // Só pode haver uma Liga: com a do dono no banco, o teste não consegue criar a dele.
    if ((await prisma.league.count()) > 0) return ctx.skip();
    const members = [];
    for (const name of ['G1', 'G2', 'G3', 'G4', 'Campeão'])
      members.push(await npc(name));
    const boss = await npc('Mestre');
    const hall = await room([boss, ...members]);
    const spare = await room([]);
    const home = await island([hall, spare]);
    await makeTamer(boss, home);
    const arena = (await save(home, hall, arenaBody(boss)).expect(200))
      .body as VenueBody;
    await prisma.playerArena.create({
      data: { playerId: await playerId(), arenaId: arena.arena!.id },
    });
    for (const member of members) await makeTamer(member, home);
    const leagueBody = {
      kind: 'league',
      league: { name: 'Liga e2e', required_badges: 12, members },
    };

    expect((await save(home, hall, leagueBody).expect(409)).body.message).toBe(
      'Isso apaga a insígnia de 1 jogador.',
    );
    const league = (
      await save(home, hall, { ...leagueBody, confirm_loss: true }).expect(200)
    ).body as VenueBody;
    expect(league.kind).toBe('league');
    expect(league.league).toMatchObject({
      name: 'Liga e2e',
      members,
      winners: 0,
      runs: 0,
    });
    expect(await prisma.arena.count({ where: { id: arena.arena!.id } })).toBe(
      0,
    );

    expect((await venue(home, spare).expect(200)).body.other_league).toEqual({
      name: 'Liga e2e',
    });
    expect((await save(home, spare, leagueBody).expect(409)).body.message).toBe(
      'Já existe a Liga Liga e2e: só pode haver uma.',
    );

    const none = (await save(home, hall, { kind: 'none' }).expect(200))
      .body as VenueBody;
    expect(none).toMatchObject({ kind: 'none', arena: null, league: null });
  }, 120_000);

  it('recusa a sala que nenhum prédio da ilha abre', async () => {
    const boss = await npc('Sem prédio');
    const loose = await room([boss]);
    const home = await island([]);
    await makeTamer(boss, home);
    expect(
      (await save(home, loose, arenaBody(boss)).expect(409)).body.message,
    ).toBe('Salve a ilha com um prédio nesta sala antes.');
  });

  it('move a Arena sem prédio para outra sala, com as insígnias', async () => {
    const boss = await npc('Mestre móvel');
    const oldRoom = await room([boss]);
    const newRoom = await room([boss]);
    const home = await island([oldRoom]);
    await makeTamer(boss, home);
    const created = (await save(home, oldRoom, arenaBody(boss)).expect(200))
      .body as VenueBody;
    await prisma.playerArena.create({
      data: { playerId: await playerId(), arenaId: created.arena!.id },
    });
    await prisma.islandProp.updateMany({
      where: { islandMap: { islandId: home }, interiorId: oldRoom },
      data: { interiorId: newRoom },
    });

    const before = (await venue(home, newRoom).expect(200)).body as VenueBody;
    expect(before.kind).toBe('none');
    expect(before.orphans).toEqual([
      {
        id: created.arena!.id,
        name: 'Arena da Brasa',
        position: 1,
        badge_slug: 'fire',
        badge_color: '#E8553A',
        level_cap: null,
        marks: [{ ground_effect_id: 1, count: 4 }],
        boss_npc_id: boss,
        winners: 1,
      },
    ]);
    expect(before.positions).toEqual([
      { id: created.arena!.id, position: 1, name: 'Arena da Brasa' },
    ]);
    const moved = (
      await save(home, newRoom, {
        ...arenaBody(boss),
        move_arena_id: created.arena!.id,
      }).expect(200)
    ).body as VenueBody;
    expect(moved.arena).toMatchObject({ id: created.arena!.id, winners: 1 });
    expect(moved.orphans).toEqual([]);
  }, 120_000);

  it('a mesma sala em duas ilhas: a Arena é de uma só, e a outra ilha é recusada', async () => {
    const boss = await npc('Mestre de uma ilha');
    const shared = await room([boss]);
    const first = await island([shared]);
    const second = await island([shared]);
    await makeTamer(boss, first);
    await save(first, shared, arenaBody(boss)).expect(200);
    expect((await venue(first, shared).expect(200)).body.kind).toBe('arena');
    const other = (await venue(second, shared).expect(200)).body as VenueBody;
    expect(other.kind).toBe('none');
    expect(other.other_arena).toEqual({
      name: 'Arena da Brasa',
      island_name: 'Arenas do editor',
    });
    const refused =
      'Esta sala já é a Arena Arena da Brasa, da ilha Arenas do editor.';
    expect(
      (await save(second, shared, arenaBody(boss)).expect(409)).body.message,
    ).toBe(refused);
    expect(
      (
        await save(second, shared, {
          kind: 'league',
          league: { name: 'Liga', required_badges: 12, members: [boss] },
        }).expect(409)
      ).body.message,
    ).toBe(refused);
  }, 120_000);
});
