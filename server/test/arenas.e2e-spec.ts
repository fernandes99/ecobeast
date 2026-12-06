import { INestApplication } from '@nestjs/common';
import { trainersFirstText } from '../src/domain/arenas/trainers-first.js';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { playOut } from './support/board-play.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// As Arenas (auralis/05). As ilhas de teste ficam no fim da ordem do Arquipélago,
// longe das dos outros e2e.

const RUVO = 1;
const ARENA_LOCKED = 'Essa Arena ainda está trancada.';
const BASE_ORDER = 920_000;
const FEATHERS = 2;
const PROP_SPOTS = [
  [1, 0],
  [2, 0],
  [-1, 0],
  [-2, 0],
] as const;

interface GateBody {
  kind: string | null;
  name?: string;
  level_cap?: number | null;
  marks?: { ground_effect_id: number; count: number }[];
  locked?: boolean;
  rating?: { slug: string; name: string; color: string };
  blockers?: { creature_id: string; level: number }[];
}

interface BoardBody {
  battle: {
    phase: string;
    result: string | null;
    board: { cells: { q: number; r: number }[] };
    queue: { side: string; position: number }[];
    player: { cells: ({ q: number; r: number } | null)[] };
    enemy: { cells: ({ q: number; r: number } | null)[] };
  };
  tamer_progress: {
    xp_gained: number;
    levels: {
      reward_item_id: number | null;
      reward_item_quantity: number | null;
    }[];
  } | null;
  island_unlocked: { id: number; name: string } | null;
  milestones: {
    badges: number;
    coins: number;
    item_id: number | null;
    item_quantity: number | null;
  }[];
  arena_won: {
    id: number;
    name: string;
    next_interior_id: number | null;
  } | null;
}

