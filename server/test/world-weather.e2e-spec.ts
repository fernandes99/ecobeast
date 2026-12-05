import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configureApp } from '../src/app.setup.js';

describe('tempo do mundo (e2e)', () => {
  let app: INestApplication<App>;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();
    app = moduleRef.createNestApplication<INestApplication<App>>();
    configureApp(app);
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('GET /v1/world-weather responde sem login com o tempo de agora e os próximos', async () => {
    const response = await request(app.getHttpServer())
      .get('/v1/world-weather')
      .expect(200);
    const body = response.body as {
      previous_weather_id: number;
      current: { weather_id: number; elapsed_s: number; duration_s: number };
      next: { weather_id: number; duration_s: number }[];
    };
    expect(Object.keys(body)).toEqual([
      'previous_weather_id',
      'current',
      'next',
    ]);
    expect(body.previous_weather_id).toBeGreaterThan(0);
    expect(body.current.weather_id).toBeGreaterThan(0);
    expect(body.current.elapsed_s).toBeGreaterThanOrEqual(0);
    expect(body.current.elapsed_s).toBeLessThan(body.current.duration_s);
    expect(body.next).toHaveLength(3);
    for (const next of body.next) {
      expect(Object.keys(next)).toEqual(['weather_id', 'duration_s']);
      expect(next.duration_s).toBeGreaterThanOrEqual(120);
    }
  });

  it('dois pedidos seguidos veem o mesmo tempo', async () => {
    const [a, b] = await Promise.all([
      request(app.getHttpServer()).get('/v1/world-weather'),
      request(app.getHttpServer()).get('/v1/world-weather'),
    ]);
    const segment = (body: {
      current: { weather_id: number; elapsed_s: number };
    }) => [
      body.current.weather_id,
      Math.round(Date.now() / 1000 - body.current.elapsed_s),
    ];
    const [idA, startA] = segment(a.body);
    const [idB, startB] = segment(b.body);
    if (Math.abs(startA! - startB!) <= 2) expect(idA).toBe(idB);
  });

  it('a rota está na documentação', async () => {
    const response = await request(app.getHttpServer())
      .get('/docs/openapi.json')
      .expect(200);
    expect(response.body.paths['/v1/world-weather']).toBeDefined();
  });
});
