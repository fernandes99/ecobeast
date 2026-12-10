import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { refreshTeamLevelSum } from '../src/ranked/team-level.js';
import { createTestApp } from './support/app.js';
import { playOut } from './support/board-play.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// O competitivo (competitive/01 e 02). Cria jogadores de teste com Glória muito alta,
// longe de qualquer jogador de verdade, e os apaga no fim.

const RUVO = 1;
const HIGH = 900_000;

interface Profile {
  glory: number;
  team: { slot: number; creature_uid: string; level: number }[];
  team_complete: boolean;
  team_level_average: number | null;
  unseen_defenses: number;
  wins: number;
  defenses_held: number;
  division: {
    division_id: number;
    step: number;
    step_min: number;
    next_glory: number | null;
  };
}

interface MatchBody {
  match_id: string;
  opponent: {
    name: string;
    glory: number;
    is_shadow: boolean;
    team: { species_id: number; level: number }[];
  };
  stake: { win: number; loss: number };
}

interface FightBody {
  battle: {
    phase: string;
    result: string | null;
    queue: { position: number }[];
    tamer: { source: string; name: string | null } | null;
  };
  ranked: {
    won: boolean;
    glory_delta: number;
    glory: number;
    division_before: { division_id: number; step: number };
    division: { division_id: number; step: number };
  } | null;
}

