import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import {
  GooglePlayApi,
  ProductPurchase,
  VoidedPurchase,
} from '../src/pearls/google-play.js';
import { PearlRefundsService } from '../src/pearls/pearl-refunds.service.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

const PURCHASE_PATH = '/v1/me/pearls/purchase';
const INVALID_PURCHASE = 'Essa compra não foi encontrada na Google Play.';
const NOT_PAID = 'O pagamento dessa compra ainda não foi concluído.';
const NO_PLAYER = 'Crie seu Domador primeiro.';
const STORE_OFF = 'A compra de Pérolas ainda não está disponível.';

/** A Google Play de mentira: as compras ficam num mapa por produto e token. */
class FakeGooglePlay extends GooglePlayApi {
  configured = true;
  purchases = new Map<string, ProductPurchase>();
  voided: VoidedPurchase[] = [];
  consumed: string[] = [];

  add(
    productId: string,
    token: string,
    purchase: Partial<ProductPurchase> = {},
  ) {
    const orderId = `GPA.${randomUUID()}`;
    this.purchases.set(`${productId}/${token}`, {
      orderId,
      purchaseState: 0,
      consumptionState: 0,
      quantity: 1,
      ...purchase,
    });
    return orderId;
  }

  getPurchase(productId: string, token: string) {
    return Promise.resolve(this.purchases.get(`${productId}/${token}`) ?? null);
  }

  consume(productId: string, token: string) {
    const purchase = this.purchases.get(`${productId}/${token}`);
    if (purchase) purchase.consumptionState = 1;
    this.consumed.push(token);
    return Promise.resolve();
  }

  voidedPurchases() {
    return Promise.resolve(this.voided);
  }
}

