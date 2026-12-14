import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

// Trocar o busto de um NPC pelo editor (npc-busts/01). Grava no catálogo:
// guarda o busto do Tomé antes e o devolve no fim.

const TOME = 7;

describe('Busto dos NPCs no editor (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let owner: string;
  const editor = randomUUID();
  let saved: string | null;

  const put = (id: number | string, body: object, token = owner) =>
    request(app.getHttpServer())
      .put(`/v1/editor/npcs/${id}/bust`)
      .set('Authorization', `Bearer ${token}`)
      .send(body);

  const catalogBust = async (): Promise<unknown> => {
    const catalog = await request(app.getHttpServer())
      .get('/v1/catalog')
      .expect(200);
    const npcs = catalog.body.tables.npcs as { id: number; bust: unknown }[];
    return npcs.find(({ id }) => id === TOME)!.bust;
  };

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({
      tokenVerifier: tokens.verifier,
      env: { MAP_EDITOR_USER_IDS: [editor] },
    });
    owner = await tokens.sign(editor);
    saved = (await prisma.npc.findUniqueOrThrow({ where: { id: TOME } })).bust;
  });

  afterAll(async () => {
    await prisma.npc.update({ where: { id: TOME }, data: { bust: saved } });
    await prisma.$disconnect();
    await app.close();
  });

  it('põe e tira o busto do Tomé, e o catálogo traz cada um', async () => {
    const response = await put(TOME, { bust: 'tome_teste' }).expect(200);
    expect(response.body).toEqual({ id: TOME, bust: 'tome_teste' });
    expect(await catalogBust()).toBe('tome_teste');

    const cleared = await put(TOME, { bust: null }).expect(200);
    expect(cleared.body).toEqual({ id: TOME, bust: null });
    expect(await catalogBust()).toBeNull();
  });

  it('recusa um nome fora do formato (400)', async () => {
    for (const bust of ['Tomé', 'a-b', '', 'x'.repeat(41)]) {
      const response = await put(TOME, { bust }).expect(400);
      expect(response.body.message).toContain('O busto é o nome de uma pasta');
    }
    await put(TOME, { bust: 3 }).expect(400);
    await put(TOME, {}).expect(400);
  });

  it('recusa um NPC que não existe (404)', async () => {
    const response = await put(999, { bust: null }).expect(404);
    expect(response.body.message).toBe('NPC não encontrado.');
    await put('abc', { bust: null }).expect(404);
  });

  it('recusa quem não edita (403)', async () => {
    const other = await tokens.sign(randomUUID());
    await put(TOME, { bust: null }, other).expect(403);
  });
});
