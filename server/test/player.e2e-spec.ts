import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { geneRank, minGenesTotal } from '../src/domain/rules/genes.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

const RUVO = 1;
const RUVAK = 2;
const INVALID_NAME = 'Use de 2 a 16 letras, números ou espaços.';
const CREATURE_NOT_FOUND = 'Ecobeast não encontrado.';
const STAT_KEYS = ['atk', 'def', 'hp', 'sp_atk', 'sp_def', 'spd'];
const FACE_ONLY = {
  body_type_id: 1,
  skin_palette_id: 1,
  parts: [{ part_id: 1, palette_id: 2 }],
};
/** Espetado castanho, camiseta vermelha, calça preta, tênis branco e boné vermelho, na ordem de desenho. */
const STARTER_APPEARANCE = {
  body_type_id: 1,
  skin_palette_id: 1,
  parts: [
    { part_id: 1, palette_id: 2 },
    { part_id: 13, palette_id: 22 },
    { part_id: 16, palette_id: 24 },
    { part_id: 10, palette_id: 16 },
    { part_id: 4, palette_id: 2 },
    { part_id: 7, palette_id: 16 },
  ],
};

interface Creature {
  uid: string;
  species_id: number;
  nickname: string;
  level: number;
  current_xp: number;
  level_xp: number;
  next_level_xp: number | null;
  current_hp: number;
  stats: Record<string, number>;
  genes: Record<string, number>;
  genes_total: number;
  genes_rank: { slug: string; name: string };
  training_points: Record<string, number>;
  temperament_id: number;
  trait_id: number;
  gender: string;
  is_prismatic: boolean;
  bond: number;
  skills: { skill_id: number; current_pp: number }[];
  status_condition_id: number | null;
  held_item_id: number | null;
  original_player_id: string;
  caught_at: string;
  caught_zone_id: number | null;
}