describe('Compra de Pérolas (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let google: FakeGooglePlay;
  let small: { productId: string; total: number };
  let big: { productId: string; total: number };
  const users: string[] = [];

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    google = new FakeGooglePlay();
    app = await createTestApp({
      tokenVerifier: tokens.verifier,
      googlePlay: google,
    });
    const packs = await prisma.pearlPack.findMany({
      orderBy: { sortOrder: 'asc' },
    });
    const pick = (pack: (typeof packs)[number]) => ({
      productId: pack.productId,
      total: pack.pearls + pack.bonusPearls,
    });
    small = pick(packs[0]);
    big = pick(packs[packs.length - 1]);
  });

  afterAll(async () => {
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  async function newUser(create = true) {
    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    if (create) {
      await request(app.getHttpServer())
        .post('/v1/me')
        .set(auth)
        .send({ name: 'Ana' })
        .expect(201);
    }
    return {
      id,
      buy: (product_id: string, purchase_token: string) =>
        request(app.getHttpServer())
          .post(PURCHASE_PATH)
          .set(auth)
          .send({ product_id, purchase_token }),
    };
  }

  const pearlsOf = async (id: string) =>
    (await prisma.player.findUniqueOrThrow({ where: { id } })).pearls;
  const ledgerOf = (id: string) =>
    prisma.pearlLedgerEntry.findMany({
      where: { playerId: id },
      orderBy: { id: 'asc' },
    });

  it('soma as Pérolas do pacote, grava a linha purchase e consome a compra', async () => {
    const user = await newUser();
    const token = randomUUID();
    const orderId = google.add(small.productId, token);

    const response = await user.buy(small.productId, token).expect(200);

    expect(response.body.player.pearls).toBe(small.total);
    expect(await pearlsOf(user.id)).toBe(small.total);
    const ledger = await ledgerOf(user.id);
    expect(ledger).toHaveLength(1);
    expect(ledger[0]).toMatchObject({
      reason: 'purchase',
      amount: small.total,
      balanceAfter: small.total,
      storeOrderId: orderId,
      quantity: 1,
    });
    expect(google.consumed).toContain(token);
  });

  it('a mesma compra mandada duas vezes soma uma vez só', async () => {
    const user = await newUser();
    const token = randomUUID();
    google.add(big.productId, token);

    await user.buy(big.productId, token).expect(200);
    const again = await user.buy(big.productId, token).expect(200);

    expect(again.body.player.pearls).toBe(big.total);
    expect(await ledgerOf(user.id)).toHaveLength(1);
  });

  it('dois avisos da mesma compra ao mesmo tempo somam uma vez só', async () => {
    const user = await newUser();
    const token = randomUUID();
    google.add(small.productId, token);

    const results = await Promise.all([
      user.buy(small.productId, token),
      user.buy(small.productId, token),
    ]);

    expect(results.map((result) => result.status)).toEqual([200, 200]);
    expect(await pearlsOf(user.id)).toBe(small.total);
  });

  it('uma compra de quantidade 2 soma o pacote duas vezes', async () => {
    const user = await newUser();
    const token = randomUUID();
    google.add(small.productId, token, { quantity: 2 });

    await user.buy(small.productId, token).expect(200);

    expect(await pearlsOf(user.id)).toBe(small.total * 2);
  });

  it('recusa um token falso, de outro produto ou de um pacote que não existe', async () => {
    const user = await newUser();
    const token = randomUUID();
    google.add(small.productId, token);

    for (const [productId, purchaseToken] of [
      [small.productId, 'token-falso'],
      [big.productId, token],
      ['pearls_que_nao_existe', token],
      ['Produto Inválido', token],
    ]) {
      const response = await user.buy(productId, purchaseToken).expect(400);
      expect(response.body.message).toBe(INVALID_PURCHASE);
    }
    expect(await pearlsOf(user.id)).toBe(0);
  });

  it('recusa uma compra pendente ou já consumida sem ter sido somada aqui', async () => {
    const user = await newUser();
    const pending = randomUUID();
    const consumed = randomUUID();
    google.add(small.productId, pending, { purchaseState: 2 });
    google.add(small.productId, consumed, { consumptionState: 1 });

    expect(
      (await user.buy(small.productId, pending).expect(400)).body.message,
    ).toBe(NOT_PAID);
    expect(
      (await user.buy(small.productId, consumed).expect(400)).body.message,
    ).toBe(INVALID_PURCHASE);
    expect(await pearlsOf(user.id)).toBe(0);
  });

  it('a compra de outro Domador não soma para quem manda o token dele', async () => {
    const owner = await newUser();
    const other = await newUser();
    const token = randomUUID();
    google.add(small.productId, token);
    await owner.buy(small.productId, token).expect(200);

    const response = await other.buy(small.productId, token).expect(400);

    expect(response.body.message).toBe(INVALID_PURCHASE);
    expect(await pearlsOf(other.id)).toBe(0);
  });

  it('sem Domador, responde 409', async () => {
    const user = await newUser(false);
    const token = randomUUID();
    google.add(small.productId, token);

    const response = await user.buy(small.productId, token).expect(409);

    expect(response.body.message).toBe(NO_PLAYER);
  });

  it('o reembolso tira as Pérolas até 0, grava o valor inteiro e não repete', async () => {
    const user = await newUser();
    const token = randomUUID();
    const orderId = google.add(big.productId, token);
    await user.buy(big.productId, token).expect(200);
    const spent = 7;
    await prisma.player.update({
      where: { id: user.id },
      data: { pearls: { decrement: big.total - spent } },
    });
    google.voided = [{ orderId }, { orderId: 'GPA.sem-compra-aqui' }];
    const refunds = app.get(PearlRefundsService);

    expect(await refunds.check()).toBe(1);
    expect(await refunds.check()).toBe(0);

    expect(await pearlsOf(user.id)).toBe(0);
    const refund = (await ledgerOf(user.id)).filter(
      (row) => row.reason === 'refund',
    );
    expect(refund).toHaveLength(1);
    expect(refund[0]).toMatchObject({
      amount: -big.total,
      balanceAfter: 0,
      storeOrderId: orderId,
    });
    google.voided = [];
  });

  it('o reembolso com saldo de sobra tira só o valor da compra', async () => {
    const user = await newUser();
    const token = randomUUID();
    const orderId = google.add(small.productId, token);
    await user.buy(small.productId, token).expect(200);
    await prisma.player.update({
      where: { id: user.id },
      data: { pearls: { increment: 100 } },
    });
    google.voided = [{ orderId }];

    await app.get(PearlRefundsService).check();

    expect(await pearlsOf(user.id)).toBe(100);
    google.voided = [];
  });
});

describe('Compra de Pérolas sem a chave do Google (e2e)', () => {
  let app: INestApplication<App>;
  let tokens: TestTokens;

  beforeAll(async () => {
    tokens = await createTestTokens();
    app = await createTestApp({
      tokenVerifier: tokens.verifier,
      env: { GOOGLE_PLAY_SERVICE_ACCOUNT: '' },
    });
  });

  afterAll(async () => {
    await app.close();
  });

  it('responde 503 antes de falar com o Google', async () => {
    const response = await request(app.getHttpServer())
      .post(PURCHASE_PATH)
      .set({ Authorization: `Bearer ${await tokens.sign(randomUUID())}` })
      .send({ product_id: 'pearls_50', purchase_token: 'qualquer' })
      .expect(503);

    expect(response.body.message).toBe(STORE_OFF);
  });
});
