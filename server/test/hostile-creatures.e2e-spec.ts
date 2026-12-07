import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { ExplorationStore } from '../src/exploration/exploration.store.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';
import { HERE, placeWild } from './support/wild.js';

const RUVO = 1;
const NOTHING_HERE = 'Nada por aqui.';
const NOT_HOSTILE = 'Esse Ecobeast não persegue ninguém.';
const HOSTILE_TOO_FAR = 'Esse Ecobeast está longe demais.';

describe('Ecobeasts hostis (e2e)', () => {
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

  async function userWithStarter() {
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
      explore: () => http().post('/v1/me/exploration').set(auth),
      spawn: (body: object) =>
        http().post('/v1/me/exploration/spawns').set(auth).send(body),
      wild: (body: object) =>
        http().post('/v1/me/board-battle/wild').set(auth).send(body),
    };
  }

  const spawnIds = (userId: string) => [
    ...app.get(ExplorationStore).get(userId)!.spawns.keys(),
  ];

  it('o hostil a 3 hexágonos abre a luta pelo spawn_id e sai do mapa', async () => {
    const user = await userWithStarter();
    placeWild(app, user.id, [{ q: 3, r: 0, hostile: true }]);
    const res = await user.wild({ ...HERE, spawn_id: 1 }).expect(201);
    expect((res.body as { spawn_id: number }).spawn_id).toBe(1);
    expect(spawnIds(user.id)).toEqual([]);
  });

  it('recusa quem não é hostil, quem está longe e quem não existe, sem tirar ninguém', async () => {
    const user = await userWithStarter();
    placeWild(app, user.id, [
      { q: 1, r: 0 },
      { q: 8, r: 0, hostile: true },
    ]);
    const calm = await user.wild({ ...HERE, spawn_id: 1 }).expect(409);
    expect((calm.body as { message: string }).message).toBe(NOT_HOSTILE);
    const far = await user.wild({ ...HERE, spawn_id: 2 }).expect(409);
    expect((far.body as { message: string }).message).toBe(HOSTILE_TOO_FAR);
    const none = await user.wild({ ...HERE, spawn_id: 99 }).expect(409);
    expect((none.body as { message: string }).message).toBe(NOTHING_HERE);
    expect(spawnIds(user.id)).toEqual([1, 2]);
  });

  it('um Domador NPC no hexágono do Domador não impede a luta com o hostil', async () => {
    const user = await userWithStarter();
    placeWild(app, user.id, [{ q: 2, r: 0, hostile: true }], [{}]);
    await user.wild({ ...HERE, spawn_id: 1 }).expect(201);
  });

  it('spawn_id malformado dá 400', async () => {
    const user = await userWithStarter();
    placeWild(app, user.id, [{ hostile: true }]);
    await user.wild({ ...HERE, spawn_id: 0 }).expect(400);
    await user.wild({ ...HERE, spawn_id: 'um' }).expect(400);
  });

  it('o spawn de depuração com hostile fica hostil; sem o campo, segue a espécie', async () => {
    const user = await userWithStarter();
    const map = await user.explore().expect(201);
    const { creatures } = (
      map.body as { map: { creatures: { hostile: unknown }[] } }
    ).map;
    expect(creatures.length).toBeGreaterThan(0);
    for (const creature of creatures) {
      expect(typeof creature.hostile).toBe('boolean');
    }
    const forced = await user
      .spawn({ species_id: RUVO, q: 0, r: 0, hostile: true })
      .expect(201);
    const forcedCreature = (
      forced.body as { creature: { id: number; hostile: boolean } }
    ).creature;
    expect(forcedCreature.hostile).toBe(true);
    const stored = app.get(ExplorationStore).get(user.id)!.spawns;
    expect(stored.get(forcedCreature.id)!.hostile).toBe(true);

    const species = await prisma.species.findUniqueOrThrow({
      where: { id: RUVO },
    });
    const plain = await user.spawn({ species_id: RUVO, q: 0, r: 0 }).expect(201);
    expect(
      (plain.body as { creature: { hostile: boolean } }).creature.hostile,
    ).toBe(species.hostile);
  });
});