interface ExploreBody {
  locked_interior_ids: number[];
  tamer_npc_ids: number[];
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

describe('As Arenas (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let owner: string;
  let house: number;
  let arenaXp: number;
  const editor = randomUUID();
  const islands: number[] = [];
  const rooms: number[] = [];
  const npcs: number[] = [];
  const users: string[] = [];

  const editorCall = (method: 'post' | 'put', path: string) =>
    request(app.getHttpServer())
      [method](`/v1/editor${path}`)
      .set('Authorization', `Bearer ${owner}`);

  async function npc(): Promise<number> {
    const { id } = await prisma.npc.create({
      data: {
        slug: `zz_test_arena_${randomUUID().slice(0, 8)}`,
        name: 'Mestra',
        description: 'Teste.',
        sprite: 'ruvo',
      },
    });
    npcs.push(id);
    return id;
  }

  async function room(npcIds: number[]): Promise<number> {
    const created = await editorCall('post', '/interiors')
      .send({ name: 'Arena e2e', width: 8, height: 6 })
      .expect(201);
    const id = (created.body as { id: number }).id;
    rooms.push(id);
    await editorCall('put', `/interiors/${id}`)
      .send({
        name: 'Arena e2e',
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

  async function island(
    name: string,
    order: number,
    roomIds: number[],
  ): Promise<number> {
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
        name,
        start: { q: 0, r: 0 },
        tiles,
        actions: [],
        areas: [],
        props: roomIds.map((interior_id, index) => ({
          prop_type_id: house,
          q: PROP_SPOTS[index]![0],
          r: PROP_SPOTS[index]![1],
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
      data: { archipelagoOrder: order },
    });
    return id;
  }

  async function tamer(
    npcId: number,
    islandId: number,
    countsForUnlock = false,
  ): Promise<number> {
    const { id } = await prisma.tamer.create({
      data: {
        npcId,
        islandId,
        countsForUnlock,
        creatures: { create: [{ position: 1, speciesId: RUVO, level: 2 }] },
      },
    });
    return id;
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
      ).body as BoardBody;
    const fight = (npcId: number) =>
      http()
        .post('/v1/me/board-battle/island-tamer')
        .set(auth)
        .send({ npc_id: npcId });
    return {
      id,
      auth,
      gate: async (interiorId: number) =>
        (
          await http()
            .get(`/v1/me/interiors/${interiorId}/gate`)
            .set(auth)
            .expect(200)
        ).body as GateBody,
      unlock: (islandId: number) =>
        http()
          .put(`/v1/me/archipelago/${islandId}/unlock`)
          .set(auth)
          .expect(204),
      explore: async (islandId: number) =>
        (
          await http()
            .post('/v1/me/exploration')
            .set(auth)
            .send({ island_id: islandId })
            .expect(201)
        ).body as ExploreBody,
      fight,
      finishFight: async (first: never) =>
        (await playOut(act, first)) as BoardBody,
      win: async (npcId: number) =>
        (await playOut(
          act,
          (await fight(npcId).expect(201)).body as never,
        )) as BoardBody,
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
    arenaXp = (
      await prisma.tamerXpSource.findUniqueOrThrow({ where: { slug: 'arena' } })
    ).amount;
  });

  afterAll(async () => {
    await prisma.island.deleteMany({ where: { id: { in: islands } } });
    await prisma.interior.deleteMany({ where: { id: { in: rooms } } });
    await prisma.tamer.deleteMany({ where: { npcId: { in: npcs } } });
    await prisma.npc.deleteMany({ where: { id: { in: npcs } } });
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('as Arenas abrem em ordem, dão o emblema e abrem a ilha seguinte', async () => {
    const [boss1, trainee, boss2] = [await npc(), await npc(), await npc()];
    const [room1, room2] = [await room([boss1, trainee]), await room([boss2])];
    const first = await island('Arenas A', BASE_ORDER + 1, [room1, room2]);
    const second = await island('Arenas B', BASE_ORDER + 2, []);
    const [bossTamer1, , bossTamer2] = [
      await tamer(boss1, first),
      await tamer(trainee, first),
      await tamer(boss2, first),
    ];
    const arena1 = await prisma.arena.create({
      data: {
        islandId: first,
        position: 1,
        name: 'Arena do Vento',
        interiorId: room1,
        bossTamerId: bossTamer1,
      },
    });
    const arena2 = await prisma.arena.create({
      data: {
        islandId: first,
        position: 2,
        name: 'Arena da Pedra',
        interiorId: room2,
        bossTamerId: bossTamer2,
      },
    });
    const me = await player();
    await me.unlock(first);

    const start = await me.explore(first);
    expect(start.locked_interior_ids).toEqual([room2]);
    expect([...start.tamer_npc_ids].sort((a, b) => a - b)).toEqual(
      [boss1, trainee, boss2].sort((a, b) => a - b),
    );
    expect((await me.fight(boss2).expect(409)).body.message).toBe(ARENA_LOCKED);
    expect((await me.fight(boss1).expect(409)).body.message).toBe(
      trainersFirstText(1),
    );

    const training = await me.win(trainee);
    expect(training.battle.result).toBe('victory');
    expect(training.arena_won).toBeNull();

    await me.explore(first);
    const won1 = await me.win(boss1);
    expect(won1.arena_won).toEqual({
      id: arena1.id,
      name: 'Arena do Vento',
      next_interior_id: room2,
    });
    expect(won1.island_unlocked).toBeNull();
    expect(won1.tamer_progress!.xp_gained).toBeGreaterThanOrEqual(arenaXp);

    expect((await me.explore(first)).locked_interior_ids).toEqual([]);
    const won2 = await me.win(boss2);
    expect(won2.arena_won).toEqual({
      id: arena2.id,
      name: 'Arena da Pedra',
      next_interior_id: null,
    });
    expect(won2.island_unlocked).toEqual({ id: second, name: 'Arenas B' });
    // Quatro lutas seguidas.
  }, 180_000);

  it('no mapa sorteado, as listas vêm vazias', async () => {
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
    const { body } = await http()
      .post('/v1/me/exploration')
      .set(auth)
      .send({})
      .expect(201);
    expect((body as ExploreBody).locked_interior_ids).toEqual([]);
    expect((body as ExploreBody).tamer_npc_ids).toEqual([]);
  });

  it('a regra da casa: a placa, o nível máximo, as marcas e o XP parado no máximo', async () => {
    const [boss, trainee] = [await npc(), await npc()];
    const arenaRoom = await room([boss, trainee]);
    const plainRoom = await room([]);
    const home = await island('Arenas C', BASE_ORDER + 3, [
      arenaRoom,
      plainRoom,
    ]);
    const bossTamer = await tamer(boss, home);
    await tamer(trainee, home);
    await prisma.arena.create({
      data: {
        islandId: home,
        position: 1,
        name: 'Arena da Pena',
        interiorId: arenaRoom,
        bossTamerId: bossTamer,
        levelCap: 50,
        marks: { create: [{ groundEffectId: FEATHERS, count: 3 }] },
      },
    });
    const me = await player();
    await me.unlock(home);
    await me.explore(home);

    expect((await me.gate(plainRoom)).kind).toBeNull();
    const barred = await me.gate(arenaRoom);
    expect(barred).toMatchObject({
      kind: 'arena',
      name: 'Arena da Pena',
      level_cap: 50,
      marks: [{ ground_effect_id: FEATHERS, count: 3 }],
      locked: false,
    });
    expect(barred.blockers).toHaveLength(1);
    expect(barred.rating?.slug).toBe('easy');
    expect((await me.fight(trainee).expect(409)).body.message).toBe(
      'Ruvo passa do nível máximo desta Arena (50).',
    );

    const [mine] = await prisma.creatureInstance.findMany({
      where: { playerId: me.id },
    });
    await prisma.creatureInstance.update({
      where: { uid: mine!.uid },
      data: { level: 50 },
    });
    expect((await me.gate(arenaRoom)).blockers).toEqual([]);
    const opened = (await me.fight(trainee).expect(201)).body as {
      battle: { marks: unknown[] };
    };
    expect(opened.battle.marks).toHaveLength(3);
    const before = await prisma.creatureInstance.findUniqueOrThrow({
      where: { uid: mine!.uid },
    });
    await me.finishFight(opened as never);
    const after = await prisma.creatureInstance.findUniqueOrThrow({
      where: { uid: mine!.uid },
    });
    expect(after.level).toBe(50);
    expect(after.currentXp).toBe(before.currentXp);
  }, 180_000);

  it('a 3ª insígnia paga o marco de 3, a revanche não paga, e a Loja pede insígnias', async () => {
    const bosses = [await npc(), await npc(), await npc()];
    const rooms3 = [
      await room([bosses[0]!]),
      await room([bosses[1]!]),
      await room([bosses[2]!]),
    ];
    const home = await island('Arenas D', BASE_ORDER + 4, rooms3);
    const arenaIds: number[] = [];
    for (const [index, boss] of bosses.entries()) {
      const bossTamer = await tamer(boss, home);
      const arena = await prisma.arena.create({
        data: {
          islandId: home,
          position: index + 1,
          name: `Arena ${index + 1}`,
          interiorId: rooms3[index]!,
          bossTamerId: bossTamer,
        },
      });
      arenaIds.push(arena.id);
    }
    const me = await player();
    await me.unlock(home);
    for (const arenaId of arenaIds.slice(0, 2)) {
      await prisma.playerArena.create({ data: { playerId: me.id, arenaId } });
    }
    const third = await prisma.badgeMilestone.findUniqueOrThrow({
      where: { badges: 3 },
    });
    const itemBefore = third.itemId
      ? ((
          await prisma.inventoryItem.findUnique({
            where: {
              playerId_itemId: { playerId: me.id, itemId: third.itemId },
            },
          })
        )?.quantity ?? 0)
      : 0;

    await me.explore(home);
    const won = await me.win(bosses[2]!);
    expect(won.milestones).toEqual([
      {
        badges: 3,
        coins: third.coins,
        item_id: third.itemId,
        item_quantity: third.itemQuantity,
      },
    ]);
    if (third.itemId) {
      const after = await prisma.inventoryItem.findUniqueOrThrow({
        where: { playerId_itemId: { playerId: me.id, itemId: third.itemId } },
      });
      // O nível do Domador subido na mesma luta pode pagar o mesmo item (as Sementes).
      const fromLevels = (won.tamer_progress?.levels ?? [])
        .filter(({ reward_item_id }) => reward_item_id === third.itemId)
        .reduce(
          (sum, { reward_item_quantity }) => sum + (reward_item_quantity ?? 0),
          0,
        );
      expect(after.quantity).toBe(
        itemBefore + third.itemQuantity! + fromLevels,
      );
    }
    expect(
      await prisma.playerBadgeMilestone.count({ where: { playerId: me.id } }),
    ).toBe(1);

    await me.explore(home);
    expect((await me.win(bosses[2]!)).milestones).toEqual([]);

    const item = await prisma.item.findFirstOrThrow({
      where: { price: { not: null } },
      orderBy: { id: 'asc' },
    });
    await prisma.item.update({
      where: { id: item.id },
      data: { requiredBadges: 99 },
    });
    try {
      const refused = await request(app.getHttpServer())
        .post('/v1/me/shop/buy')
        .set(me.auth)
        .send({ item_id: item.id })
        .expect(409);
      expect(refused.body.message).toBe('Esse item pede 99 insígnias.');
    } finally {
      await prisma.item.update({
        where: { id: item.id },
        data: { requiredBadges: item.requiredBadges },
      });
    }
  }, 180_000);
});
