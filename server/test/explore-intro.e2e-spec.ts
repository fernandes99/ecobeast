import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { createTestApp } from './support/app.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

interface Showcase {
  slug: string;
  title: string;
  day_part: string;
  window: { col: number; row: number; cols: number; rows: number };
  map: {
    start: { q: number; r: number };
    tiles: { q: number; r: number; biome: string }[];
    creatures: { id: number; species_id: number; q: number; r: number }[];
    props: unknown[];
    bridges: unknown[];
    island: null;
    tamers: unknown[];
    npcs: unknown[];
  };
}

describe('Paisagens da apresentação (e2e)', () => {
  let app: INestApplication<App>;
  let tokens: TestTokens;

  beforeAll(async () => {
    tokens = await createTestTokens();
    app = await createTestApp({ tokenVerifier: tokens.verifier });
  });

  afterAll(async () => {
    await app.close();
  });

  it('sem token, dá 401', async () => {
    await request(app.getHttpServer()).get('/v1/explore-intro').expect(401);
  });

  it('com login, responde as 7 paisagens no formato do mapa', async () => {
    const auth = { Authorization: `Bearer ${await tokens.sign(randomUUID())}` };
    const { body } = await request(app.getHttpServer())
      .get('/v1/explore-intro')
      .set(auth)
      .expect(200);
    const showcases = (body as { showcases: Showcase[] }).showcases;
    expect(showcases).toHaveLength(7);
    for (const showcase of showcases) {
      expect(typeof showcase.slug).toBe('string');
      expect(typeof showcase.title).toBe('string');
      expect(typeof showcase.day_part).toBe('string');
      expect(showcase.window.cols).toBeGreaterThan(0);
      expect(showcase.window.rows).toBeGreaterThan(0);
      expect(showcase.map.tiles.length).toBeGreaterThan(0);
      expect('climate' in showcase.map).toBe(false);
      expect(showcase.map.island).toBeNull();
      expect(showcase.map.tamers).toEqual([]);
      expect(showcase.map.npcs).toEqual([]);
      expect(showcase.map.creatures.length).toBeLessThanOrEqual(4);
      const keys = new Set(showcase.map.tiles.map(({ q, r }) => `${q},${r}`));
      expect(keys.has(`${showcase.map.start.q},${showcase.map.start.r}`)).toBe(
        true,
      );
      for (const creature of showcase.map.creatures) {
        expect(keys.has(`${creature.q},${creature.r}`)).toBe(true);
      }
    }
  });
});
