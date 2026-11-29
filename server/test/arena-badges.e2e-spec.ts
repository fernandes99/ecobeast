import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// O Estojo de Insígnias (arenas-league/01). As ilhas de teste ficam no fim da ordem do
// Arquipélago, longe das dos outros e2e.

const BASE_ORDER = 950_000;

interface BadgesBody {
  badges: number;
  league_badges: number;
  secret_slots: number;
  arenas: {
    id: number;
    name: string | null;
    island_name: string | null;
    badge_slug: string;
    badge_color: string;
    won: boolean;
  }[];
}

function draft(name: string) {
  return {
    name,
    start: { q: 0, r: 0 },
    tiles: [{ q: 0, r: 0, biome: 'temperate', height: 1, variant: 1 }],
    actions: [],
    areas: [],
    npcs: [],
  };
}

describe('O Estojo de Insígnias (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let owner: string;
  const editor = randomUUID();
  const islands: number[] = [];
  const rooms: number[] = [];
  const npcs: number[] = [];
  const users: string[] = [];

  const editorCall = (path: string) =>
    request(app.getHttpServer())
      .post(`/v1/editor${path}`)
      .set('Authorization', `Bearer ${owner}`);

  async function island(name: string, order: number): Promise<number> {
    const response = await editorCall('/islands').send(draft(name)).expect(201);
    const id = (response.body as { id: number }).id;
    islands.push(id);
    await editorCall(`/islands/${id}/publish`).expect(200);
    await prisma.island.update({
      where: { id },
      data: { archipelagoOrder: order },
    });
    return id;
  }

  async function arena(
    islandId: number,
    position: number,
    name: string,
  ): Promise<number> {
    const { id: npcId } = await prisma.npc.create({
      data: {
        slug: `zz_test_badge_${randomUUID().slice(0, 8)}`,
        name: 'Mestre',
        description: 'Teste.',
        sprite: 'ruvo',
      },
    });
    npcs.push(npcId);
    const room = await editorCall('/interiors')
      .send({ name: 'Arena e2e', width: 8, height: 6 })
      .expect(201);
    const interiorId = (room.body as { id: number }).id;
    rooms.push(interiorId);
    const tamer = await prisma.tamer.create({
      data: {
        npcId,
        islandId,
        creatures: { create: [{ position: 1, speciesId: 1, level: 5 }] },
      },
    });
    const { id } = await prisma.arena.create({
      data: {
        islandId,
        position,
        name,
        interiorId,
        bossTamerId: tamer.id,
        badgeSlug: 'fire',
        badgeColor: '#E5534B',
      },
    });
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

  it('lista as Arenas em ordem, esconde as de ilha fechada e conta as insígnias', async () => {
    const open = await island('Insígnias A', BASE_ORDER + 1);
    const closed = await island('Insígnias B', BASE_ORDER + 2);
    const second = await arena(open, 2, 'Arena da Onda');
    const first = await arena(open, 1, 'Arena da Brasa');
    const hidden = await arena(closed, 1, 'Arena do Gelo');

    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    await request(app.getHttpServer())
      .post('/v1/me')
      .set(auth)
      .send({})
      .expect(201);
    await prisma.playerIsland.create({
      data: { playerId: id, islandId: open },
    });
    await prisma.playerArena.create({ data: { playerId: id, arenaId: first } });

    const body = (
      await request(app.getHttpServer())
        .get('/v1/me/badges')
        .set(auth)
        .expect(200)
    ).body as BadgesBody;
    expect(body.badges).toBe(1);
    expect(body.league_badges).toBe(12);
    expect(body.secret_slots).toBe(3);
    const mine = body.arenas.filter(({ id: arenaId }) =>
      [first, second, hidden].includes(arenaId),
    );
    expect(mine).toEqual([
      {
        id: first,
        name: 'Arena da Brasa',
        island_name: 'Insígnias A',
        badge_slug: 'fire',
        badge_color: '#E5534B',
        won: true,
        rating: null,
      },
      expect.objectContaining({
        id: second,
        name: 'Arena da Onda',
        won: false,
      }),
      expect.objectContaining({ id: hidden, name: null, island_name: null }),
    ]);

    const me = await request(app.getHttpServer())
      .get('/v1/me')
      .set(auth)
      .expect(200);
    expect((me.body as { player: { badges: number } }).player.badges).toBe(1);
  });
});
