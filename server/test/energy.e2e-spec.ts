import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { COUNTER_IDS } from '../src/domain/counters/counters.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';
import { HERE, placeWild } from './support/wild.js';

const RUVO = 1;
const NO_ENERGY = 'Sem energia.';
const ENERGY_FULL = 'A energia já está no máximo.';
const NOT_ENOUGH_PEARLS = 'Pérolas insuficientes.';
const NOTHING_HERE = 'Nada por aqui.';

interface PlayerBody {
  energy: number;
  energy_next_at: string | null;
  pearls: number;
}

describe('A energia (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  const users: string[] = [];

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
  });

  afterAll(async () => {
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  async function newUser() {
    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    const http = () => request(app.getHttpServer());
    await http().post('/v1/me').set(auth).send({ name: 'Ana' }).expect(201);
    await http()
      .post('/v1/me/starter')
      .set(auth)
      .send({ species_id: RUVO })
      .expect(200);
    return {
      id,
      me: async () =>
        (await http().get('/v1/me').set(auth).expect(200)).body.player as PlayerBody,
      setEnergy: (energy: number) =>
        http().post('/v1/me/debug/energy').set(auth).send({ energy }),
      addPearls: (amount: number) =>
        http().post('/v1/me/debug/pearls').set(auth).send({ amount }).expect(200),
      refill: () => http().post('/v1/me/energy/refill').set(auth),
      explore: () => http().post('/v1/me/exploration').set(auth),
      wild: (body: object = HERE) =>
        http().post('/v1/me/board-battle/wild').set(auth).send(body),
      tamer: () => http().post('/v1/me/board-battle/tamer').set(auth).send(HERE),
      challenge: () => http().post('/v1/me/board-battle/challenge').set(auth),
    };
  }

  const counter = async (playerId: string, counterId: number) =>
    (
      await prisma.playerCounter.findUnique({
        where: {
          playerId_counterId_subjectId: { playerId, counterId, subjectId: 0 },
        },
      })
    )?.value ?? 0;

  it('o catálogo traz a linha das regras, e o Domador novo começa no máximo', async () => {
    const rules = await prisma.energyRule.findUniqueOrThrow({ where: { id: 1 } });
    const catalog = await request(app.getHttpServer())
      .get('/v1/catalog')
      .expect(200);
    expect(catalog.body.tables.energy_rules).toHaveLength(1);
    expect(catalog.body.tables.energy_rules[0].max_energy).toBe(rules.maxEnergy);

    const user = await newUser();
    expect(await user.me()).toMatchObject({
      energy: rules.maxEnergy,
      energy_next_at: null,
    });
  });

  it('com 0, as lutas e o Explorar dão "Sem energia." sem tirar nada do mapa', async () => {
    const user = await newUser();
    await user.setEnergy(0).expect(200);
    const store = placeWild(app, user.id, [{}], [{ q: 0, r: 0 }]);

    expect((await user.wild().expect(409)).body.message).toBe(NO_ENERGY);
    expect((await user.tamer().expect(409)).body.message).toBe(NO_ENERGY);
    expect((await user.challenge().expect(409)).body.message).toBe(NO_ENERGY);
    expect((await user.explore().expect(409)).body.message).toBe(NO_ENERGY);
    const exploration = store.get(user.id)!;
    expect(exploration.spawns.size).toBe(1);
    expect(exploration.tamers.size).toBe(1);
    expect((await user.me()).energy).toBe(0);
  });

  it('uma luta gasta 1 ao começar, conta no contador e devolve a energia', async () => {
    const user = await newUser();
    await user.setEnergy(3).expect(200);
    placeWild(app, user.id);

    const res = await user.wild().expect(201);
    expect(res.body.energy).toBe(2);
    expect(res.body.energy_next_at).not.toBeNull();
    expect((await user.me()).energy).toBe(2);
    expect(await counter(user.id, COUNTER_IDS.energy_spent)).toBe(1);

    await user.challenge().expect(201);
    expect((await user.me()).energy).toBe(1);
  });

  it('uma luta recusada por outro motivo não gasta, e o modo deus também não', async () => {
    const user = await newUser();
    await user.setEnergy(5).expect(200);
    placeWild(app, user.id, [{ q: 3, r: 0 }]);

    expect((await user.wild().expect(409)).body.message).toBe(NOTHING_HERE);
    expect((await user.me()).energy).toBe(5);

    placeWild(app, user.id);
    await user.wild({ ...HERE, god: true }).expect(201);
    expect((await user.me()).energy).toBe(5);
  });

  it('com 1 ponto, dois Desafiar juntos deixam um passar e o outro sem energia', async () => {
    const user = await newUser();
    await user.setEnergy(1).expect(200);
    const statuses = (
      await Promise.all([user.challenge(), user.challenge()])
    ).map(({ status }) => status);
    expect(statuses.sort()).toEqual([201, 409]);
    expect((await user.me()).energy).toBe(0);
  });

  it('o tempo devolve os pontos, sem passar do máximo', async () => {
    const user = await newUser();
    const rules = await prisma.energyRule.findUniqueOrThrow({ where: { id: 1 } });
    const ago = (periods: number) =>
      new Date(Date.now() - periods * rules.regenSeconds * 1000 - 1000);

    await prisma.player.update({
      where: { id: user.id },
      data: { energy: 1, energyAt: ago(2) },
    });
    const me = await user.me();
    expect(me.energy).toBe(Math.min(rules.maxEnergy, 3));

    await prisma.player.update({
      where: { id: user.id },
      data: { energy: 0, energyAt: ago(rules.maxEnergy * 5) },
    });
    expect(await user.me()).toMatchObject({
      energy: rules.maxEnergy,
      energy_next_at: null,
    });
  });

  it('a recarga troca Pérolas por energia, até o teto, com a linha no histórico', async () => {
    const user = await newUser();
    const rules = await prisma.energyRule.findUniqueOrThrow({ where: { id: 1 } });
    await user.setEnergy(0).expect(200);

    expect((await user.refill().expect(409)).body.message).toBe(
      NOT_ENOUGH_PEARLS,
    );
    expect((await user.me()).energy).toBe(0);

    await user.addPearls(rules.refillPearlPrice + 10);
    const res = await user.refill().expect(200);
    expect(res.body.player.energy).toBe(rules.refillEnergy);
    expect(res.body.player.pearls).toBe(10);
    expect(await counter(user.id, COUNTER_IDS.energy_bought)).toBe(
      rules.refillEnergy,
    );
    const ledger = await prisma.pearlLedgerEntry.findFirst({
      where: { playerId: user.id, reason: 'energy' },
    });
    expect(ledger).toMatchObject({
      amount: -rules.refillPearlPrice,
      balanceAfter: 10,
      itemId: null,
    });

    await user.setEnergy(rules.energyCap - rules.refillEnergy + 1).expect(200);
    await user.addPearls(rules.refillPearlPrice);
    expect((await user.refill().expect(409)).body.message).toBe(ENERGY_FULL);
  });

  it('duas recargas juntas com Pérolas para uma só: uma passa e a outra não', async () => {
    const user = await newUser();
    const rules = await prisma.energyRule.findUniqueOrThrow({ where: { id: 1 } });
    await user.setEnergy(0).expect(200);
    await user.addPearls(rules.refillPearlPrice);

    const results = await Promise.all([user.refill(), user.refill()]);
    expect(results.map((res) => res.status).sort()).toEqual([200, 409]);
    expect(results.find((res) => res.status === 409)?.body.message).toBe(
      NOT_ENOUGH_PEARLS,
    );
    const me = await user.me();
    expect(me.energy).toBe(rules.refillEnergy);
    expect(me.pearls).toBe(0);
  });

  it('a rota de teste recusa um saldo acima do teto', async () => {
    const user = await newUser();
    await user.setEnergy(-1).expect(400);
    await user.setEnergy(1000).expect(400);
  });
});
