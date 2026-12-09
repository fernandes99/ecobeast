import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { Item, PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { playOut, type PlayableBattle } from './support/board-play.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// O Vínculo (.specs/bond/01-bond-rules.md). As contas usam as constantes da
// regra, não valores do painel; o Pingente é lido do banco.

const RUVO = 1;
const STARTER_BOND = 120;
const WEAK_ENEMY = { species_id: RUVO, level: 1 };

interface Creature {
  uid: string;
  bond: number;
}

interface BoardBody {
  battle: PlayableBattle & { result: string | null };
  progression: { uid: string; level_before: number; level_after: number }[];
}

describe('Vínculo (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let pendant: Item;
  const users: string[] = [];

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
    pendant = await prisma.item.findFirstOrThrow({
      where: { bondBoost: { not: null } },
      orderBy: { id: 'asc' },
    });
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
    const res = await http()
      .post('/v1/me/starter')
      .set(auth)
      .send({ species_id: RUVO })
      .expect(200);
    return {
      id,
      starter: (res.body.player.party as Creature[])[0]!,
      me: async () =>
        (await http().get('/v1/me').set(auth).expect(200)).body.player
          .party as Creature[],
      hold: (itemId: number) =>
        http()
          .post('/v1/me/items/hold')
          .set(auth)
          .send({
            creature_uid: res.body.player.party[0].uid,
            item_id: itemId,
          }),
      start: (body: object) =>
        http().post('/v1/me/board-battle').set(auth).send(body),
      act: (body: object) =>
        http().post('/v1/me/board-battle/action').set(auth).send(body),
    };
  }

  type User = Awaited<ReturnType<typeof userWithStarter>>;

  async function win(user: User): Promise<number> {
    await prisma.creatureInstance.updateMany({
      where: { playerId: user.id },
      data: { level: 50, currentHp: 150 },
    });
    const first = (await user.start({ enemies: [WEAK_ENEMY] }).expect(201))
      .body as BoardBody;
    const last = await playOut(
      async (body) => (await user.act(body).expect(200)).body as BoardBody,
      first,
    );
    expect(last.battle.result).toBe('victory');
    const progress = last.progression.find(
      (row) => row.uid === user.starter.uid,
    )!;
    return progress.level_after - progress.level_before;
  }

  it('o inicial nasce com 120', async () => {
    const user = await userWithStarter();
    expect(user.starter.bond).toBe(STARTER_BOND);
  });

  it('numa luta vencida, quem lutou sobe 3 mais 2 por nível', async () => {
    const user = await userWithStarter();
    const levels = await win(user);
    const [starter] = await user.me();
    expect(starter!.bond).toBe(STARTER_BOND + 3 + 2 * levels);
  });

  it('com o Pingente, cada ganho sobe 1 a mais', async () => {
    const user = await userWithStarter();
    await prisma.inventoryItem.create({
      data: { playerId: user.id, itemId: pendant.id, quantity: 1 },
    });
    await user.hold(pendant.id).expect(200);
    const levels = await win(user);
    const [starter] = await user.me();
    const boost = pendant.bondBoost!;
    expect(starter!.bond).toBe(STARTER_BOND + 3 + boost + (2 + boost) * levels);
  });
});
