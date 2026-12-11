import { INestApplication } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import {
  BASALT_SPIRE_TYPES,
  ICE_ROCK_TYPES,
  LAVA_CRACK_TYPE,
  rockHexes,
} from '../src/domain/exploration/map-rocks.js';
import { hexDistance } from '../src/domain/exploration/hex.js';
import { ExplorationStore } from '../src/exploration/exploration.store.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { createTestApp } from './support/app.js';
import { createTestPrisma } from './support/db.js';
import { createTestTokens, TestTokens } from './support/tokens.js';

const RUVO = 1;
const NILU = 4;
const NOT_FOUND = 'Ilha não encontrada.';

interface Tile {
  q: number;
  r: number;
  biome: string;
  height: number;
  variant: number;
  ground?: string;
  bare?: boolean;
  area?: number;
}

interface IslandMap {
  seed: number;
  start: { q: number; r: number };
  tiles: Tile[];
  creatures: { id: number; species_id: number; q: number; r: number }[];
  tamers: unknown[];
  island: { id: number; name: string } | null;
  actions: { action_type_id: number; tiles: { q: number; r: number }[] }[];
  props: {
    prop_type_id: number;
    q: number;
    r: number;
    dx: number;
    dy: number;
    variant: number;
    mirrored: boolean;
    block?: { closed: boolean; points: number[] }[];
  }[];
  trails: { ground: string; width: number; points: number[] }[];
  walls: { type: string; points: number[] }[];
  bridges: { type: string; points: number[]; width: number }[];
  npcs: {
    id: number;
    npc_id: number;
    q: number;
    r: number;
    still: boolean;
    tiles: { q: number; r: number }[];
    dialogue: string;
    action_type_id: number | null;
  }[];
}

function hexagon(radius: number): Tile[] {
  const tiles: Tile[] = [];
  for (let q = -radius; q <= radius; q++) {
    for (let r = -radius; r <= radius; r++) {
      if (Math.abs(q + r) > radius) continue;
      tiles.push({ q, r, biome: 'temperate', height: 1, variant: 1 });
    }
  }
  return tiles;
}