describe('Rotas do jogador (e2e)', () => {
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
    const server = () => request(app.getHttpServer());
    return {
      id,
      read: () => server().get('/v1/me').set(auth),
      create: (body: object) => server().post('/v1/me').set(auth).send(body),
      setName: (body: object) =>
        server().put('/v1/me/name').set(auth).send(body),
      starter: (body: object) =>
        server().post('/v1/me/starter').set(auth).send(body),
      remove: () => server().delete('/v1/me').set(auth),
      nickname: (uid: string, body: object) =>
        server().patch(`/v1/me/creatures/${uid}`).set(auth).send(body),
      appearance: (body: object) =>
        server().put('/v1/me/appearance').set(auth).send(body),
      addCoins: (body: object) =>
        server().post('/v1/me/debug/coins').set(auth).send(body),
      addPearls: (body: object) =>
        server().post('/v1/me/debug/pearls').set(auth).send(body),
    };
  }

  async function userWithStarter() {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    const res = await user.starter({ species_id: RUVO }).expect(200);
    return { user, uid: (res.body.player.party[0] as Creature).uid };
  }

  it('sem token, cada rota dá 401', async () => {
    const server = () => request(app.getHttpServer());
    const responses = await Promise.all([
      server().get('/v1/me'),
      server().post('/v1/me').send({ name: 'Ana' }),
      server().post('/v1/me/starter').send({ species_id: RUVO }),
      server().delete('/v1/me'),
      server().patch(`/v1/me/creatures/${randomUUID()}`).send({ nickname: '' }),
      server().put('/v1/me/appearance').send(FACE_ONLY),
      server().put('/v1/me/name').send({ name: 'Ana' }),
    ]);
    for (const res of responses) {
      expect(res.status).toBe(401);
      expect(res.body.message).toBe('Sessão inválida. Entre de novo.');
    }
  });

  it('o Domador novo tem a Mochila vazia', async () => {
    const { user } = await userWithStarter();
    const res = await user.read().expect(200);
    expect(res.body.player.inventory).toEqual([]);
  });

  it('a Mochila vem em ordem de item, com a quantidade', async () => {
    const { user } = await userWithStarter();
    const [first, second] = await prisma.item.findMany({
      orderBy: { id: 'asc' },
      take: 2,
    });
    await prisma.inventoryItem.createMany({
      data: [
        { playerId: user.id, itemId: second!.id, quantity: 3 },
        { playerId: user.id, itemId: first!.id, quantity: 1 },
      ],
    });
    const res = await user.read().expect(200);
    expect(res.body.player.inventory).toEqual([
      { item_id: first!.id, quantity: 1 },
      { item_id: second!.id, quantity: 3 },
    ]);
  });

  it('um token de outra chave dá 401', async () => {
    const other = await createTestTokens();
    await request(app.getHttpServer())
      .get('/v1/me')
      .set('Authorization', `Bearer ${await other.sign(randomUUID())}`)
      .expect(401);
  });

  it('um usuário novo não tem Domador', async () => {
    const user = await newUser();
    const res = await user.read().expect(200);
    expect(res.body).toEqual({ player: null });
  });

  it('cria o Domador com o nome normalizado e 1000 moedas', async () => {
    const user = await newUser();
    const res = await user.create({ name: '  Ana   Maria ' }).expect(201);

    expect(res.body.player).toEqual({
      id: user.id,
      name: 'Ana Maria',
      level: 1,
      xp: 0,
      level_xp: 0,
      next_level_xp: expect.any(Number) as number,
      coins: 1000,
      pearls: 0,
      tamer_effects: [],
      energy: 10,
      energy_next_at: null,
      badges: 0,
      league_run: null,
      created_at: expect.stringMatching(
        /^\d{4}-\d{2}-\d{2}T[\d:.]+Z$/,
      ) as string,
      party: [],
      inventory: [],
      appearance: STARTER_APPEARANCE,
      story_marks: [],
    });
  });

  it('um segundo POST /v1/me dá 409', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    const res = await user.create({ name: 'Outra' }).expect(409);
    expect(res.body.message).toBe('Você já tem um Domador.');
    const read = await user.read().expect(200);
    expect(read.body.player.name).toBe('Ana');
  });

  it('dois POST /v1/me ao mesmo tempo criam um Domador só', async () => {
    const user = await newUser();
    const statuses = (
      await Promise.all([
        user.create({ name: 'Ana' }),
        user.create({ name: 'Ana' }),
      ])
    )
      .map((res) => res.status)
      .sort();
    expect(statuses).toEqual([201, 409]);
  });

  it.each([
    ['curto demais', 'A'],
    ['longo demais', 'A'.repeat(17)],
    ['com símbolo', 'Ana!'],
    ['só de espaços', '     '],
  ])('recusa nome %s', async (_case, name) => {
    const user = await newUser();
    const res = await user.create({ name }).expect(400);
    expect(res.body.message).toBe(INVALID_NAME);
  });

  it('recusa nome que não é texto', async () => {
    const user = await newUser();
    const res = await user.create({ name: 123 }).expect(400);
    expect(res.body.message).toBe(INVALID_NAME);
  });

  describe('o Domador sem nome (liora-intro/01)', () => {
    it('sem nome, cria o Domador com o nome vazio', async () => {
      const user = await newUser();
      const res = await user.create({}).expect(201);
      expect(res.body.player.name).toBe('');
      expect(res.body.player.coins).toBe(1000);
      const read = await user.read().expect(200);
      expect(read.body.player.name).toBe('');
    });

    it('sem corpo, também cria sem nome', async () => {
      const user = await newUser();
      const res = await request(app.getHttpServer())
        .post('/v1/me')
        .set('Authorization', `Bearer ${await tokens.sign(user.id)}`)
        .expect(201);
      expect(res.body.player.name).toBe('');
    });

    it('dá o nome uma vez, normalizado, e recusa a segunda', async () => {
      const user = await newUser();
      await user.create({}).expect(201);
      const named = await user.setName({ name: '  Ana   Maria ' }).expect(200);
      expect(named.body.player.name).toBe('Ana Maria');
      const again = await user.setName({ name: 'Outra' }).expect(409);
      expect(again.body.message).toBe('Seu Domador já tem nome.');
      expect((await user.read()).body.player.name).toBe('Ana Maria');
    });

    it('dois nomes ao mesmo tempo gravam um só', async () => {
      const user = await newUser();
      await user.create({}).expect(201);
      const statuses = (
        await Promise.all([
          user.setName({ name: 'Ana' }),
          user.setName({ name: 'Bia' }),
        ])
      )
        .map((res) => res.status)
        .sort();
      expect(statuses).toEqual([200, 409]);
    });

    it('recusa nome inválido (400) e Domador que não existe (409)', async () => {
      const user = await newUser();
      const missing = await user.setName({ name: 'Ana' }).expect(409);
      expect(missing.body.message).toBe('Crie seu Domador primeiro.');
      await user.create({}).expect(201);
      const invalid = await user.setName({ name: 'A' }).expect(400);
      expect(invalid.body.message).toBe(INVALID_NAME);
      await user.setName({}).expect(400);
    });

    it('um Domador criado com nome não pode receber outro', async () => {
      const user = await newUser();
      await user.create({ name: 'Ana' }).expect(201);
      await user.setName({ name: 'Bia' }).expect(409);
    });
  });

  it('aceita letras acentuadas e números no nome', async () => {
    const user = await newUser();
    const res = await user.create({ name: 'João 2' }).expect(201);
    expect(res.body.player.name).toBe('João 2');
  });

  it('escolher o inicial antes do Domador dá 409', async () => {
    const user = await newUser();
    const res = await user.starter({ species_id: RUVO }).expect(409);
    expect(res.body.message).toBe('Crie seu Domador primeiro.');
  });

  it('espécie fora dos iniciais dá 400', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    const res = await user.starter({ species_id: RUVAK }).expect(400);
    expect(res.body.message).toBe('Esse Ecobeast não pode ser escolhido.');
  });

  it('species_id inválido dá 400', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    await user.starter({ species_id: 'um' }).expect(400);
    await user.starter({}).expect(400);
  });

  it('escolhe o inicial, grava no banco e devolve o mesmo na leitura', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);

    const res = await user.starter({ species_id: RUVO }).expect(200);
    const party = res.body.player.party as Creature[];
    expect(party).toHaveLength(1);
    const creature = party[0]!;

    expect(creature.species_id).toBe(RUVO);
    expect(creature.nickname).toBe('');
    expect(creature.level).toBe(5);
    expect(creature.is_prismatic).toBe(false);
    expect(creature.bond).toBe(120);
    expect(creature.original_player_id).toBe(user.id);
    expect(creature.status_condition_id).toBeNull();
    expect(creature.held_item_id).toBeNull();
    expect(creature.caught_zone_id).toBeNull();
    expect(['male', 'female', 'none']).toContain(creature.gender);

    expect(Object.keys(creature.stats).sort()).toEqual(STAT_KEYS);
    expect(Object.keys(creature.genes).sort()).toEqual(STAT_KEYS);
    expect(Object.keys(creature.training_points).sort()).toEqual(STAT_KEYS);
    for (const key of STAT_KEYS) {
      expect(creature.genes[key]).toBeGreaterThanOrEqual(0);
      expect(creature.genes[key]).toBeLessThanOrEqual(31);
      expect(creature.training_points[key]).toBe(0);
      expect(creature.stats[key]).toBeGreaterThan(0);
    }
    expect(creature.current_hp).toBe(creature.stats['hp']);
    expect(creature.skills.length).toBeGreaterThanOrEqual(1);
    expect(creature.skills.length).toBeLessThanOrEqual(4);

    const read = await user.read().expect(200);
    expect(read.body.player).toEqual(res.body.player);

    const row = await prisma.creatureInstance.findMany({
      where: { playerId: user.id },
      include: { stats: true, skills: true },
    });
    expect(row).toHaveLength(1);
    expect(row[0]!.location).toBe('party');
    expect(row[0]!.partySlot).toBe(1);
    expect(row[0]!.caughtZoneId).toBeNull();
    expect(row[0]!.stats).toHaveLength(6);
    expect(row[0]!.skills).toHaveLength(creature.skills.length);
  });

  it('as Técnicas vêm com o PP cheio e o Traço não é oculto', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    const res = await user.starter({ species_id: RUVO }).expect(200);
    const creature = res.body.player.party[0] as Creature;

    const skills = await prisma.skill.findMany({
      where: { id: { in: creature.skills.map((skill) => skill.skill_id) } },
    });
    for (const slot of creature.skills) {
      const skill = skills.find((row) => row.id === slot.skill_id);
      expect(slot.current_pp).toBe(skill?.maxPp);
    }
    const trait = await prisma.speciesTrait.findFirstOrThrow({
      where: { speciesId: RUVO, traitId: creature.trait_id },
    });
    expect(trait.isHidden).toBe(false);
  });

  it('um segundo inicial dá 409', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    await user.starter({ species_id: RUVO }).expect(200);
    const res = await user.starter({ species_id: RUVO }).expect(409);
    expect(res.body.message).toBe('Você já escolheu seu Ecobeast.');
  });

  it('dois iniciais ao mesmo tempo terminam com uma criatura só', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);

    const responses = await Promise.all([
      user.starter({ species_id: RUVO }),
      user.starter({ species_id: RUVO }),
    ]);

    expect(responses.map((res) => res.status).sort()).toEqual([200, 409]);
    const loser = responses.find((res) => res.status === 409);
    expect(loser?.body.message).toBe('Você já escolheu seu Ecobeast.');
    const count = await prisma.creatureInstance.count({
      where: { playerId: user.id },
    });
    expect(count).toBe(1);
  });

  it('o inicial nasce no começo do nível e traz o XP do próximo', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    const res = await user.starter({ species_id: RUVO }).expect(200);
    const creature = res.body.player.party[0] as Creature;

    expect(creature.level_xp).toBe(creature.current_xp);
    expect(creature.next_level_xp).toBeGreaterThan(creature.level_xp);
  });

  it('o inicial traz a pontuação e a raridade dos Genes', async () => {
    const { user } = await userWithStarter();
    const res = await user.read().expect(200);
    const creature = res.body.player.party[0] as Creature;

    const sum = Object.values(creature.genes).reduce((a, b) => a + b, 0);
    expect(creature.genes_total).toBe(sum);
    expect(creature.genes_rank).toEqual(geneRank(sum));
  });

  it('o inicial nasce Raro ou melhor (hub-start/21)', async () => {
    const { user } = await userWithStarter();
    const res = await user.read().expect(200);
    const creature = res.body.player.party[0] as Creature;

    expect(creature.genes_total).toBeGreaterThanOrEqual(minGenesTotal(0));
    expect(['rare', 'epic', 'exceptional']).toContain(creature.genes_rank.slug);
  });

  it('grava o apelido normalizado e devolve o jogador', async () => {
    const { user, uid } = await userWithStarter();

    const res = await user
      .nickname(uid, { nickname: '  Chama   Viva ' })
      .expect(200);
    expect(res.body.player.party[0].nickname).toBe('Chama Viva');

    const read = await user.read().expect(200);
    expect(read.body.player).toEqual(res.body.player);
  });

  it.each([
    ['vazio', ''],
    ['só de espaços', '   '],
  ])('apelido %s remove o apelido', async (_case, nickname) => {
    const { user, uid } = await userWithStarter();
    await user.nickname(uid, { nickname: 'Brasa' }).expect(200);

    const res = await user.nickname(uid, { nickname }).expect(200);

    expect(res.body.player.party[0].nickname).toBe('');
    const row = await prisma.creatureInstance.findUniqueOrThrow({
      where: { uid },
    });
    expect(row.nickname).toBeNull();
  });

  it.each([
    ['curto demais', 'A'],
    ['longo demais', 'A'.repeat(17)],
    ['com símbolo', 'Fogo!'],
  ])('recusa apelido %s', async (_case, nickname) => {
    const { user, uid } = await userWithStarter();
    const res = await user.nickname(uid, { nickname }).expect(400);
    expect(res.body.message).toBe(INVALID_NAME);
  });

  it('recusa corpo sem apelido ou com apelido que não é texto', async () => {
    const { user, uid } = await userWithStarter();
    const empty = await user.nickname(uid, {}).expect(400);
    expect(empty.body.message).toBe(INVALID_NAME);
    const number = await user.nickname(uid, { nickname: 5 }).expect(400);
    expect(number.body.message).toBe(INVALID_NAME);
  });

  it('a criatura de outro Domador dá 404 e não muda', async () => {
    const { uid } = await userWithStarter();
    const { user: other } = await userWithStarter();

    const res = await other.nickname(uid, { nickname: 'Roubado' }).expect(404);

    expect(res.body.message).toBe(CREATURE_NOT_FOUND);
    const row = await prisma.creatureInstance.findUniqueOrThrow({
      where: { uid },
    });
    expect(row.nickname).toBeNull();
  });

  it.each([
    ['que não existe', randomUUID()],
    ['malformado', 'abc'],
  ])('uid %s dá 404', async (_case, uid) => {
    const { user } = await userWithStarter();
    const res = await user.nickname(uid, { nickname: 'Brasa' }).expect(404);
    expect(res.body.message).toBe(CREATURE_NOT_FOUND);
  });

  it('um Domador não enxerga o outro', async () => {
    const ana = await newUser();
    const bia = await newUser();
    await ana.create({ name: 'Ana' }).expect(201);
    const res = await bia.read().expect(200);
    expect(res.body.player).toBeNull();
  });

  it('DELETE /v1/me apaga o Domador e o que é dele', async () => {
    const user = await newUser();
    await user.create({ name: 'Ana' }).expect(201);
    await user.starter({ species_id: RUVO }).expect(200);

    await user.remove().expect(204);

    const read = await user.read().expect(200);
    expect(read.body).toEqual({ player: null });
    const count = await prisma.creatureInstance.count({
      where: { playerId: user.id },
    });
    expect(count).toBe(0);
  });

  it('DELETE /v1/me sem Domador também dá 204', async () => {
    const user = await newUser();
    await user.remove().expect(204);
  });

  describe('as moedas de depuração (debug-panels/02)', () => {
    it('somam as moedas e não contam nas moedas ganhas', async () => {
      const { user } = await userWithStarter();
      const before = (await user.read().expect(200)).body.player
        .coins as number;
      const res = await user.addCoins({ amount: 1000 }).expect(200);
      expect(res.body.player.coins).toBe(before + 1000);
      expect(
        await prisma.playerCounter.findMany({ where: { playerId: user.id } }),
      ).toEqual([]);
    });

    it('0 e 1.000.001 dão 400', async () => {
      const { user } = await userWithStarter();
      for (const amount of [0, 1_000_001, 1.5]) {
        const res = await user.addCoins({ amount }).expect(400);
        expect(res.body.message).toBe('Quantidade inválida.');
      }
    });

    it('sem Domador dá 409', async () => {
      const user = await newUser();
      const res = await user.addCoins({ amount: 10 }).expect(409);
      expect(res.body.message).toBe('Crie seu Domador primeiro.');
    });
  });

  describe('as Pérolas de depuração (premium-currency/01)', () => {
    it('um Domador novo tem 0 Pérolas', async () => {
      const { user } = await userWithStarter();
      expect((await user.read().expect(200)).body.player.pearls).toBe(0);
    });

    it('somam as Pérolas e gravam a linha debug', async () => {
      const { user } = await userWithStarter();
      const res = await user.addPearls({ amount: 100 }).expect(200);
      expect(res.body.player.pearls).toBe(100);
      expect(
        await prisma.pearlLedgerEntry.findMany({
          where: { playerId: user.id },
        }),
      ).toMatchObject([{ amount: 100, balanceAfter: 100, reason: 'debug' }]);
    });

    it('0 e 100.001 dão 400', async () => {
      const { user } = await userWithStarter();
      for (const amount of [0, 100_001, 1.5]) {
        const res = await user.addPearls({ amount }).expect(400);
        expect(res.body.message).toBe('Quantidade inválida.');
      }
    });

    it('sem Domador dá 409', async () => {
      const user = await newUser();
      const res = await user.addPearls({ amount: 10 }).expect(409);
      expect(res.body.message).toBe('Crie seu Domador primeiro.');
    });
  });

  describe('a aparência (tamer-appearance/01)', () => {
    it('o Domador novo vem com o corpo 1, a pele 1 e o visual inicial (tamer-appearance/05)', async () => {
      const user = await newUser();
      const res = await user.create({ name: 'Ana' }).expect(201);
      expect(res.body.player.appearance).toEqual(STARTER_APPEARANCE);
      const read = await user.read().expect(200);
      expect(read.body.player.appearance).toEqual(STARTER_APPEARANCE);
    });

    it('troca a aparência e a devolve igual na leitura', async () => {
      const user = await newUser();
      await user.create({ name: 'Ana' }).expect(201);
      const female = { ...STARTER_APPEARANCE, body_type_id: 2 };
      const res = await user.appearance(female).expect(200);
      expect(res.body.player.appearance).toEqual(female);
      const read = await user.read().expect(200);
      expect(read.body.player.appearance).toEqual(female);
    });

    it('veste o guarda-roupa e devolve as peças na ordem de desenho (tamer-appearance/04)', async () => {
      const user = await newUser();
      await user.create({ name: 'Ana' }).expect(201);
      const outfit = {
        body_type_id: 2,
        skin_palette_id: 6,
        parts: [
          { part_id: 5, palette_id: 11 },
          { part_id: 15, palette_id: 20 },
          { part_id: 2, palette_id: 2 },
          { part_id: 10, palette_id: 24 },
          { part_id: 17, palette_id: 22 },
          { part_id: 8, palette_id: 18 },
        ],
      };
      const res = await user.appearance(outfit).expect(200);
      expect(
        res.body.player.appearance.parts.map(
          (p: { part_id: number }) => p.part_id,
        ),
      ).toEqual([2, 15, 17, 10, 5, 8]);
    });

    it('sem Domador dá 409', async () => {
      const user = await newUser();
      const res = await user.appearance(FACE_ONLY).expect(409);
      expect(res.body.message).toBe('Crie seu Domador primeiro.');
    });

    it.each<[string, object, string]>([
      ['corpo que não existe', { body_type_id: 999 }, 'Esse corpo não existe.'],
      [
        'corpo de criança (village-crowd/02)',
        { body_type_id: 3 },
        'Esse corpo é só de NPC.',
      ],
      [
        'pele que não é de pele',
        { skin_palette_id: 2 },
        'Essa cor de pele não existe.',
      ],
      [
        'peça que não existe',
        { parts: [...FACE_ONLY.parts, { part_id: 99999 }] },
        'A peça 99999 não existe.',
      ],
      [
        'duas peças no mesmo lugar',
        { parts: [...FACE_ONLY.parts, ...FACE_ONLY.parts] },
        'Duas peças no mesmo lugar: Rosto.',
      ],
      ['sem rosto', { parts: [] }, 'Escolha um Rosto.'],
      [
        'saia no corpo masculino',
        {
          parts: [...FACE_ONLY.parts, { part_id: 15, palette_id: 3 }],
        },
        'A peça Saia não serve no corpo Masculino.',
      ],
      [
        'cabelo sem cor',
        { parts: [...FACE_ONLY.parts, { part_id: 3 }] },
        'Escolha uma cor para Cabelo.',
      ],
      [
        'cabelo com cor de roupa',
        { parts: [...FACE_ONLY.parts, { part_id: 3, palette_id: 3 }] },
        'A cor 3 não serve para Cabelo.',
      ],
      [
        'rosto com cor de roupa',
        { parts: [{ part_id: 1, palette_id: 3 }] },
        'A cor 3 não serve para Rosto.',
      ],
      [
        'rosto sem cor (tamer-looks/08)',
        { parts: [{ part_id: 1, palette_id: null }] },
        'Escolha uma cor para Rosto.',
      ],
    ])('recusa %s e não muda nada', async (_name, change, message) => {
      const user = await newUser();
      await user.create({ name: 'Ana' }).expect(201);
      const res = await user
        .appearance({ ...FACE_ONLY, ...change })
        .expect(400);
      expect(res.body.message).toBe(message);
      const read = await user.read().expect(200);
      expect(read.body.player.appearance).toEqual(STARTER_APPEARANCE);
    });

    it('recusa corpo sem a lista de peças', async () => {
      const user = await newUser();
      await user.create({ name: 'Ana' }).expect(201);
      const res = await user
        .appearance({ body_type_id: 1, skin_palette_id: 1 })
        .expect(400);
      expect(res.body.message).toContain('`parts` deve ser uma lista.');
    });

    it('apagar o progresso apaga as peças vestidas', async () => {
      const user = await newUser();
      await user.create({ name: 'Ana' }).expect(201);
      await user.remove().expect(204);
      const count = await prisma.playerAppearancePart.count({
        where: { playerId: user.id },
      });
      expect(count).toBe(0);
    });
  });

  it('as rotas aparecem na documentação com o cadeado', async () => {
    const doc = await request(app.getHttpServer())
      .get('/docs/openapi.json')
      .expect(200);
    const me = doc.body.paths['/v1/me'];
    for (const operation of [me.get, me.post, me.delete]) {
      expect(operation.tags).toEqual(['Jogador']);
      expect(operation.security).toEqual([{ bearer: [] }]);
    }
    expect(doc.body.paths['/v1/me/starter'].post.security).toEqual([
      { bearer: [] },
    ]);
    const nickname = doc.body.paths['/v1/me/creatures/{uid}'].patch;
    expect(nickname.tags).toEqual(['Jogador']);
    expect(nickname.security).toEqual([{ bearer: [] }]);
    const appearance = doc.body.paths['/v1/me/appearance'].put;
    expect(appearance.tags).toEqual(['Jogador']);
    expect(appearance.security).toEqual([{ bearer: [] }]);
    expect(appearance.responses['400'].description).toContain(
      'Escolha um Rosto.',
    );
    expect(
      doc.body.components.schemas.PlayerDto.properties.appearance,
    ).toBeDefined();
    const creature = doc.body.components.schemas.CreatureDto.properties;
    expect(creature.level_xp.description).toBeTruthy();
    expect(creature.next_level_xp.nullable).toBe(true);
    expect(creature.genes_total.description).toBeTruthy();
    expect(creature.genes_rank).toBeDefined();
  });
});
