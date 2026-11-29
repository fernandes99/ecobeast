import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// Os Domadores pelo F2 (npc-fixed-teams/01). Cria e apaga NPCs, ilhas, uma sala e uma Arena.

const RUVO = 1;
const NILU = 4;
const DEFEAT_TAMER = 9;

interface TamerBody {
  id: number;
  npc_id: number;
  island_id: number;
  island_name: string;
  size: number;
  counts_for_unlock: boolean;
  arena_name: string | null;
  winners: number;
  creatures: { species_id: number; level: number }[];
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

describe('Os Domadores pelo editor (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let owner: string;
  const editor = randomUUID();
  const islands: number[] = [];
  const npcs: number[] = [];
  const rooms: number[] = [];
  const users: string[] = [];

  const call = (
    method: 'get' | 'put' | 'delete' | 'post',
    path: string,
    token = owner,
  ) =>
    request(app.getHttpServer())
      [method](`/v1${path}`)
      .set('Authorization', `Bearer ${token}`);

  async function npc(): Promise<number> {
    const { id } = await prisma.npc.create({
      data: {
        slug: `zz_test_tamer_editor_${randomUUID().slice(0, 8)}`,
        name: 'Caio',
        description: 'Teste.',
        sprite: 'ruvo',
      },
    });
    npcs.push(id);
    return id;
  }

  async function island(name: string): Promise<number> {
    const response = await call('post', '/editor/islands')
      .send(draft(name))
      .expect(201);
    const id = (response.body as { id: number }).id;
    islands.push(id);
    return id;
  }

  const leagues: number[] = [];
  const body = (islandId: number, size = 1, levels = [5]) => ({
    island_id: islandId,
    size,
    counts_for_unlock: true,
    creatures: levels.map((level, index) => ({
      species_id: index % 2 === 0 ? RUVO : NILU,
      level,
    })),
  });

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
    await prisma.league.deleteMany({ where: { id: { in: leagues } } });
    await prisma.island.deleteMany({ where: { id: { in: islands } } });
    await prisma.interior.deleteMany({ where: { id: { in: rooms } } });
    await prisma.tamer.deleteMany({ where: { npcId: { in: npcs } } });
    await prisma.npc.deleteMany({ where: { id: { in: npcs } } });
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('põe, lê, troca a equipe mantendo o id e as vitórias, e apaga', async () => {
    const caio = await npc();
    const home = await island('Domadores do F2');

    expect(
      (await call('get', `/editor/tamers/${caio}`).expect(200)).body,
    ).toEqual({ tamer: null });

    const created = (
      await call('put', `/editor/tamers/${caio}`)
        .send(body(home, 2, [5, 7]))
        .expect(200)
    ).body as TamerBody;
    expect(created).toEqual({
      id: expect.any(Number),
      npc_id: caio,
      island_id: home,
      island_name: 'Domadores do F2',
      size: 2,
      counts_for_unlock: true,
      arena_name: null,
      league_name: null,
      winners: 0,
      creatures: [
        { species_id: RUVO, level: 5 },
        { species_id: NILU, level: 7 },
      ],
    });
    expect(
      (await call('get', `/editor/islands/${home}/tamers`).expect(200)).body,
    ).toEqual({ tamers: [{ npc_id: caio, tamer_id: created.id }] });

    const player = randomUUID();
    users.push(player);
    await request(app.getHttpServer())
      .post('/v1/me')
      .set('Authorization', `Bearer ${await tokens.sign(player)}`)
      .send({})
      .expect(201);
    await prisma.playerTamerWin.create({
      data: { playerId: player, tamerId: created.id },
    });

    const swapped = (
      await call('put', `/editor/tamers/${caio}`)
        .send({ ...body(home, 1, [30]), counts_for_unlock: false })
        .expect(200)
    ).body as TamerBody;
    expect(swapped).toMatchObject({
      id: created.id,
      size: 1,
      counts_for_unlock: false,
      winners: 1,
      creatures: [{ species_id: RUVO, level: 30 }],
    });
    expect(
      (await call('get', `/editor/tamers/${caio}`).expect(200)).body,
    ).toEqual({ tamer: swapped });

    expect(
      (await call('delete', `/editor/tamers/${caio}`).expect(200)).body,
    ).toEqual({ npc_id: caio });
    expect(
      await prisma.playerTamerWin.count({ where: { tamerId: created.id } }),
    ).toBe(0);
    expect(
      await prisma.tamerCreature.count({ where: { tamerId: created.id } }),
    ).toBe(0);
    const again = await call('delete', `/editor/tamers/${caio}`).expect(404);
    expect(again.body.message).toBe('Esse NPC não é Domador.');
  });

  it('não move um Domador de outra ilha', async () => {
    const caio = await npc();
    const first = await island('Ilha A do F2');
    const second = await island('Ilha B do F2');
    await call('put', `/editor/tamers/${caio}`).send(body(first)).expect(200);

    const refused = await call('put', `/editor/tamers/${caio}`)
      .send(body(second))
      .expect(409);
    expect(refused.body.message).toBe('Esse NPC já é Domador de Ilha A do F2.');
  });

  it('edita o Mestre de Arena e o da Liga, mas não deixa tirá-los', async () => {
    const boss = await npc();
    const home = await island('Arena do F2');
    const room = await call('post', '/editor/interiors')
      .send({ name: 'Arena e2e', width: 8, height: 6 })
      .expect(201);
    rooms.push((room.body as { id: number }).id);
    const tamer = (
      await call('put', `/editor/tamers/${boss}`).send(body(home)).expect(200)
    ).body as TamerBody;
    await prisma.arena.create({
      data: {
        islandId: home,
        position: 1,
        name: 'Fogo',
        interiorId: (room.body as { id: number }).id,
        bossTamerId: tamer.id,
      },
    });

    const read = (await call('get', `/editor/tamers/${boss}`).expect(200))
      .body as { tamer: TamerBody };
    expect(read.tamer.arena_name).toBe('Fogo');
    const edited = (
      await call('put', `/editor/tamers/${boss}`)
        .send(body(home, 2, [20, 22]))
        .expect(200)
    ).body as TamerBody;
    expect(edited).toMatchObject({ id: tamer.id, size: 2 });
    expect(edited.creatures.map(({ level }) => level)).toEqual([20, 22]);
    expect(
      (await call('delete', `/editor/tamers/${boss}`).expect(409)).body.message,
    ).toBe('Caio é Mestre da Arena Fogo: tire pela janela Arena / Liga.');

    const member = await npc();
    const memberTamer = (
      await call('put', `/editor/tamers/${member}`).send(body(home)).expect(200)
    ).body as TamerBody;
    const leagueRoom = await call('post', '/editor/interiors')
      .send({ name: 'Liga e2e', width: 8, height: 6 })
      .expect(201);
    rooms.push((leagueRoom.body as { id: number }).id);
    const league = await prisma.league.create({
      data: {
        name: 'Liga do F2',
        interiorId: (leagueRoom.body as { id: number }).id,
        members: { create: [{ position: 1, tamerId: memberTamer.id }] },
      },
    });
    leagues.push(league.id);
    const memberRead = (
      await call('get', `/editor/tamers/${member}`).expect(200)
    ).body as { tamer: TamerBody & { league_name: string | null } };
    expect(memberRead.tamer.league_name).toBe('Liga do F2');
    expect(
      (await call('delete', `/editor/tamers/${member}`).expect(409)).body
        .message,
    ).toBe('Caio é da Liga Liga do F2: tire pela janela Arena / Liga.');
    expect(
      await prisma.leagueMember.count({ where: { leagueId: league.id } }),
    ).toBe(1);
  });

  it('recusa a equipe inválida, a ilha que não existe e o NPC que não existe', async () => {
    const caio = await npc();
    const home = await island('Erros do F2');
    const refuse = async (payload: object, message: string) =>
      expect(
        (await call('put', `/editor/tamers/${caio}`).send(payload).expect(400))
          .body.message,
      ).toBe(message);

    await refuse(body(home, 1, []), 'A equipe precisa ter de 1 a 6 Ecobeasts.');
    await refuse(
      body(home, 3, [5, 5]),
      'Um Domador 3×3 precisa de pelo menos 3 Ecobeasts.',
    );
    await refuse(body(home, 1, [101]), 'O nível precisa ser de 1 a 100.');
    await refuse(body(home, 4, [5]), 'O formato precisa ser 1×1, 2×2 ou 3×3.');
    await refuse(
      { ...body(home), creatures: [{ species_id: 999_999, level: 5 }] },
      'Esse Ecobeast não existe.',
    );
    await refuse(body(999_999_999), 'Essa ilha não existe.');
    expect(await prisma.tamer.count({ where: { npcId: caio } })).toBe(0);

    const missing = await call('put', '/editor/tamers/999999999')
      .send(body(home))
      .expect(404);
    expect(missing.body.message).toBe('NPC não encontrado.');
  });

  it('não tira o Domador que uma missão pede para derrotar', async () => {
    const giver = await npc();
    const caio = await npc();
    const home = await island('Missão do F2');
    await call('put', `/editor/tamers/${caio}`).send(body(home)).expect(200);
    await prisma.quest.create({
      data: {
        islandId: home,
        npcId: giver,
        position: 1,
        questTypeId: DEFEAT_TAMER,
        targetNpcId: caio,
      },
    });

    const refused = await call('delete', `/editor/tamers/${caio}`).expect(409);
    expect(refused.body.message).toBe(
      'Uma missão pede para derrotar este Domador: mude-a antes de tirá-lo.',
    );
    expect(await prisma.tamer.count({ where: { npcId: caio } })).toBe(1);
  });

  it('só quem edita usa as rotas', async () => {
    const caio = await npc();
    const stranger = await tokens.sign(randomUUID());
    await call('get', `/editor/tamers/${caio}`, stranger).expect(403);
  });
});