describe('O competitivo (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  const users: string[] = [];

  const http = () => request(app.getHttpServer());

  async function player(name: string, creatures = 3, level = 30) {
    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    await http().post('/v1/me').set(auth).send({}).expect(201);
    await http()
      .post('/v1/me/starter')
      .set(auth)
      .send({ species_id: RUVO })
      .expect(200);
    await prisma.player.update({ where: { id }, data: { name } });
    const starter = await prisma.creatureInstance.findFirstOrThrow({
      where: { playerId: id },
      include: { stats: true, skills: true },
    });
    for (let copy = 1; copy < creatures; copy++) {
      const { uid: _uid, stats, skills, ...row } = starter;
      await prisma.creatureInstance.create({
        data: {
          ...row,
          location: 'storage',
          partySlot: null,
          caughtAt: new Date(Date.now() + copy * 1000),
          stats: {
            create: stats.map(({ statId, genes, trainingPoints }) => ({
              statId,
              genes,
              trainingPoints,
            })),
          },
          skills: {
            create: skills.map(({ slot, skillId, currentPp }) => ({
              slot,
              skillId,
              currentPp,
            })),
          },
        },
      });
    }
    await prisma.creatureInstance.updateMany({
      where: { playerId: id },
      data: { level, currentHp: 1 },
    });
    const get = async () =>
      (await http().get('/v1/me/ranked').set(auth).expect(200)).body
        .ranked as Profile;
    const match = async () =>
      (await http().post('/v1/me/ranked/match').set(auth).expect(200))
        .body as MatchBody;
    const act = async (body: object) =>
      (
        await http()
          .post('/v1/me/board-battle/action')
          .set(auth)
          .send(body)
          .expect(200)
      ).body as FightBody;
    const setGlory = (glory: number) =>
      prisma.rankedProfile.update({ where: { playerId: id }, data: { glory } });
    return { id, auth, get, match, act, setGlory };
  }

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
  });

  afterAll(async () => {
    await prisma.rankedMatch.deleteMany({
      where: {
        OR: [{ attackerId: { in: users } }, { defenderId: { in: users } }],
      },
    });
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  it('sem 3 Ecobeasts, a tela de Batalha recusa', async () => {
    const solo = await player('Solo', 1);
    await http()
      .get('/v1/me/ranked')
      .set(solo.auth)
      .expect(409)
      .expect(({ body }) =>
        expect((body as { message: string }).message).toBe(
          'Precisa de 3 Ecobeasts.',
        ),
      );
    expect(
      await prisma.rankedProfile.findUnique({ where: { playerId: solo.id } }),
    ).toBeNull();
  });

  it('o perfil, o time, a busca, a luta, a Glória e o histórico', async () => {
    const ana = await player('Ana', 3, 100);
    const bia = await player('Bia', 3, 100);
    const caio = await player('Caio', 3, 1);
    // A Glória alta fica no último degrau da última divisão; os números vêm do catálogo.
    const divisions = await prisma.rankedDivision.findMany({
      orderBy: { minGlory: 'asc' },
    });
    const top = divisions[divisions.length - 1];
    const loss = (value: number) =>
      Math.max(1, Math.round((value * top.lossPercent) / 100));

    const first = await ana.get();
    expect(first.glory).toBe(0);
    expect(first.team).toHaveLength(3);
    expect(first.team_complete).toBe(true);
    expect(first.team_level_average).toBe(100);
    expect(first.division).toEqual({
      division_id: divisions[0].id,
      step: 3,
      step_min: 0,
      next_glory: divisions[0].stepGlory,
    });
    expect(await ana.get()).toEqual(first);
    await bia.get();
    await caio.get();

    const uids = first.team.map((slot) => slot.creature_uid);
    await http()
      .put('/v1/me/ranked/team')
      .set(ana.auth)
      .send({ creature_uids: [uids[0], uids[1]] })
      .expect(400);
    await http()
      .put('/v1/me/ranked/team')
      .set(ana.auth)
      .send({ creature_uids: [uids[0], uids[0], uids[1]] })
      .expect(400);
    const reordered = await http()
      .put('/v1/me/ranked/team')
      .set(ana.auth)
      .send({ creature_uids: [uids[2], uids[1], uids[0]] })
      .expect(200);
    expect(
      (reordered.body.ranked as Profile).team.map((slot) => slot.creature_uid),
    ).toEqual([uids[2], uids[1], uids[0]]);

    await ana.setGlory(HIGH);
    await bia.setGlory(HIGH + 50);
    await caio.setGlory(HIGH + 20);
    await prisma.creatureInstance.updateMany({
      where: { playerId: caio.id },
      data: { level: 100 },
    });
    await prisma.creatureInstance.updateMany({
      where: { playerId: bia.id },
      data: { level: 1 },
    });
    await refreshTeamLevelSum(prisma, bia.id);
    await refreshTeamLevelSum(prisma, caio.id);
    // O banco é o mesmo do jogo: quem joga de verdade com o time completo vira
    // adversário recente de Ana (a busca não repete os 3 últimos) até o fim do teste.
    const outsiders = await prisma.rankedProfile.findMany({
      where: { teamLevelSum: { not: null }, playerId: { notIn: users } },
      select: { playerId: true },
    });
    expect(outsiders.length).toBeLessThanOrEqual(2);
    await prisma.rankedMatch.createMany({
      data: outsiders.map(({ playerId }) => ({
        attackerId: ana.id,
        defenderId: playerId,
        isShadow: false,
        attackerName: 'Ana',
        defenderName: 'Fora',
        state: 'done' as const,
        attackerWon: null,
        attackerGlory: HIGH,
        defenderGlory: 0,
        attackerTeam: [],
        defenderTeam: [],
        finishedAt: new Date(Date.now() + 86_400_000),
      })),
    });
    // Caio (nível 100) está na faixa 1 de Ana; Bia (nível 1) só na aberta.
    const found = await ana.match();
    expect(found.opponent).toMatchObject({
      name: 'Caio',
      glory: HIGH + 20,
      is_shadow: false,
    });
    const lost = loss(29);
    expect(found.stake).toEqual({ win: 31, loss: lost });
    expect((await ana.match()).match_id).toBe(found.match_id);
    await http()
      .put('/v1/me/ranked/team')
      .set(ana.auth)
      .send({ creature_uids: uids })
      .expect(409);

    // Desistir: 29 pela divisão (perder para quem tem mais custa menos) e Caio não muda.
    const started = await http()
      .post('/v1/me/board-battle/ranked')
      .set(ana.auth)
      .expect(201);
    expect((started.body as FightBody).battle.tamer).toMatchObject({
      source: 'ranked',
      name: 'Caio',
    });
    const forfeit = await http()
      .post('/v1/me/ranked/forfeit')
      .set(ana.auth)
      .expect(200);
    expect(forfeit.body).toEqual({
      won: false,
      glory_delta: -lost,
      glory: HIGH - lost,
      division_before: { division_id: top.id, step: 1 },
      division: { division_id: top.id, step: 1 },
    });
    expect((await caio.get()).glory).toBe(HIGH + 20);
    await http()
      .post('/v1/me/board-battle/action')
      .set(ana.auth)
      .send({ position: 0, action: { type: 'wait' } })
      .expect(404);

    // Agora só Bia sobra (Caio foi o último): a vitória e a metade dela.
    const second = await ana.match();
    expect(second.opponent.name).toBe('Bia');
    const stake = Math.round(30 + (HIGH + 50 - (HIGH - lost)) / 20);
    expect(second.stake.win).toBe(stake);
    // A Glória de Bia muda depois da busca: Ana ganha o que o VS mostrou.
    await bia.setGlory(HIGH + 500);
    const fight = await http()
      .post('/v1/me/board-battle/ranked')
      .set(ana.auth)
      .expect(201);
    const end = await playOut(ana.act as never, fight.body as never);
    const ended = end as unknown as FightBody;
    expect(ended.battle.result).toBe('victory');
    expect(ended.ranked).toMatchObject({
      won: true,
      glory_delta: stake,
      glory: HIGH - lost + stake,
    });
    const biaLost = loss(Math.floor(stake / 2));
    expect((await bia.get()).glory).toBe(HIGH + 500 - biaLost);

    // A luta não grava nada nos Ecobeasts.
    const creatures = await prisma.creatureInstance.findMany({
      where: { playerId: { in: [ana.id, bia.id] } },
      select: { currentHp: true, level: true, playerId: true },
    });
    for (const creature of creatures) expect(creature.currentHp).toBe(1);

    // O histórico de Bia mostra a defesa, e a bolinha zera depois de ler.
    expect((await bia.get()).unseen_defenses).toBe(1);
    const history = await http()
      .get('/v1/me/ranked/history')
      .set(bia.auth)
      .expect(200);
    expect(history.body.matches[0]).toMatchObject({
      side: 'defense',
      opponent_name: 'Ana',
      won: false,
      glory_delta: -biaLost,
    });
    expect((await bia.get()).unseen_defenses).toBe(0);

    // Ana venceu Bia; Caio segurou a defesa contra o Desistir de Ana.
    expect(await ana.get()).toMatchObject({ wins: 1, defenses_held: 0 });
    expect(await caio.get()).toMatchObject({ wins: 1, defenses_held: 1 });
    expect(await bia.get()).toMatchObject({ wins: 0, defenses_held: 0 });

    // Sem ninguém com o time completo, o Domador sombra, nos níveis de Ana.
    await prisma.rankedTeamSlot.deleteMany({
      where: { playerId: { in: [bia.id, caio.id] } },
    });
    await prisma.rankedProfile.updateMany({
      where: { playerId: { in: [bia.id, caio.id] } },
      data: { teamLevelSum: null },
    });
    const shadow = await ana.match();
    expect(shadow.opponent.is_shadow).toBe(true);
    expect(shadow.opponent.team.map((entry) => entry.level)).toEqual([
      100, 100, 100,
    ]);

    // A luta largada conta como derrota na busca seguinte.
    await http().post('/v1/me/board-battle/ranked').set(ana.auth).expect(201);
    const glory = (await ana.get()).glory;
    await ana.match();
    expect((await ana.get()).glory).toBe(glory - loss(30));

    // Apagar o progresso de Bia deixa a luta no histórico de Ana, com o nome.
    await prisma.player.delete({ where: { id: bia.id } });
    const mine = await http()
      .get('/v1/me/ranked/history')
      .set(ana.auth)
      .expect(200);
    const sides = (
      mine.body.matches as { opponent_name: string; is_shadow: boolean }[]
    ).map((entry) => [entry.opponent_name, entry.is_shadow]);
    expect(sides).toContainEqual(['Bia', false]);
  }, 180_000);

  it('subir de nível um Ecobeast do time muda a soma guardada', async () => {
    const dani = await player('Dani', 3, 10);
    await dani.get();
    const before = await prisma.rankedProfile.findUniqueOrThrow({
      where: { playerId: dani.id },
    });
    expect(before.teamLevelSum).toBe(30);
    await prisma.creatureInstance.updateMany({
      where: { playerId: dani.id },
      data: { level: 12 },
    });
    await refreshTeamLevelSum(prisma, dani.id);
    const after = await prisma.rankedProfile.findUniqueOrThrow({
      where: { playerId: dani.id },
    });
    expect(after.teamLevelSum).toBe(36);
  });

  it('o ranking: as posições, os empates e quem está à frente', async () => {
    const TOP = 950_000;
    const eva = await player('Eva');
    const fabi = await player('Fabi');
    const gil = await player('Gil');
    const hugo = await player('Hugo');
    for (const someone of [eva, fabi, gil, hugo]) await someone.get();
    await eva.setGlory(TOP + 500);
    await fabi.setGlory(TOP + 500);
    await gil.setGlory(TOP + 300);
    await hugo.setGlory(TOP + 900);
    await prisma.rankedTeamSlot.deleteMany({ where: { playerId: hugo.id } });
    await refreshTeamLevelSum(prisma, hugo.id);

    interface Board {
      entries: {
        position: number;
        name: string;
        glory: number;
        team: unknown[];
        is_me: boolean;
      }[];
      me: {
        position: number;
        glory: number;
        ahead: { name: string; glory: number } | null;
      } | null;
    }
    const board = async (auth: object) =>
      (
        await http()
          .get('/v1/me/ranked/leaderboard')
          .set(auth as Record<string, string>)
          .expect(200)
      ).body as Board;

    const seen = await board(gil.auth);
    expect(
      seen.entries.slice(0, 3).map((entry) => [entry.position, entry.glory]),
    ).toEqual([
      [1, TOP + 500],
      [1, TOP + 500],
      [3, TOP + 300],
    ]);
    expect(seen.entries.map((entry) => entry.name)).not.toContain('Hugo');
    expect(seen.entries[2]).toMatchObject({ name: 'Gil', is_me: true });
    expect(seen.entries[2].team).toHaveLength(3);
    expect(seen.me).toMatchObject({
      position: 3,
      glory: TOP + 300,
      ahead: { glory: TOP + 500 },
    });
    expect((await board(eva.auth)).me).toMatchObject({
      position: 1,
      ahead: null,
    });
    expect((await board(hugo.auth)).me).toBeNull();
  }, 120_000);
});