describe('Ilhas do jogador (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaClient;
  let tokens: TestTokens;
  let refuge: number;
  let house: number;
  let bench: number;
  let editorToken: string;
  const editor = randomUUID();
  const users: string[] = [];
  const islands: number[] = [];

  function draft(name: string) {
    const tiles = hexagon(1);
    const at = (q: number, r: number) =>
      tiles.find((tile) => tile.q === q && tile.r === r)!;
    at(0, 0).area = 1;
    at(1, 0).area = 1;
    at(-1, 0).area = 2;
    at(0, 1).area = 2;
    at(1, 0).ground = 'dirt_trail';
    at(-1, 1).bare = true;
    (at(0, 0) as { sound?: number }).sound = 1;
    return {
      name,
      start: { q: 0, r: 0 },
      tiles,
      actions: [{ action_type_id: refuge, tiles: [{ q: 0, r: 1 }] }],
      props: [
        {
          prop_type_id: bench,
          q: 0,
          r: 1,
          dx: 5,
          dy: -2,
          variant: 2,
          mirrored: true,
        },
        {
          prop_type_id: house,
          q: 1,
          r: 0,
          dx: 0,
          dy: 0,
          variant: 1,
          mirrored: false,
          block: [],
          action_type_id: refuge,
        },
      ],
      trails: [
        { ground: 'dirt_trail', width: 22, points: [0, 0, 64, 0] },
        { ground: 'gravel_trail', width: 14, points: [-32, 42, 0, 0, 32, -42] },
      ],
      walls: [
        { type: 'wood_fence', points: [54, 0, 74, 0] },
        { type: 'invisible_wall', points: [-32, 42, -12, 42] },
      ],
      bridges: [
        { type: 'wood_bridge', points: [-64, 0, 64, 0], width: 40 },
        { type: 'rope_bridge', points: [-32, 42, 32, -42] },
      ],
      npcs: [
        {
          npc_id: 7,
          q: 0,
          r: 0,
          still: false,
          tiles: [
            { q: 1, r: -1 },
            { q: -1, r: 1 },
          ],
          dialogue: 'Bem-vindo!\n\nO Refúgio fica ali.',
          action_type_id: refuge,
        },
        { npc_id: 6, q: -1, r: 0, still: true },
      ],
      areas: [
        {
          key: 1,
          name: 'Campo',
          color_hex: '#5B8C3A',
          spawn_count: 3,
          species: [
            { species_id: RUVO, weight: 10, min_level: 3, max_level: 5 },
          ],
        },
        {
          key: 2,
          name: 'Lago',
          color_hex: '#2255AA',
          spawn_count: 5,
          species: [
            { species_id: NILU, weight: 10, min_level: 7, max_level: 7 },
          ],
          tracks: [6],
        },
      ],
      sound_areas: [
        { key: 1, name: 'Vila', color_hex: '#C08040', tracks: [2, 3] },
      ],
    };
  }

  /** Uma ilha com a área de spawn toda a mais de 8 hexágonos da chegada (wild-herds/02). */
  function herdDraft(name: string) {
    const tiles = hexagon(12).map((tile) =>
      Math.max(Math.abs(tile.q), Math.abs(tile.r), Math.abs(tile.q + tile.r)) >=
      9
        ? { ...tile, area: 1 }
        : tile,
    );
    return {
      name,
      start: { q: 0, r: 0 },
      tiles,
      actions: [],
      props: [],
      areas: [
        {
          key: 1,
          name: 'Borda',
          color_hex: '#5B8C3A',
          spawn_count: 7,
          species: [
            { species_id: RUVO, weight: 10, min_level: 3, max_level: 5 },
          ],
        },
      ],
    };
  }

  const editorCall = (method: 'post' | 'put', path: string) =>
    request(app.getHttpServer())
      [method](`/v1/editor${path}`)
      .set('Authorization', `Bearer ${editorToken}`);

  async function createIsland(name: string, publish: boolean) {
    const response = await editorCall('post', '/islands')
      .send(draft(name))
      .expect(201);
    const id = (response.body as { id: number }).id;
    islands.push(id);
    if (publish) await editorCall('post', `/islands/${id}/publish`).expect(200);
    return id;
  }

  async function newUser(withStarter = true) {
    const id = randomUUID();
    users.push(id);
    const auth = { Authorization: `Bearer ${await tokens.sign(id)}` };
    const http = () => request(app.getHttpServer());
    if (withStarter) {
      await http().post('/v1/me').set(auth).send({ name: 'Ana' }).expect(201);
      await http()
        .post('/v1/me/starter')
        .set(auth)
        .send({ species_id: RUVO })
        .expect(200);
    }
    return {
      id,
      list: () => http().get('/v1/me/islands').set(auth),
      explore: (body?: object) => {
        const call = http().post('/v1/me/exploration').set(auth);
        return body === undefined ? call : call.send(body);
      },
      wild: (body: object) =>
        http().post('/v1/me/board-battle/wild').set(auth).send(body),
    };
  }

  let published: number;
  let herdIsland: number;
  let draftOnly: number;

  beforeAll(async () => {
    prisma = createTestPrisma();
    tokens = await createTestTokens();
    app = await createTestApp({
      tokenVerifier: tokens.verifier,
      env: { MAP_EDITOR_USER_IDS: [editor] },
    });
    editorToken = await tokens.sign(editor);
    refuge = (
      await prisma.actionType.findUniqueOrThrow({
        where: { slug: 'refuge' },
      })
    ).id;
    house = (
      await prisma.propType.findUniqueOrThrow({
        where: { slug: 'big_house' },
      })
    ).id;
    bench = (
      await prisma.propType.findUniqueOrThrow({ where: { slug: 'bench' } })
    ).id;
    published = await createIsland('Ilha publicada de teste', true);
    const herd = await editorCall('post', '/islands')
      .send(herdDraft('Ilha dos bandos de teste'))
      .expect(201);
    herdIsland = (herd.body as { id: number }).id;
    islands.push(herdIsland);
    await editorCall('post', `/islands/${herdIsland}/publish`).expect(200);
    draftOnly = await createIsland('Ilha em rascunho de teste', false);
  });

  afterAll(async () => {
    await prisma.island.deleteMany({ where: { id: { in: islands } } });
    await prisma.player.deleteMany({ where: { id: { in: users } } });
    await prisma.$disconnect();
    await app.close();
  });

  describe('GET /v1/me/islands', () => {
    it('sem token, dá 401', async () => {
      await request(app.getHttpServer()).get('/v1/me/islands').expect(401);
    });

    it('lista só as publicadas, com o nome publicado, mesmo sem Domador', async () => {
      const user = await newUser(false);
      await editorCall('put', `/islands/${published}/draft`)
        .send(draft('Nome novo do rascunho'))
        .expect(200);

      const { body } = await user.list().expect(200);

      const list = (
        body as { islands: { id: number; name: string; home: boolean }[] }
      ).islands;
      expect(list).toContainEqual({
        id: published,
        name: 'Ilha publicada de teste',
        home: false,
      });
      expect(list.filter(({ home }) => home).length).toBeLessThanOrEqual(1);
      expect(list.some((island) => island.id === draftOnly)).toBe(false);
      const ids = list.map(({ id }) => id);
      expect(ids).toEqual([...ids].sort((a, b) => a - b));
    });
  });

  describe('POST /v1/me/exploration numa ilha', () => {
    it('devolve o mapa publicado, o chão, os objetos, as ações e os Ecobeasts das áreas', async () => {
      const user = await newUser();

      const { body } = await user.explore({ island_id: published }).expect(201);

      const map = (body as { map: IslandMap }).map;
      expect(map.seed).toBe(published);
      expect(map.start).toEqual({ q: 0, r: 0 });
      expect(map.island).toEqual({
        id: published,
        name: 'Ilha publicada de teste',
      });
      expect(map.tiles).toHaveLength(7);
      expect(Object.keys(map.tiles[0]!).sort()).toEqual([
        'biome',
        'height',
        'q',
        'r',
        'variant',
      ]);
      expect(map.tiles.find(({ q, r }) => q === 1 && r === 0)!.ground).toBe(
        'dirt_trail',
      );
      expect(map.tiles.find(({ q, r }) => q === -1 && r === 1)!.bare).toBe(
        true,
      );
      expect(map.tiles.filter((tile) => tile.bare !== undefined)).toHaveLength(
        1,
      );
      expect(map.actions).toEqual([
        { action_type_id: refuge, tiles: [{ q: 0, r: 1 }] },
      ]);
      expect(map.props).toEqual([
        {
          prop_type_id: bench,
          q: 0,
          r: 1,
          dx: 5,
          dy: -2,
          variant: 2,
          mirrored: true,
        },
        {
          prop_type_id: house,
          q: 1,
          r: 0,
          dx: 0,
          dy: 0,
          variant: 1,
          mirrored: false,
          block: [],
          action_type_id: refuge,
        },
      ]);
      expect(map.trails).toEqual([
        { ground: 'dirt_trail', width: 22, points: [0, 0, 64, 0] },
        { ground: 'gravel_trail', width: 14, points: [-32, 42, 0, 0, 32, -42] },
      ]);
      expect(map.walls).toEqual([
        { type: 'wood_fence', points: [54, 0, 74, 0] },
        { type: 'invisible_wall', points: [-32, 42, -12, 42] },
      ]);
      expect(map.bridges).toEqual([
        { type: 'wood_bridge', points: [-64, 0, 64, 0], width: 40 },
        { type: 'rope_bridge', points: [-32, 42, 32, -42], width: 28 },
      ]);
      expect(map.npcs).toEqual([
        {
          id: 1,
          npc_id: 7,
          q: 0,
          r: 0,
          still: false,
          tiles: [
            { q: 1, r: -1 },
            { q: -1, r: 1 },
          ],
          dialogue: 'Bem-vindo!\n\nO Refúgio fica ali.',
          action_type_id: refuge,
          tamer: false,
        },
        {
          id: 2,
          npc_id: 6,
          q: -1,
          r: 0,
          still: true,
          tiles: [],
          dialogue: '',
          action_type_id: null,
          tamer: false,
        },
      ]);
      expect(map.tamers).toEqual([]);

      // As áreas desta ilha ficam todas a até 8 hexágonos da chegada.
      expect(map.creatures).toEqual([]);

      const stored = app.get(ExplorationStore).get(user.id)!;
      expect(stored.tamers.size).toBe(0);
      expect(stored.position).toEqual({ q: 0, r: 0 });
    });

    it('manda a lista de música de cada hexágono (area-music/01)', async () => {
      const user = await newUser();
      const { body } = await user.explore({ island_id: published }).expect(201);
      const map = (
        body as {
          map: {
            music: { id: number; tracks: string[] }[];
            tiles: { q: number; r: number; music?: number }[];
          };
        }
      ).map;
      const at = (q: number, r: number) =>
        map.tiles.find((tile) => tile.q === q && tile.r === r)!.music;
      const town = map.music.find(({ tracks }) => tracks[0] === 'town_1')!;
      const danger = map.music.find(({ tracks }) => tracks[0] === 'danger_1')!;
      expect(town.tracks).toEqual(['town_1', 'town_2']);
      expect(danger.tracks).toEqual(['danger_1']);
      expect(at(0, 0)).toBe(town.id);
      expect(at(-1, 0)).toBe(danger.id);
      expect(at(0, 1)).toBe(danger.id);
      expect(at(1, 0)).toBeUndefined();
    });

    it('sorteia os Ecobeasts da área em bandos, longe da chegada (wild-herds/02)', async () => {
      const user = await newUser();
      const { body } = await user
        .explore({ island_id: herdIsland })
        .expect(201);
      const { creatures } = (body as { map: IslandMap }).map;
      expect(creatures).toHaveLength(7);
      for (const creature of creatures) {
        expect(creature.species_id).toBe(RUVO);
        expect(hexDistance(creature, { q: 0, r: 0 })).toBeGreaterThan(8);
      }
      for (const spawn of app
        .get(ExplorationStore)
        .get(user.id)!
        .spawns.values()) {
        expect(spawn.level).toBeGreaterThanOrEqual(3);
        expect(spawn.level).toBeLessThanOrEqual(5);
      }
    });

    it('Procurar enfrenta um Ecobeast da área no hexágono do Domador', async () => {
      const user = await newUser();
      const { body } = await user
        .explore({ island_id: herdIsland })
        .expect(201);
      const target = (body as { map: IslandMap }).map.creatures[0]!;
      const stored = app.get(ExplorationStore).get(user.id)!;
      stored.position = { q: target.q, r: target.r };

      const response = await user
        .wild({ q: target.q, r: target.r })
        .expect(201);

      const spawnId = (response.body as { spawn_id: number }).spawn_id;
      const here = (body as { map: IslandMap }).map.creatures.filter(
        ({ q, r }) => q === target.q && r === target.r,
      );
      expect(here.map(({ id }) => id)).toContain(spawnId);
      expect(stored.spawns.has(spawnId)).toBe(false);
    });

    it('responde 404 a uma ilha só em rascunho ou que não existe', async () => {
      const user = await newUser();
      for (const id of [draftOnly, 2_147_483_647]) {
        const { body } = await user.explore({ island_id: id }).expect(404);
        expect((body as { message: string }).message).toBe(NOT_FOUND);
      }
    });

    it.each([['x'], [0], [-2], [1.5]])(
      'responde 400 ao island_id %j',
      async (islandId) => {
        const user = await newUser();
        const { body } = await user
          .explore({ island_id: islandId })
          .expect(400);
        expect((body as { message: string }).message).toBe(NOT_FOUND);
      },
    );

    it('sem Domador, dá 409 antes de procurar a ilha', async () => {
      const user = await newUser(false);
      const { body } = await user
        .explore({ island_id: 2_147_483_647 })
        .expect(409);
      expect((body as { message: string }).message).toBe(
        'Crie seu Domador primeiro.',
      );
    });

    it('sem corpo, sorteia o mapa de sempre, sem ilha nem ações, só com as pontes dos rios e as pedras de cada bioma', async () => {
      const user = await newUser();
      const { body } = await user.explore().expect(201);
      const map = (body as { map: IslandMap }).map;
      expect(map.island).toBeNull();
      expect(map.actions).toEqual([]);
      // As pedras de cada bioma: as gigantes nas Montanhas (giant-rocks/02), as de gelo
      // na Geleira e os picos e as rachaduras no vulcão (volcano/04).
      const biomes = new Map(
        map.tiles.map((tile) => [`${tile.q},${tile.r}`, tile.biome]),
      );
      const blocked = new Set<string>();
      for (const prop of map.props) {
        const biome = biomes.get(`${prop.q},${prop.r}`);
        const type = prop.prop_type_id;
        if (type >= 131 && type <= 138) {
          expect(biome).toBe('mountain');
          expect(prop.block).toHaveLength(1);
        } else if (ICE_ROCK_TYPES.includes(type)) {
          expect(biome).toBe('glacier');
        } else if (
          BASALT_SPIRE_TYPES.includes(type) ||
          type === LAVA_CRACK_TYPE
        ) {
          expect(biome).toBe('volcano');
        } else {
          expect.unreachable(`peça ${type} fora das famílias do mapa sorteado`);
        }
        const hexes = rockHexes({
          q: prop.q,
          r: prop.r,
          propTypeId: type,
          dx: prop.dx,
          dy: prop.dy,
          variant: prop.variant,
          mirrored: prop.mirrored,
          block: prop.block ?? [],
        });
        for (const key of hexes) blocked.add(key);
      }
      for (const creature of map.creatures) {
        expect(blocked.has(`${creature.q},${creature.r}`)).toBe(false);
      }
      expect(map.trails).toEqual([]);
      expect(map.walls).toEqual([]);
      // As pontes de madeira dos rios que atravessam o mapa (coast-rivers/03).
      for (const bridge of map.bridges) {
        expect(bridge).toMatchObject({ type: 'wood_bridge', width: 28 });
        expect(bridge.points).toHaveLength(4);
      }
      expect(map.npcs).toEqual([]);
      expect(map.tiles.some((tile) => tile.ground !== undefined)).toBe(false);
      expect(map.tiles.length).toBeGreaterThan(1000);
    });

    it('o /docs descreve a lista e o corpo da exploração', async () => {
      const { body: doc } = await request(app.getHttpServer())
        .get('/docs/openapi.json')
        .expect(200);
      expect(doc.paths['/v1/me/islands']?.get?.tags).toEqual(['Ilhas']);
      expect(
        doc.paths['/v1/me/exploration']?.post?.responses?.['404'],
      ).toBeDefined();
      expect(doc.components.schemas.PlayerIslandDto).toBeDefined();
      expect(doc.components.schemas.IslandSummaryDto).toBeDefined();
    });
  });
});
