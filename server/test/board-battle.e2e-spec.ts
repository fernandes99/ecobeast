import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { BattleStore } from '../src/battle/battle.store.js';
import type { BattleEvent } from '../src/domain/battle/types.js';
import { hexDistance } from '../src/domain/exploration/hex.js';
import { ExplorationStore } from '../src/exploration/exploration.store.js';
import { Item, Prisma, PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import {
  attackVez,
  fleeVez,
  playOut as playBoard,
  waitVez,
} from './support/board-play.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';
import { HERE, placeWild } from './support/wild.js';

const RUVO = 1;
const INVALID_ENEMY_TEXT = 'Esse inimigo não existe.';
const NO_BATTLE = 'Nenhuma batalha em andamento.';
const CANNOT_REACH = 'Não dá para chegar lá.';
/** Bem mais vezes do que uma luta precisa; só evita um teste sem fim. */
const MAX_VEZES = 80;

interface Cell {
  q: number;
  r: number;
}

interface BoardBody {
  battle: {
    weather: {
      id: number;
      element_id: number | null;
      bonus_percent: number;
    } | null;
    phase: string;
    result: string | null;
    round: number;
    board: {
      cells: Cell[];
      zones: { player: Cell[]; enemy: Cell[] };
      columns: number;
      rows: number;
    };
    marks: unknown[];
    queue: { side: string; position: number }[];
    player: {
      cells: (Cell | null)[];
      entry_cells: Cell[];
      pending_positions: number[];
      team: {
        hp: number;
        skills: { current_pp: number; cooldown_left: number }[];
      }[];
    };
    enemy: {
      cells: (Cell | null)[];
      actives: ({ berry_item_id: number | null } | null)[];
    };
  };
  events: BattleEvent[];
  captured_to: string | null;
  spawn_id: number | null;
  progression: {
    team_index: number;
    level_after: number;
    evolution: { species_id: number } | null;
  }[];
}

type Battle = BoardBody['battle'];

describe('Rotas da luta no tabuleiro (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let sphere: Item;
  const users: string[] = [];

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
    sphere = await prisma.item.findFirstOrThrow({
      where: { captureBonus: { not: null } },
    });
  });

  afterAll(async () => {
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  async function userWithStarter(
    data: Prisma.CreatureInstanceUncheckedUpdateManyInput = {},
  ) {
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
    await prisma.creatureInstance.updateMany({ where: { playerId: id }, data });
    return {
      id,
      token: auth.Authorization.slice('Bearer '.length),
      start: (body: object) =>
        http().post('/v1/me/board-battle').set(auth).send(body),
      wild: (body: object = HERE) =>
        http().post('/v1/me/board-battle/wild').set(auth).send(body),
      act: (body: object) =>
        http().post('/v1/me/board-battle/action').set(auth).send(body),
      evolve: (uid: string, body: object) =>
        http().post(`/v1/me/creatures/${uid}/evolution`).set(auth).send(body),
    };
  }

  type User = Awaited<ReturnType<typeof userWithStarter>>;

  async function addCreature(
    user: User,
    partySlot: number,
    data: Partial<Prisma.CreatureInstanceUncheckedCreateInput> = {},
  ) {
    const row = await prisma.creatureInstance.findFirstOrThrow({
      where: { playerId: user.id },
      include: { stats: true, skills: true },
    });
    return prisma.creatureInstance.create({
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
        location: 'party',
        partySlot,
        originalPlayerId: user.id,
        caughtAt: row.caughtAt,
        stats: {
          create: row.stats.map(({ statId, genes, trainingPoints }) => ({
            statId,
            genes,
            trainingPoints,
          })),
        },
        skills: {
          create: row.skills.map(({ slot, skillId, currentPp }) => ({
            slot,
            skillId,
            currentPp,
          })),
        },
        ...data,
      },
    });
  }

  async function start(user: User, body: object): Promise<BoardBody> {
    return (await user.start(body).expect(201)).body as BoardBody;
  }

  async function act(user: User, body: object): Promise<BoardBody> {
    return (await user.act(body).expect(200)).body as BoardBody;
  }

  /** Nível 100: joga antes de um selvagem de nível 1 e aguenta qualquer golpe dele. */
  const strongUser = () => userWithStarter({ level: 100, currentHp: 150 });
  const WEAK_ENEMY = { species_id: RUVO, level: 1 };
  /** Aguenta um Arranhão de nível 100, até crítico; pode jogar antes do jogador. */
  const TOUGH_ENEMY = { species_id: RUVO, level: 70 };

  const playOut = (
    user: User,
    first: BoardBody,
    vez?: (battle: Battle) => object,
  ): Promise<BoardBody> => playBoard((body) => act(user, body), first, vez);

  async function team(user: User) {
    return prisma.creatureInstance.findMany({
      where: { playerId: user.id },
      orderBy: { partySlot: 'asc' },
      include: { skills: { orderBy: { slot: 'asc' } }, statusCondition: true },
    });
  }

  async function expectTeamSaved(user: User, battle: Battle): Promise<void> {
    const rows = await team(user);
    expect(rows.map((row) => row.currentHp)).toEqual(
      battle.player.team.map((creature) => creature.hp),
    );
    expect(
      rows.map((row) => row.skills.map((skill) => skill.currentPp)),
    ).toEqual(
      battle.player.team.map((creature) =>
        creature.skills.map((skill) => skill.current_pp),
      ),
    );
  }

  async function coinsOf(user: User): Promise<number> {
    return (await prisma.player.findUniqueOrThrow({ where: { id: user.id } }))
      .coins;
  }

  it('um 1×1 de teste traz o tabuleiro, as áreas, onde cada um está e a fila', async () => {
    const user = await strongUser();
    const body = await start(user, { enemies: [WEAK_ENEMY] });
    const { columns, rows, cells, zones } = body.battle.board;
    for (const side of [columns, rows]) {
      expect(side).toBeGreaterThanOrEqual(4);
      expect(side).toBeLessThanOrEqual(10);
    }
    expect(cells.length).toBeLessThanOrEqual(columns * rows);
    expect(cells.length).toBeGreaterThanOrEqual(
      Math.ceil(columns * rows * 0.8),
    );
    expect(zones.player.length).toBeGreaterThan(0);
    expect(zones.enemy.length).toBeGreaterThan(0);
    const [player] = body.battle.player.cells;
    const [enemy] = body.battle.enemy.cells;
    expect(hexDistance(player!, enemy!)).toBe(3);
    expect(body.battle.queue[0]).toEqual({ side: 'player', position: 0 });
    expect(body.battle.round).toBe(1);
    for (const skill of body.battle.player.team[0]!.skills) {
      expect(skill.cooldown_left).toBe(0);
    }
    expect(body.events.at(-1)).toEqual({
      type: 'vez_started',
      side: 'player',
      position: 0,
    });
  });

  it('chegar ao lado do selvagem e usar Arranhão traz a vez dele junto', async () => {
    const user = await strongUser();
    let body = await start(user, { enemies: [TOUGH_ENEMY] });
    const scratched = (events: BattleEvent[]) =>
      events.some(
        (event) => event.type === 'skill_used' && event.side === 'player',
      );
    for (let vez = 0; vez < MAX_VEZES && !scratched(body.events); vez++) {
      body = await act(user, attackVez(body.battle));
    }
    expect(body.events.map((event) => event.type)).toContain('damage');
    expect(body.events).toContainEqual(
      expect.objectContaining({ type: 'vez_started', side: 'enemy' }),
    );
  });

  it('andar 1 hexágono funciona; 2 é recusado com 400, e a luta segue igual', async () => {
    const user = await strongUser();
    const started = await start(user, { enemies: [WEAK_ENEMY] });
    const from = started.battle.player.cells[0]!;
    const res = await user
      .act({
        position: 0,
        move: { q: from.q, r: from.r - 2 },
        action: { type: 'wait' },
      })
      .expect(400);
    expect(res.body.message).toBe(CANNOT_REACH);
    const step = { q: from.q, r: from.r - 1 };
    const body = await act(user, {
      position: 0,
      move: step,
      action: { type: 'wait' },
    });
    expect(body.battle.player.cells).toEqual([step]);
  });

  it('corpo sem action fora do choose_next é malformado', async () => {
    const user = await strongUser();
    await start(user, { enemies: [WEAK_ENEMY] });
    const res = await user.act({ position: 0 }).expect(400);
    expect(res.body.message).toBe('Ação inválida.');
  });

  it('a Semente sem o hexágono do alvo é malformada', async () => {
    const user = await strongUser();
    await start(user, { enemies: [WEAK_ENEMY] });
    const res = await user
      .act({ position: 0, action: { type: 'capture', item_id: sphere.id } })
      .expect(400);
    expect(res.body.message).toBe('Ação inválida.');
  });

  it('quem entra sem o hexágono é malformado', async () => {
    const user = await strongUser();
    await start(user, { enemies: [WEAK_ENEMY] });
    const res = await user
      .act({ entries: [{ position: 0, team_index: 1 }] })
      .expect(400);
    expect(res.body.message).toBe('Ação inválida.');
  });

  it('num 2×2, quem cai com reserva espera a escolha, e o novo entra no hexágono escolhido', async () => {
    const user = await userWithStarter({ currentHp: 1 });
    await addCreature(user, 2, { currentHp: 1 });
    await addCreature(user, 3);
    const strong = { species_id: RUVO, level: 100 };
    let body = await start(user, { enemies: [strong, strong], slots: 2 });
    for (let vez = 0; vez < MAX_VEZES; vez++) {
      if (body.battle.phase !== 'choose_action') break;
      const head = body.battle.queue[0]!;
      body = await act(user, {
        position: head.position,
        action: { type: 'wait' },
      });
    }
    expect(body.battle.phase).toBe('choose_next');
    const position = body.battle.player.pending_positions[0]!;
    const cell = body.battle.player.entry_cells.at(-1)!;
    const after = await act(user, {
      entries: [{ position, team_index: 2, cell }],
    });
    expect(after.events).toContainEqual(
      expect.objectContaining({
        type: 'creature_entered',
        side: 'player',
        position,
        team_index: 2,
        cell,
      }),
    );
  });

  it('uma Semente no selvagem a 3 hexágonos captura, e ele entra na equipe', async () => {
    const user = await strongUser();
    await prisma.inventoryItem.create({
      data: { playerId: user.id, itemId: sphere.id, quantity: 1 },
    });
    const started = await start(user, { enemies: [WEAK_ENEMY] });
    const { catalog } = app.get(BattleStore).get(user.id)!;
    catalog.captureRates.set(RUVO, 100);
    catalog.items.get(sphere.id)!.captureBonus = 1000;
    const body = await act(user, {
      position: 0,
      action: {
        type: 'capture',
        item_id: sphere.id,
        target: started.battle.enemy.cells[0]!,
      },
    });
    expect(body.battle.result).toBe('captured');
    expect(body.captured_to).toBe('party');
    const team = await prisma.creatureInstance.findMany({
      where: { playerId: user.id },
      orderBy: { partySlot: 'asc' },
    });
    expect(team).toHaveLength(2);
    // bond/01: o capturado nasce com o Vínculo sorteado de 40 a 120.
    expect(team[1]!.bond).toBeGreaterThanOrEqual(40);
    expect(team[1]!.bond).toBeLessThanOrEqual(120);
  });

  it('com a equipe cheia, o capturado vai para o Santuário, e a Semente é gasta', async () => {
    const user = await strongUser();
    for (let slot = 2; slot <= 6; slot++) await addCreature(user, slot);
    await prisma.inventoryItem.create({
      data: { playerId: user.id, itemId: sphere.id, quantity: 1 },
    });
    const started = await start(user, { enemies: [WEAK_ENEMY] });
    const { catalog } = app.get(BattleStore).get(user.id)!;
    catalog.captureRates.set(RUVO, 100);
    catalog.items.get(sphere.id)!.captureBonus = 1000;
    const body = await act(user, {
      position: 0,
      action: {
        type: 'capture',
        item_id: sphere.id,
        target: started.battle.enemy.cells[0]!,
      },
    });
    expect(body.captured_to).toBe('storage');
    const stored = await prisma.creatureInstance.count({
      where: { playerId: user.id, location: 'storage' },
    });
    expect(stored).toBe(1);
    const spheres = await prisma.inventoryItem.findFirst({
      where: { playerId: user.id, itemId: sphere.id },
    });
    expect(spheres).toBeNull();
  });

  it('a fruta marca o selvagem, e o fim da luta grava a fruta gasta (berries/01)', async () => {
    const user = await strongUser();
    const berry = await prisma.item.findFirstOrThrow({
      where: { captureBoost: { not: null } },
    });
    await prisma.inventoryItem.createMany({
      data: [
        { playerId: user.id, itemId: berry.id, quantity: 2 },
        { playerId: user.id, itemId: sphere.id, quantity: 1 },
      ],
    });
    const started = await start(user, { enemies: [WEAK_ENEMY] });
    const target = started.battle.enemy.cells[0]!;
    const fed = await act(user, {
      position: 0,
      action: { type: 'berry', item_id: berry.id, target },
    });
    expect(fed.events).toContainEqual(
      expect.objectContaining({ type: 'berry_eaten', item_id: berry.id }),
    );
    expect(fed.battle.enemy.actives[0]).toMatchObject({
      berry_item_id: berry.id,
    });

    const { catalog } = app.get(BattleStore).get(user.id)!;
    catalog.captureRates.set(RUVO, 100);
    catalog.items.get(sphere.id)!.captureBonus = 1000;
    const body = await act(user, {
      position: 0,
      action: {
        type: 'capture',
        item_id: sphere.id,
        target: fed.battle.enemy.cells[0]!,
      },
    });
    expect(body.battle.result).toBe('captured');
    const left = await prisma.inventoryItem.findFirstOrThrow({
      where: { playerId: user.id, itemId: berry.id },
    });
    expect(left.quantity).toBe(1);
  });

  describe('fim da luta', () => {
    it('vencer grava o HP e o PP da resposta, dá XP e soma as moedas', async () => {
      // No 100, o nível máximo, não há XP a ganhar.
      const user = await userWithStarter({ level: 50 });
      const coins = await coinsOf(user);
      const last = await playOut(
        user,
        await start(user, { enemies: [WEAK_ENEMY] }),
      );
      expect(last.battle.result).toBe('victory');
      await expectTeamSaved(user, last.battle);
      expect(last.events).toContainEqual(
        expect.objectContaining({ type: 'xp_gained', team_index: 0 }),
      );
      const gained = last.events.find((event) => event.type === 'coins_gained');
      expect(gained).toBeDefined();
      expect(await coinsOf(user)).toBe(
        coins + (gained as { amount: number }).amount,
      );
    });

    it('subir para o nível de evolução grava o nível, e aceitar a oferta evolui', async () => {
      const RUVAK = 2;
      const user = await userWithStarter({
        level: 15,
        currentXp: 16 ** 3 - 1,
        currentHp: 40,
      });
      const last = await playOut(
        user,
        await start(user, { enemies: [WEAK_ENEMY] }),
      );
      expect(last.battle.result).toBe('victory');
      expect(last.progression[0]).toMatchObject({
        level_after: 16,
        evolution: { species_id: RUVAK },
      });
      const [row] = await team(user);
      expect(row!.level).toBe(16);
      await user.evolve(row!.uid, { accept: true }).expect(200);
      const [evolved] = await team(user);
      expect(evolved!.speciesId).toBe(RUVAK);
    });

    it('perder grava 0 HP, limpa o status e tira as moedas do evento', async () => {
      const poison = await prisma.statusCondition.findFirstOrThrow({
        where: { slug: 'poison' },
      });
      const user = await userWithStarter({ statusConditionId: poison.id });
      await prisma.player.update({
        where: { id: user.id },
        data: { coins: 500 },
      });
      const strong = { species_id: RUVO, level: 100 };
      const last = await playOut(
        user,
        await start(user, { enemies: [strong] }),
        waitVez,
      );
      expect(last.battle.result).toBe('defeat');
      const [row] = await team(user);
      expect(row!.currentHp).toBe(0);
      expect(row!.statusConditionId).toBeNull();
      const lost = last.events.find((event) => event.type === 'coins_lost');
      expect(lost).toBeDefined();
      expect(await coinsOf(user)).toBe(
        500 - (lost as { amount: number }).amount,
      );
    });

    it('uma luta que acaba antes da primeira vez do jogador também grava o fim', async () => {
      // A 1 HP, contra um selvagem de nível 100 que joga antes e alcança de 3
      // hexágonos, a luta quase sempre acaba já na abertura.
      const strong = { species_id: RUVO, level: 100 };
      let opening: BoardBody | null = null;
      let user: User | null = null;
      for (let attempt = 0; attempt < 10 && !opening; attempt++) {
        user = await userWithStarter({ currentHp: 1 });
        const body = await start(user, { enemies: [strong] });
        if (body.battle.phase === 'ended') opening = body;
      }
      expect(opening?.battle.result).toBe('defeat');
      const [row] = await team(user!);
      expect(row!.currentHp).toBe(0);
      await user!.act({ position: 0, action: { type: 'wait' } }).expect(404);
    });

    it('fugir grava o HP, o PP e o status daquele momento, sem XP', async () => {
      const user = await strongUser();
      const opening = await start(user, { enemies: [TOUGH_ENEMY] });
      const creature = app.get(BattleStore).get(user.id)!.state.player.team[0]!;
      creature.statusSlug = 'poison';
      const last = await playOut(user, opening, fleeVez);
      expect(last.battle.result).toBe('fled');
      await expectTeamSaved(user, last.battle);
      const [row] = await team(user);
      expect(row!.statusCondition?.slug).toBe('poison');
      expect(last.events.map((event) => event.type)).not.toContain('xp_gained');
    });
  });

  describe('Mochila e troca', () => {
    async function withTonic(user: User, quantity: number): Promise<Item> {
      const tonic = await prisma.item.findFirstOrThrow({
        where: { healAmount: { not: null } },
        orderBy: { id: 'asc' },
      });
      await prisma.inventoryItem.create({
        data: { playerId: user.id, itemId: tonic.id, quantity },
      });
      return tonic;
    }

    it('curar quem está na reserva gasta a vez, sobe o HP dele e desconta o item no fim', async () => {
      const user = await strongUser();
      await addCreature(user, 2, { currentHp: 1 });
      const tonic = await withTonic(user, 2);
      await start(user, { enemies: [WEAK_ENEMY] });
      const body = await act(user, {
        position: 0,
        action: { type: 'item', item_id: tonic.id, team_index: 1 },
      });
      expect(body.events).toContainEqual(
        expect.objectContaining({ type: 'item_used', team_index: 1 }),
      );
      expect(body.battle.player.team[1]!.hp).toBeGreaterThan(1);
      expect(body.events).toContainEqual(
        expect.objectContaining({ type: 'vez_started', side: 'enemy' }),
      );
      const last = await playOut(user, body);
      expect(last.battle.result).toBe('victory');
      const tonics = await prisma.inventoryItem.findFirstOrThrow({
        where: { playerId: user.id, itemId: tonic.id },
      });
      expect(tonics.quantity).toBe(1);
      await expectTeamSaved(user, last.battle);
    });

    it('trocar põe quem entra no hexágono de quem saiu, e ele só joga na rodada seguinte', async () => {
      const user = await strongUser();
      await addCreature(user, 2);
      const opening = await start(user, { enemies: [WEAK_ENEMY] });
      const from = opening.battle.player.cells[0]!;
      const moved = { q: from.q, r: from.r - 1 };
      const body = await act(user, {
        position: 0,
        move: moved,
        action: { type: 'switch', team_index: 1 },
      });
      const types = body.events.map((event) => event.type);
      const entered = body.events.findIndex(
        (event) => event.type === 'creature_entered' && event.side === 'player',
      );
      expect(body.events[entered]).toMatchObject({
        team_index: 1,
        cell: moved,
      });
      expect(types.lastIndexOf('round_started')).toBeGreaterThan(entered);
      expect(body.battle.player.cells[0]).toEqual(moved);
    });
  });

  it('o encontro de Explorar zona tira o Ecobeast do mapa e começa no tabuleiro', async () => {
    const user = await strongUser();
    placeWild(app, user.id);
    const res = await user.wild().expect(201);
    const body = res.body as BoardBody;
    expect(body.spawn_id).toBe(1);
    const { columns, rows, cells } = body.battle.board;
    expect(cells.length).toBeLessThanOrEqual(columns * rows);
    expect(app.get(ExplorationStore).get(user.id)!.spawns.has(1)).toBe(false);
  });

  it('o encontro de Explorar prende o tempo do hexágono na luta (weather/04)', async () => {
    const user = await strongUser();
    placeWild(app, user.id);
    const res = await user.wild().expect(201);
    const weather = (res.body as BoardBody).battle.weather;
    expect(weather).not.toBeNull();
    expect(Object.keys(weather!)).toEqual([
      'id',
      'element_id',
      'bonus_percent',
    ]);
    expect([6, 9]).not.toContain(weather!.id);
  });

  it('a depuração força o tempo da luta e a Neve na Neve (weather/04)', async () => {
    const user = await strongUser();
    const store = placeWild(app, user.id);
    store.get(user.id)!.weatherBiomes = new Map([['0,0', 'glacier']]);
    const res = await user.wild({ ...HERE, debug_weather_id: 6 }).expect(201);
    expect((res.body as BoardBody).battle.weather).toEqual({
      id: 6,
      element_id: 7,
      bonus_percent: 5,
    });
  });

  it('a luta de teste fora de Explorar não tem tempo (weather/04)', async () => {
    const user = await strongUser();
    const res = await user
      .start({ enemies: [{ species_id: RUVO, level: 5 }] })
      .expect(201);
    expect((res.body as BoardBody).battle.weather).toBeNull();
  });

  it('o encontro sem Ecobeast no hexágono dá 409', async () => {
    const user = await strongUser();
    placeWild(app, user.id, [{ q: 3, r: 3 }]);
    const res = await user.wild().expect(409);
    expect(res.body.message).toBe('Nada por aqui.');
  });

  describe('luta de teste da Técnica (skill-test/01)', () => {
    const skillTest = (user: User, body: object) =>
      request(app.getHttpServer())
        .post('/v1/me/board-battle/skill-test')
        .set({ Authorization: `Bearer ${user.token}` })
        .send(body);

    it('põe a Técnica no 1º espaço e, lutando até o fim, não grava nada no jogador', async () => {
      const user = await userWithStarter({ level: 20, currentHp: 30 });
      const scratch = await prisma.skill.findUniqueOrThrow({
        where: { slug: 'arranhao' },
      });
      const before = await team(user);
      const coins = await coinsOf(user);
      const codex = await prisma.codexEntry.findMany({
        where: { playerId: user.id },
      });
      const res = await skillTest(user, {
        skill_id: scratch.id,
        species_id: RUVO,
        enemy_species_id: RUVO,
        level: 30,
        enemy_idle: true,
      }).expect(201);
      const first = res.body as BoardBody & {
        battle: { player: { team: { skills: { skill_id: number }[] }[] } };
      };
      expect(first.battle.player.team).toHaveLength(1);
      expect(first.battle.player.team[0]!.skills[0]).toMatchObject({
        skill_id: scratch.id,
        current_pp: scratch.maxPp,
      });

      const last = await playOut(user, first);
      expect(last.battle.result).toBe('victory');
      expect(last.battle.player.team[0]!.skills[0]!.current_pp).toBe(
        scratch.maxPp,
      );
      expect(last.progression).toEqual([]);
      expect(last.events.map((event) => event.type)).not.toContain('xp_gained');
      expect(await team(user)).toEqual(before);
      expect(await coinsOf(user)).toBe(coins);
      expect(
        await prisma.codexEntry.findMany({ where: { playerId: user.id } }),
      ).toEqual(codex);
    });

    it('com o oponente parado, ele só passa a vez', async () => {
      const user = await strongUser();
      const scratch = await prisma.skill.findUniqueOrThrow({
        where: { slug: 'arranhao' },
      });
      const first = (
        await skillTest(user, {
          skill_id: scratch.id,
          species_id: RUVO,
          enemy_species_id: RUVO,
          enemy_idle: true,
        }).expect(201)
      ).body as BoardBody;
      const body = await act(user, waitVez(first.battle));
      expect(body.events).toContainEqual(
        expect.objectContaining({ type: 'waited', side: 'enemy' }),
      );
      expect(
        body.events.filter(
          (event) => event.type === 'skill_used' && event.side === 'enemy',
        ),
      ).toEqual([]);
    });

    it('com slots 2, começa com 2 de cada lado, os dois do jogador com a Técnica', async () => {
      const user = await strongUser();
      const scratch = await prisma.skill.findUniqueOrThrow({
        where: { slug: 'arranhao' },
      });
      const body = (
        await skillTest(user, {
          skill_id: scratch.id,
          species_id: RUVO,
          enemy_species_id: RUVO,
          enemy_idle: true,
          slots: 2,
        }).expect(201)
      ).body as BoardBody & {
        battle: { player: { team: { skills: { skill_id: number }[] }[] } };
      };
      expect(body.battle.player.team).toHaveLength(2);
      for (const creature of body.battle.player.team) {
        expect(creature.skills[0]!.skill_id).toBe(scratch.id);
      }
      expect(body.battle.player.cells.filter((cell) => cell)).toHaveLength(2);
      expect(body.battle.enemy.cells.filter((cell) => cell)).toHaveLength(2);
    });

    it('slots 4 dá 400', async () => {
      const user = await strongUser();
      const res = await skillTest(user, {
        skill_id: 1,
        species_id: RUVO,
        enemy_species_id: RUVO,
        slots: 4,
      }).expect(400);
      expect(res.body.message).toBe('Técnica, espécie ou nível inválidos.');
    });

    it('uma Técnica que não existe dá 400', async () => {
      const user = await strongUser();
      const res = await skillTest(user, {
        skill_id: 999_999,
        species_id: RUVO,
        enemy_species_id: RUVO,
      }).expect(400);
      expect(res.body.message).toBe('Técnica, espécie ou nível inválidos.');
    });

    it('uma espécie que não existe dá 400', async () => {
      const user = await strongUser();
      const res = await skillTest(user, {
        skill_id: 1,
        species_id: RUVO,
        enemy_species_id: 999_999,
      }).expect(400);
      expect(res.body.message).toBe('Técnica, espécie ou nível inválidos.');
    });
  });

  describe('luta de teste com o lado emprestado (debug-panels/02)', () => {
    it('com team de 2, luta com os emprestados, gasta PP e não grava nada', async () => {
      const user = await userWithStarter({ level: 20, currentHp: 30 });
      const before = await team(user);
      const coins = await coinsOf(user);
      const codex = await prisma.codexEntry.findMany({
        where: { playerId: user.id },
      });
      const strong = { species_id: RUVO, level: 100 };
      const first = await start(user, {
        team: [strong, strong],
        enemies: [WEAK_ENEMY, WEAK_ENEMY],
        slots: 2,
      });
      const lent = first.battle.player.team as unknown as { uid: string }[];
      expect(lent.map(({ uid }) => uid)).toEqual([
        'debug-team-1',
        'debug-team-2',
      ]);

      const last = await playOut(user, first);
      expect(last.battle.result).toBe('victory');
      const spent = last.battle.player.team.some((creature, index) =>
        creature.skills.some(
          ({ current_pp }, slot) =>
            current_pp <
            first.battle.player.team[index]!.skills[slot]!.current_pp,
        ),
      );
      expect(spent).toBe(true);
      expect(last.progression).toEqual([]);
      expect(await team(user)).toEqual(before);
      expect(await coinsOf(user)).toBe(coins);
      expect(
        await prisma.codexEntry.findMany({ where: { playerId: user.id } }),
      ).toEqual(codex);
    });

    it('uma espécie do lado emprestado que não existe dá 400', async () => {
      const user = await strongUser();
      const res = await user
        .start({
          team: [{ species_id: 999_999, level: 5 }],
          enemies: [WEAK_ENEMY],
        })
        .expect(400);
      expect(res.body.message).toBe(INVALID_ENEMY_TEXT);
    });

    it('team com 4 dá 400', async () => {
      const user = await strongUser();
      const strong = { species_id: RUVO, level: 100 };
      const res = await user
        .start({
          team: [strong, strong, strong, strong],
          enemies: [WEAK_ENEMY],
        })
        .expect(400);
      expect(res.body.message).toBe(INVALID_ENEMY_TEXT);
    });
  });

  it('sem luta no tabuleiro, a vez dá 404', async () => {
    const user = await strongUser();
    const res = await user
      .act({ position: 0, action: { type: 'wait' } })
      .expect(404);
    expect(res.body.message).toBe(NO_BATTLE);
  });

  it('o /docs mostra as três rotas', async () => {
    const { body: doc } = await request(app.getHttpServer())
      .get('/docs/openapi.json')
      .expect(200);
    expect(doc.paths['/v1/me/board-battle']?.post).toBeDefined();
    expect(doc.paths['/v1/me/board-battle/wild']?.post).toBeDefined();
    expect(doc.paths['/v1/me/board-battle/action']?.post).toBeDefined();
    expect(doc.paths['/v1/me/board-battle/skill-test']?.post).toBeDefined();
  });

  it('o /docs não tem mais as rotas da luta antiga', async () => {
    const { body: doc } = await request(app.getHttpServer())
      .get('/docs/openapi.json')
      .expect(200);
    for (const path of [
      '/v1/me/battle',
      '/v1/me/battle/wild',
      '/v1/me/battle/action',
    ]) {
      expect(doc.paths[path]).toBeUndefined();
    }
  });
});
