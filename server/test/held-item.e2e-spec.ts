import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { xpYield } from '../src/domain/progression/xp.js';
import { Item, PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { playOut, type PlayableBattle } from './support/board-play.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// Os testes não conferem os valores dos itens: leem do banco, que o dono muda
// no painel.

const RUVO = 1;
const HOLD_PATH = '/v1/me/items/hold';
const NO_ITEM = 'Você não tem esse item.';
const INVALID_ITEM = 'Esse item não existe.';
const NOT_FOUND = 'Ecobeast não encontrado.';
const NOT_HOLDABLE = 'Esse item não pode ser equipado.';
const WEAK_ENEMY = { species_id: RUVO, level: 1 };

interface Creature {
  uid: string;
  held_item_id: number | null;
}

interface Slot {
  item_id: number;
  quantity: number;
}

interface BoardBody {
  battle: PlayableBattle & {
    result: string | null;
    player: {
      team: { held_item_id: number | null }[];
      items: { item_id: number }[];
    };
  };
  events: { type: string; amount?: number; team_index?: number }[];
}

describe('Itens equipáveis (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let ribbon: Item;
  let sap: Item;
  let tonic: Item;
  const users: string[] = [];

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
    ribbon = await prisma.item.findFirstOrThrow({
      where: { xpBoost: { not: null } },
      orderBy: { id: 'asc' },
    });
    sap = await prisma.item.findFirstOrThrow({
      where: { endTurnHeal: { not: null } },
      orderBy: { id: 'asc' },
    });
    tonic = await prisma.item.findFirstOrThrow({
      where: { healAmount: { not: null }, xpBoost: null, endTurnHeal: null },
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
      starter: (res.body.player.party as Creature[])[0]!.uid,
      hold: (creatureUid: string, itemId: number | null) =>
        http()
          .post(HOLD_PATH)
          .set(auth)
          .send({ creature_uid: creatureUid, item_id: itemId }),
      release: (uid: string) =>
        http().post('/v1/me/team/release').set(auth).send({ uid }),
      start: (body: object) =>
        http().post('/v1/me/board-battle').set(auth).send(body),
      act: (body: object) =>
        http().post('/v1/me/board-battle/action').set(auth).send(body),
    };
  }

  type User = Awaited<ReturnType<typeof userWithStarter>>;

  async function give(user: User, item: Item, quantity = 1) {
    await prisma.inventoryItem.upsert({
      where: { playerId_itemId: { playerId: user.id, itemId: item.id } },
      create: { playerId: user.id, itemId: item.id, quantity },
      update: { quantity: { increment: quantity } },
    });
  }

  async function quantityOf(user: User, item: Item): Promise<number> {
    const slot = await prisma.inventoryItem.findUnique({
      where: { playerId_itemId: { playerId: user.id, itemId: item.id } },
    });
    return slot?.quantity ?? 0;
  }

  async function heldBy(uid: string): Promise<number | null> {
    const row = await prisma.creatureInstance.findUniqueOrThrow({
      where: { uid },
      select: { heldItemId: true },
    });
    return row.heldItemId;
  }

  async function storedCopy(user: User): Promise<string> {
    const row = await prisma.creatureInstance.findFirstOrThrow({
      where: { playerId: user.id },
    });
    const created = await prisma.creatureInstance.create({
      data: {
        playerId: user.id,
        speciesId: row.speciesId,
        level: row.level,
        currentXp: row.currentXp,
        currentHp: row.currentHp,
        temperamentId: row.temperamentId,
        traitId: row.traitId,
        gender: row.gender,
        bond: row.bond,
        originalPlayerId: user.id,
        caughtAt: row.caughtAt,
        location: 'storage',
        partySlot: null,
      },
    });
    return created.uid;
  }

  describe('POST /v1/me/items/hold', () => {
    it('equipar tira 1 da Mochila e o jogador volta com o item', async () => {
      const user = await userWithStarter();
      await give(user, ribbon, 2);

      const res = await user.hold(user.starter, ribbon.id).expect(200);

      const party = res.body.player.party as Creature[];
      expect(party[0]!.held_item_id).toBe(ribbon.id);
      const inventory = res.body.player.inventory as Slot[];
      expect(inventory).toContainEqual(
        expect.objectContaining({ item_id: ribbon.id, quantity: 1 }),
      );
      expect(await heldBy(user.starter)).toBe(ribbon.id);
    });

    it('trocar devolve o antigo, e tirar devolve o item', async () => {
      const user = await userWithStarter();
      await give(user, ribbon);
      await give(user, sap);

      await user.hold(user.starter, ribbon.id).expect(200);
      await user.hold(user.starter, sap.id).expect(200);
      expect(await heldBy(user.starter)).toBe(sap.id);
      expect(await quantityOf(user, ribbon)).toBe(1);
      expect(await quantityOf(user, sap)).toBe(0);

      await user.hold(user.starter, null).expect(200);
      expect(await heldBy(user.starter)).toBeNull();
      expect(await quantityOf(user, sap)).toBe(1);
    });

    it('o mesmo item, ou tirar sem item, não muda nada', async () => {
      const user = await userWithStarter();
      await give(user, ribbon, 2);
      await user.hold(user.starter, ribbon.id).expect(200);

      await user.hold(user.starter, ribbon.id).expect(200);
      expect(await quantityOf(user, ribbon)).toBe(1);

      const other = await userWithStarter();
      await other.hold(other.starter, null).expect(200);
      expect(await heldBy(other.starter)).toBeNull();
    });

    it('vale para um Ecobeast do Santuário', async () => {
      const user = await userWithStarter();
      const stored = await storedCopy(user);
      await give(user, sap);

      await user.hold(stored, sap.id).expect(200);

      expect(await heldBy(stored)).toBe(sap.id);
    });

    it('recusa sem o item, item que não se equipa, item inexistente e Ecobeast de outro', async () => {
      const user = await userWithStarter();
      await give(user, tonic);

      const missing = await user.hold(user.starter, ribbon.id).expect(409);
      expect(missing.body.message).toBe(NO_ITEM);

      const notHoldable = await user.hold(user.starter, tonic.id).expect(409);
      expect(notHoldable.body.message).toBe(NOT_HOLDABLE);
      expect(await quantityOf(user, tonic)).toBe(1);

      const invalid = await user.hold(user.starter, 999_999).expect(400);
      expect(invalid.body.message).toBe(INVALID_ITEM);

      const stranger = await userWithStarter();
      await give(user, ribbon);
      const foreign = await user.hold(stranger.starter, ribbon.id).expect(404);
      expect(foreign.body.message).toBe(NOT_FOUND);
      expect(await heldBy(user.starter)).toBeNull();
    });
  });

  it('soltar um Ecobeast com item devolve o item para a Mochila', async () => {
    const user = await userWithStarter();
    const stored = await storedCopy(user);
    await give(user, ribbon);
    await user.hold(stored, ribbon.id).expect(200);
    expect(await quantityOf(user, ribbon)).toBe(0);

    await user.release(stored).expect(200);

    expect(await quantityOf(user, ribbon)).toBe(1);
  });

  it('na luta, o estado traz o item e o XP conta a Fita', async () => {
    const user = await userWithStarter();
    await prisma.creatureInstance.updateMany({
      where: { playerId: user.id },
      data: { level: 50, currentHp: 150 },
    });
    await give(user, ribbon);
    await user.hold(user.starter, ribbon.id).expect(200);

    const first = (await user.start({ enemies: [WEAK_ENEMY] }).expect(201))
      .body as BoardBody;
    expect(first.battle.player.team[0]!.held_item_id).toBe(ribbon.id);
    expect(first.battle.player.items.map((slot) => slot.item_id)).not.toContain(
      ribbon.id,
    );

    const last = await playOut(
      async (body) => (await user.act(body).expect(200)).body as BoardBody,
      first,
    );
    expect(last.battle.result).toBe('victory');
    const { baseXpYield } = await prisma.species.findUniqueOrThrow({
      where: { id: RUVO },
    });
    const boost = ribbon.xpBoost!;
    const gained = last.events.find((event) => event.type === 'xp_gained');
    expect(gained?.amount).toBe(
      Math.floor(xpYield(baseXpYield, WEAK_ENEMY.level) * boost),
    );
  });
});
