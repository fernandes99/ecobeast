import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// Os Primeiros passos (hub-tour/03). Os passos de teste ficam bem no fim da ordem e
// são apagados no fim; os da lista de verdade só precisam vir antes, em ordem.

const RUVO = 1;
const BASE_POSITION = 900_000;
const NOT_DONE = 'Esse passo ainda não foi cumprido.';
const CLAIMED = 'Esse presente já foi pego.';
const NOT_FOUND = 'Passo não encontrado.';

interface Step {
  id: number;
  title: string;
  amount: number;
  progress: number;
  coins: number;
  pearls: number;
  item_id: number | null;
  item_quantity: number | null;
  claimed: boolean;
}

describe('Os Primeiros passos (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  const users: string[] = [];
  const steps: number[] = [];
  let captures: number;
  let byElement: number;
  let sphere: number;
  let capture: number;
  let team: number;
  let elements: number;

  async function step(data: {
    title: string;
    kind: number;
    counterId?: number;
    amount: number;
    coins?: number;
    pearls?: number;
    itemId?: number;
    itemQuantity?: number;
  }): Promise<number> {
    const { id } = await prisma.firstStep.create({
      data: {
        position: BASE_POSITION + steps.length + 1,
        title: data.title,
        firstStepKindId: data.kind,
        counterId: data.counterId ?? null,
        amount: data.amount,
        coins: data.coins ?? 0,
        pearls: data.pearls ?? 0,
        itemId: data.itemId ?? null,
        itemQuantity: data.itemQuantity ?? null,
      },
    });
    steps.push(id);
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
    return {
      id,
      mark: () =>
        http()
          .post('/v1/me/story/marks')
          .set(auth)
          .send({ marks: ['tutorial_concluido'] })
          .expect(201),
      list: async (): Promise<Step[]> => {
        const { body } = await http()
          .get('/v1/me/first-steps')
          .set(auth)
          .expect(200);
        return (body as { steps: Step[] }).steps;
      },
      claim: (stepId: number | string) =>
        http().post(`/v1/me/first-steps/${stepId}/claim`).set(auth),
      counter: (counterId: number, value: number, subjectId = 0) =>
        prisma.playerCounter.upsert({
          where: {
            playerId_counterId_subjectId: {
              playerId: id,
              counterId,
              subjectId,
            },
          },
          create: { playerId: id, counterId, subjectId, value },
          update: { value },
        }),
    };
  }

  const mine = (list: Step[], stepId: number) =>
    list.find(({ id }) => id === stepId);

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
    captures = (
      await prisma.counter.findUniqueOrThrow({ where: { slug: 'captures' } })
    ).id;
    byElement = (
      await prisma.counter.findUniqueOrThrow({
        where: { slug: 'captures_by_element' },
      })
    ).id;
    sphere = (
      await prisma.item.findUniqueOrThrow({ where: { slug: 'bond_sphere' } })
    ).id;
    capture = await step({
      title: 'Teste captura',
      kind: 1,
      counterId: captures,
      amount: 2,
      coins: 30,
      pearls: 2,
      itemId: sphere,
      itemQuantity: 1,
    });
    team = await step({ title: 'Teste time', kind: 3, amount: 1, coins: 10 });
    elements = await step({
      title: 'Teste elementos',
      kind: 1,
      counterId: byElement,
      amount: 5,
      coins: 5,
    });
  });

  afterAll(async () => {
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.firstStep.deleteMany({ where: { id: { in: steps } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('sem token, dá 401', async () => {
    await request(app.getHttpServer()).get('/v1/me/first-steps').expect(401);
  });

  it('sem Domador, dá 409', async () => {
    const auth = { Authorization: `Bearer ${await tokens.sign(randomUUID())}` };
    await request(app.getHttpServer())
      .get('/v1/me/first-steps')
      .set(auth)
      .expect(409);
  });

  it('sem o Marco do tutorial, a lista vem vazia e nada se pega', async () => {
    const me = await player();
    expect(await me.list()).toEqual([]);
    expect((await me.claim(capture).expect(404)).body.message).toBe(NOT_FOUND);
  });

  it('com o Marco, a lista vem em ordem e o que veio antes não conta', async () => {
    const me = await player();
    await me.counter(captures, 2);
    await me.mark();
    const list = await me.list();
    const positions = await prisma.firstStep.findMany({
      where: { id: { in: list.map(({ id }) => id) } },
      select: { id: true, position: true },
    });
    const order = new Map(positions.map(({ id, position }) => [id, position]));
    const sorted = [...list].sort(
      (a, b) => order.get(a.id)! - order.get(b.id)!,
    );
    expect(list.map(({ id }) => id)).toEqual(sorted.map(({ id }) => id));
    expect(mine(list, capture)).toEqual({
      id: capture,
      title: 'Teste captura',
      amount: 2,
      progress: 0,
      coins: 30,
      pearls: 2,
      item_id: sphere,
      item_quantity: 1,
      claimed: false,
    });
    await me.counter(captures, 3);
    expect(mine(await me.list(), capture)?.progress).toBe(1);
    await me.counter(captures, 9);
    expect(mine(await me.list(), capture)?.progress).toBe(2);
    await me.counter(captures, 0);
    expect(mine(await me.list(), capture)?.progress).toBe(0);
  });

  it('o contador com assunto soma todas as linhas', async () => {
    const me = await player();
    await me.mark();
    await me.list();
    await me.counter(byElement, 2, 1);
    await me.counter(byElement, 1, 3);
    expect(mine(await me.list(), elements)?.progress).toBe(3);
  });

  it('um passo novo depois da lista ganha o base daquele momento', async () => {
    const me = await player();
    await me.mark();
    await me.counter(captures, 4);
    await me.list();
    const later = await step({
      title: 'Teste depois',
      kind: 1,
      counterId: captures,
      amount: 1,
      coins: 5,
    });
    expect(mine(await me.list(), later)?.progress).toBe(0);
    await me.counter(captures, 5);
    expect(mine(await me.list(), later)?.progress).toBe(1);
  });

  it('o pegar recusa antes da meta, paga uma vez e recusa a segunda', async () => {
    const me = await player();
    await me.mark();
    await me.list();
    expect((await me.claim(capture).expect(409)).body.message).toBe(NOT_DONE);
    await me.counter(captures, 2);
    const before = await prisma.player.findUniqueOrThrow({
      where: { id: me.id },
      select: { coins: true, pearls: true },
    });
    const spheres = async () =>
      (
        await prisma.inventoryItem.findUnique({
          where: { playerId_itemId: { playerId: me.id, itemId: sphere } },
        })
      )?.quantity ?? 0;
    const spheresBefore = await spheres();
    const { body } = await me.claim(capture).expect(200);
    expect(body).toEqual({
      step: expect.objectContaining({
        id: capture,
        progress: 2,
        claimed: true,
      }),
      coins: before.coins + 30,
      pearls: before.pearls + 2,
    });
    expect(await spheres()).toBe(spheresBefore + 1);
    expect(
      await prisma.pearlLedgerEntry.findMany({
        where: { playerId: me.id },
        select: { amount: true, reason: true, balanceAfter: true },
      }),
    ).toEqual([
      { amount: 2, reason: 'grant', balanceAfter: before.pearls + 2 },
    ]);
    expect((await me.claim(capture).expect(409)).body.message).toBe(CLAIMED);
    expect(mine(await me.list(), capture)?.claimed).toBe(true);
  });

  it('o time de batalha conta o de agora, e duas chamadas juntas pagam uma vez', async () => {
    const me = await player();
    await me.mark();
    expect(mine(await me.list(), team)?.progress).toBe(0);
    const starter = await prisma.creatureInstance.findFirstOrThrow({
      where: { playerId: me.id },
      select: { uid: true },
    });
    await prisma.rankedTeamSlot.create({
      data: { playerId: me.id, slot: 1, creatureUid: starter.uid },
    });
    expect(mine(await me.list(), team)?.progress).toBe(1);
    const { coins } = await prisma.player.findUniqueOrThrow({
      where: { id: me.id },
      select: { coins: true },
    });
    const statuses = (await Promise.all([me.claim(team), me.claim(team)])).map(
      ({ status }) => status,
    );
    expect(statuses.sort()).toEqual([200, 409]);
    expect(
      (
        await prisma.player.findUniqueOrThrow({
          where: { id: me.id },
          select: { coins: true },
        })
      ).coins,
    ).toBe(coins + 10);
  });

  it('o passo que não existe dá 404, e o id que não é inteiro, 400', async () => {
    const me = await player();
    await me.mark();
    expect((await me.claim(999_999_999).expect(404)).body.message).toBe(
      NOT_FOUND,
    );
    expect((await me.claim('abc').expect(400)).body.message).toBe(NOT_FOUND);
  });

  it('aparece nos docs, com o cadeado', async () => {
    const { body } = await request(app.getHttpServer())
      .get('/docs/openapi.json')
      .expect(200);
    const doc = body as {
      paths: Record<
        string,
        Record<string, { security: object[]; tags: string[] }>
      >;
    };
    for (const [path, method] of [
      ['/v1/me/first-steps', 'get'],
      ['/v1/me/first-steps/{id}/claim', 'post'],
    ] as const) {
      const operation = doc.paths[path]![method]!;
      expect(operation.security).toEqual([{ bearer: [] }]);
      expect(operation.tags).toEqual(['Primeiros passos']);
    }
  });
});
