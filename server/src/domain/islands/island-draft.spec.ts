import {
  canonicalDraft,
  draftError,
  draftHash,
  type DraftItem,
  type DraftNpc,
  type IslandDraft,
  type KnownIds,
  MAX_BRIDGES,
  MAX_GROUND_ITEMS,
  MAX_ISLAND_TILES,
  MAX_NPC_TILES,
  MAX_NPCS,
  MAX_PROPS,
  MAX_SOUND_AREAS,
  MAX_TRAILS,
  MAX_WALLS,
  publishError,
} from './island-draft.js';
import { typeBlockKey } from './blocked-hexes.js';
import { flatCenter } from './hex-pixels.js';

const REFUGE = 1;
const RUVO = 1;
const NILU = 4;
const FLOWERS = 6;
const BENCH = 21;
const known: KnownIds = {
  actionTypeIds: new Set([REFUGE, 2]),
  groundSlugs: new Set(['dirt_trail', 'cobble_floor']),
  speciesIds: new Set([RUVO, NILU]),
  propVariants: new Map([
    [FLOWERS, 4],
    [BENCH, 2],
  ]),
  npcIds: new Set([1, 2]),
  itemIds: new Set([1, 4]),
  interiorIds: new Set([1]),
  wallSlugs: new Set(['wood_fence', 'invisible_wall']),
  bridgeSlugs: new Set(['wood_bridge', 'rope_bridge']),
  propBlocks: new Map(),
  zoneBiomes: new Map([
    ['temperate', 'temperate'],
    ['temperate_woods', 'temperate'],
    ['hill_scree', 'hill'],
  ]),
  musicTrackIds: new Set([1, 2, 3, 4]),
};

function island(): IslandDraft {
  return {
    name: 'Ilha das Brumas',
    start: { q: 0, r: 0 },
    tiles: [
      {
        q: 0,
        r: 0,
        biome: 'temperate',
        height: 1,
        variant: 2,
        ground: 'dirt_trail',
      },
      { q: 1, r: 0, biome: 'hill', height: 2, variant: 3, area: 1 },
      { q: 0, r: 1, biome: 'wshallow', height: 0, variant: 6 },
    ],
    actions: [{ actionTypeId: REFUGE, tiles: [{ q: 0, r: 1 }] }],
    props: [
      {
        propTypeId: FLOWERS,
        q: 1,
        r: 0,
        dx: -7,
        dy: 4,
        variant: 2,
        mirrored: false,
      },
    ],
    areas: [
      {
        key: 1,
        name: 'Bosque do norte',
        colorHex: '#5B8C3A',
        spawnCount: 10,
        species: [{ speciesId: RUVO, weight: 60, minLevel: 3, maxLevel: 6 }],
      },
    ],
  };
}

describe('draftError', () => {
  it('aceita uma ilha válida', () => {
    expect(draftError(island(), known)).toBeNull();
  });

  it('aceita uma ilha pela metade: área sem espécie e chegada na água', () => {
    const draft = island();
    draft.areas[0]!.species = [];
    draft.tiles[0]!.biome = 'wdeep';
    expect(draftError(draft, known)).toBeNull();
  });

  it.each([
    ['', 'O nome da ilha precisa ter de 1 a 40 caracteres.'],
    ['x'.repeat(41), 'O nome da ilha precisa ter de 1 a 40 caracteres.'],
  ])('recusa o nome "%s"', (name, message) => {
    expect(draftError({ ...island(), name }, known)).toBe(message);
  });

  it('recusa uma ilha sem hexágonos', () => {
    const draft = { ...island(), tiles: [], actions: [], objects: [] };
    expect(draftError(draft, known)).toBe(
      'A ilha precisa ter de 1 a 20.000 hexágonos.',
    );
  });

  it('recusa passar de 20.000 hexágonos', () => {
    const tiles = Array.from({ length: MAX_ISLAND_TILES + 1 }, (_, q) => ({
      q,
      r: 0,
      biome: 'temperate' as const,
      height: 1,
      variant: 1,
    }));
    const draft = { ...island(), tiles, actions: [], objects: [], areas: [] };
    expect(draftError(draft, known)).toBe(
      'A ilha precisa ter de 1 a 20.000 hexágonos.',
    );
  });

  it('recusa um hexágono repetido', () => {
    const draft = island();
    draft.tiles.push({ q: 1, r: 0, biome: 'stone', height: 3, variant: 1 });
    expect(draftError(draft, known)).toBe(
      'O hexágono (1, 0) aparece duas vezes.',
    );
  });

  it('recusa um bioma que não é de terreno', () => {
    const draft = island();
    (draft.tiles[0] as { biome: string }).biome = 'lava';
    expect(draftError(draft, known)).toBe(
      'O hexágono (0, 0) tem um bioma que não é de terreno.',
    );
  });

  it('aceita a Colina e a Montanha em qualquer altura', () => {
    const draft = island();
    draft.tiles[0] = { q: 0, r: 0, biome: 'mountain', height: 0, variant: 3 };
    draft.tiles[2] = { q: 0, r: 1, biome: 'wshallow', height: 4, variant: 6 };
    expect(draftError(draft, known)).toBeNull();
  });

  it('aceita a altura 10 (terrain-height/02)', () => {
    const draft = island();
    draft.tiles[0] = { q: 0, r: 0, biome: 'temperate', height: 10, variant: 1 };
    expect(draftError(draft, known)).toBeNull();
  });

  it.each([-1, 11, 1.5])('recusa a altura %d', (height) => {
    const draft = island();
    draft.tiles[0] = { q: 0, r: 0, biome: 'temperate', height, variant: 1 };
    expect(draftError(draft, known)).toBe(
      `O hexágono (0, 0) tem a altura ${height}: vai de 0 a 10.`,
    );
  });

  it.each([
    ['temperate', 7],
    ['wdeep', 0],
    ['hill', 4],
    ['mountain', 1.5],
  ] as const)('recusa a variante %s %d', (biome, variant) => {
    const draft = island();
    draft.tiles[0] = { q: 0, r: 0, biome, height: 1, variant };
    expect(draftError(draft, known)).toBe(
      `O hexágono (0, 0) tem a variante ${variant}: vai de 1 a 3 na Colina e na Montanha, e de 1 a 6 nos outros biomas.`,
    );
  });

  it('recusa a chegada fora da ilha', () => {
    const draft = { ...island(), start: { q: 9, r: 9 } };
    expect(draftError(draft, known)).toBe(
      'A chegada precisa ser um hexágono da ilha.',
    );
  });

  it('recusa um tipo de ação que não existe', () => {
    const draft = island();
    draft.actions[0]!.actionTypeId = 99;
    expect(draftError(draft, known)).toBe(
      'A ação 1 tem um tipo que não existe.',
    );
  });

  it('recusa uma ação sem hexágonos', () => {
    const draft = island();
    draft.actions[0]!.tiles = [];
    expect(draftError(draft, known)).toBe(
      'A ação 1 precisa de pelo menos 1 hexágono.',
    );
  });

  it('recusa uma ação num hexágono que não é da ilha', () => {
    const draft = island();
    draft.actions[0]!.tiles.push({ q: 5, r: 5 });
    expect(draftError(draft, known)).toBe(
      'A ação 1 ocupa (5, 5), que não é da ilha.',
    );
  });

  it('recusa duas ações no mesmo hexágono', () => {
    const draft = island();
    draft.actions.push({ actionTypeId: 2, tiles: [{ q: 0, r: 1 }] });
    expect(draftError(draft, known)).toBe('O hexágono (0, 1) é de duas ações.');
  });

  it('recusa a mesma ação duas vezes no mesmo hexágono', () => {
    const draft = island();
    draft.actions[0]!.tiles.push({ q: 0, r: 1 });
    expect(draftError(draft, known)).toBe('O hexágono (0, 1) é de duas ações.');
  });

  it('recusa um chão que não existe', () => {
    const draft = island();
    draft.tiles[1]!.ground = 'lava_trail';
    expect(draftError(draft, known)).toBe(
      'O hexágono (1, 0) tem um chão que não existe.',
    );
  });

  it('aceita a zona do bioma do hexágono (biome-zones/03)', () => {
    const draft = island();
    draft.tiles[0]!.zone = 'temperate_woods';
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa uma zona que não existe (biome-zones/03)', () => {
    const draft = island();
    draft.tiles[0]!.zone = 'temperate_lava';
    expect(draftError(draft, known)).toBe(
      'O hexágono (0, 0) tem uma zona que não existe.',
    );
  });

  it('recusa a zona de outro bioma (biome-zones/03)', () => {
    const draft = island();
    draft.tiles[0]!.zone = 'hill_scree';
    expect(draftError(draft, known)).toBe(
      'O hexágono (0, 0) tem a zona hill_scree, que não é do bioma temperate.',
    );
  });

  it('leva a zona no hash só quando ela existe (biome-zones/03)', () => {
    const before = draftHash(island());
    const draft = island();
    draft.tiles[0]!.zone = 'temperate_woods';
    expect(draftHash(draft)).not.toBe(before);
    expect(draftHash(island())).toBe(before);
  });

  it('recusa duas áreas com a mesma key', () => {
    const draft = island();
    draft.areas.push({ ...draft.areas[0]!, species: [] });
    expect(draftError(draft, known)).toBe('Duas áreas têm a key 1.');
  });

  it('recusa um hexágono que aponta para uma área que não existe', () => {
    const draft = island();
    draft.tiles[0]!.area = 2;
    expect(draftError(draft, known)).toBe(
      'O hexágono (0, 0) aponta para a área 2, que não existe.',
    );
  });

  it.each(['', 'y'.repeat(41)])('recusa o nome de área "%s"', (name) => {
    const draft = island();
    draft.areas[0]!.name = name;
    expect(draftError(draft, known)).toBe(
      'O nome da área 1 precisa ter de 1 a 40 caracteres.',
    );
  });

  it('recusa uma cor de área fora de #RRGGBB', () => {
    const draft = island();
    draft.areas[0]!.colorHex = 'verde';
    expect(draftError(draft, known)).toBe(
      'A cor da área 1 precisa ser #RRGGBB.',
    );
  });

  it.each([0, 201, -1, 2.5])('recusa a quantidade %d de Ecobeasts', (count) => {
    const draft = island();
    draft.areas[0]!.spawnCount = count;
    expect(draftError(draft, known)).toBe(
      'Na área 1, a quantidade de Ecobeasts precisa ir de 1 a 200.',
    );
  });

  it.each([1, 200])('aceita a quantidade %d de Ecobeasts', (count) => {
    const draft = island();
    draft.areas[0]!.spawnCount = count;
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa uma espécie que não existe', () => {
    const draft = island();
    draft.areas[0]!.species[0]!.speciesId = 999;
    expect(draftError(draft, known)).toBe(
      'A área 1 tem uma espécie que não existe (999).',
    );
  });

  it('recusa a mesma espécie duas vezes na área', () => {
    const draft = island();
    draft.areas[0]!.species.push({ ...draft.areas[0]!.species[0]! });
    expect(draftError(draft, known)).toBe('A área 1 repete a espécie 1.');
  });

  it.each([0, -3, 2.5])('recusa o peso %d', (weight) => {
    const draft = island();
    draft.areas[0]!.species[0]!.weight = weight;
    expect(draftError(draft, known)).toBe(
      'Na área 1, o peso da espécie 1 precisa ser um inteiro maior que 0.',
    );
  });

  it.each([
    [0, 5],
    [5, 101],
    [7, 6],
    [2.5, 6],
  ])('recusa os níveis %d a %d', (minLevel, maxLevel) => {
    const draft = island();
    Object.assign(draft.areas[0]!.species[0]!, { minLevel, maxLevel });
    expect(draftError(draft, known)).toBe(
      'Na área 1, os níveis da espécie 1 precisam ir de 1 a 100, com o mínimo até o máximo.',
    );
  });

  it('aceita o mesmo nível no mínimo e no máximo', () => {
    const draft = island();
    Object.assign(draft.areas[0]!.species[0]!, { minLevel: 5, maxLevel: 5 });
    expect(draftError(draft, known)).toBeNull();
  });
});

describe('publishError', () => {
  it('aceita uma ilha válida', () => {
    expect(publishError(island(), known)).toBeNull();
  });

  it('começa pelas conferências de salvar', () => {
    expect(publishError({ ...island(), name: '' }, known)).toBe(
      'O nome da ilha precisa ter de 1 a 40 caracteres.',
    );
  });

  it.each(['wshallow', 'wdeep'] as const)('recusa a chegada em %s', (biome) => {
    const draft = island();
    draft.tiles[0]!.biome = biome;
    expect(publishError(draft, known)).toBe(
      'A chegada não pode ficar na água.',
    );
  });

  it.each(['lshallow', 'ldeep'] as const)('recusa a chegada em %s', (biome) => {
    const draft = island();
    draft.tiles[0]!.biome = biome;
    expect(publishError(draft, known)).toBe(
      'A chegada não pode ficar na lava.',
    );
  });

  it('recusa a chegada numa ação', () => {
    const draft = island();
    draft.actions[0]!.tiles = [{ q: 0, r: 0 }];
    expect(publishError(draft, known)).toBe(
      'A chegada não pode ficar numa ação.',
    );
  });

  it('recusa uma área sem espécies', () => {
    const draft = island();
    draft.areas[0]!.species = [];
    expect(publishError(draft, known)).toBe(
      'A área "Bosque do norte" não tem nenhuma espécie.',
    );
  });
});

describe('canonicalDraft e draftHash', () => {
  it('não depende da ordem dos hexágonos nem das espécies', () => {
    const shuffled = island();
    shuffled.tiles.reverse();
    shuffled.areas[0]!.species.push({
      speciesId: NILU,
      weight: 1,
      minLevel: 1,
      maxLevel: 2,
    });
    const sorted = island();
    sorted.areas[0]!.species.unshift({
      speciesId: NILU,
      weight: 1,
      minLevel: 1,
      maxLevel: 2,
    });
    expect(canonicalDraft(shuffled)).toBe(canonicalDraft(sorted));
    expect(draftHash(shuffled)).toBe(draftHash(sorted));
  });

  it('não depende dos números das keys, só da ordem delas', () => {
    const renumbered = island();
    renumbered.areas[0]!.key = 7;
    renumbered.tiles[1]!.area = 7;
    expect(draftHash(renumbered)).toBe(draftHash(island()));
  });

  it('muda quando o chão ou o espelho de uma peça mudam', () => {
    const ground = island();
    ground.tiles[0]!.ground = 'cobble_floor';
    const mirrored = island();
    mirrored.props[0]!.mirrored = true;
    for (const changed of [ground, mirrored]) {
      expect(draftHash(changed)).not.toBe(draftHash(island()));
    }
  });

  it('muda quando o terreno muda', () => {
    const changed = island();
    changed.tiles[0]!.variant = 3;
    expect(draftHash(changed)).not.toBe(draftHash(island()));
  });

  it('muda quando a quantidade de Ecobeasts de uma área muda', () => {
    const changed = island();
    changed.areas[0]!.spawnCount = 11;
    expect(draftHash(changed)).not.toBe(draftHash(island()));
    expect(canonicalDraft(changed)).toContain('"spawnCount":11');
  });

  it('é um sha-256 em hexadecimal', () => {
    expect(draftHash(island())).toMatch(/^[0-9a-f]{64}$/);
  });
});

describe('as peças soltas no rascunho (free-props/01)', () => {
  const withProp = (change: Partial<IslandDraft['props'][number]>) => {
    const draft = island();
    draft.props.push({ ...draft.props[0]!, ...change });
    return draft;
  };

  it('aceita uma peça dentro do próprio hexágono', () => {
    expect(draftError(island(), known)).toBeNull();
  });

  it('recusa um tipo que não existe', () => {
    expect(draftError(withProp({ propTypeId: 99 }), known)).toBe(
      'A peça 2 tem um tipo que não existe.',
    );
  });

  it('recusa a variante fora de 1 até as variantes do tipo', () => {
    expect(draftError(withProp({ variant: 5 }), known)).toBe(
      'A peça 2 tem a variante 5: vai de 1 a 4.',
    );
    expect(draftError(withProp({ propTypeId: BENCH, variant: 0 }), known)).toBe(
      'A peça 2 tem a variante 0: vai de 1 a 2.',
    );
  });

  it('recusa um hexágono que não é da ilha', () => {
    expect(draftError(withProp({ q: 2, r: 1 }), known)).toBe(
      'A peça 2 fica em (2, 1), que não é da ilha.',
    );
  });

  it('recusa o pé fora do próprio hexágono', () => {
    expect(draftError(withProp({ dx: 0, dy: -30 }), known)).toBe(
      'A peça 2 tem o pé fora do hexágono (1, 0).',
    );
    expect(draftError(withProp({ dx: 1.5 }), known)).toBe(
      'A peça 2 tem o pé fora do hexágono (1, 0).',
    );
  });

  it('aceita até 20.000 peças e recusa a seguinte (vegetation-brush/02)', () => {
    expect(MAX_PROPS).toBe(20_000);
    const draft = island();
    draft.props = Array.from({ length: MAX_PROPS }, () => draft.props[0]!);
    expect(draftError(draft, known)).toBeNull();
    draft.props.push(draft.props[0]!);
    expect(draftError(draft, known)).toBe('A ilha pode ter até 20.000 peças.');
  });

  it('o rascunho canônico ordena as peças e muda com elas', () => {
    const draft = withProp({ q: 0, r: 0, dx: 3, dy: -2, mirrored: true });
    const reversed = { ...draft, props: [...draft.props].reverse() };
    expect(canonicalDraft(reversed)).toBe(canonicalDraft(draft));
    const props = JSON.parse(canonicalDraft(draft)).props;
    expect(props[0]).toEqual({
      propTypeId: FLOWERS,
      q: 0,
      r: 0,
      dx: 3,
      dy: -2,
      variant: 2,
      mirrored: true,
    });
    expect(draftHash(withProp({ variant: 3 }))).not.toBe(draftHash(draft));
  });
});

describe('a marca sem decorações (free-props/05)', () => {
  it('aceita a marca bare verdadeira ou falsa', () => {
    const draft = island();
    draft.tiles[0]!.bare = true;
    draft.tiles[1]!.bare = false;
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa uma marca bare que não é booleana', () => {
    const draft = island();
    (draft.tiles[1] as { bare?: unknown }).bare = 'sim';
    expect(draftError(draft, known)).toBe(
      'O hexágono (1, 0) tem a marca bare que não é verdadeira nem falsa.',
    );
  });

  it('leva a marca no hash só quando ela é verdadeira', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.tiles[0]!.bare = false;
    expect(draftHash(draft)).toBe(plain);
    draft.tiles[0]!.bare = true;
    expect(draftHash(draft)).not.toBe(plain);
    expect(JSON.parse(canonicalDraft(draft)).tiles[0].bare).toBe(true);
  });
});

describe('os traços de caminho (free-trails/03)', () => {
  // Os pontos são a partir do centro do hexágono (0, 0); o (1, 0) fica em (64, 0).
  const trail = () => ({
    ground: 'dirt_trail',
    width: 22,
    points: [0, 0, 30, -2, 64, 0],
  });

  it('aceita um traço sobre a ilha', () => {
    const draft = island();
    draft.trails = [trail()];
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa um traço com tipo de chão que não existe', () => {
    const draft = island();
    draft.trails = [trail(), { ...trail(), ground: 'lava' }];
    expect(draftError(draft, known)).toBe(
      'O traço 2 tem um tipo de chão que não existe.',
    );
  });

  it('recusa largura fora de 8 a 64', () => {
    const draft = island();
    draft.trails = [{ ...trail(), width: 70 }];
    expect(draftError(draft, known)).toBe(
      'O traço 1 tem a largura 70: vai de 8 a 64.',
    );
    draft.trails = [{ ...trail(), width: 7.5 }];
    expect(draftError(draft, known)).toBe(
      'O traço 1 tem a largura 7.5: vai de 8 a 64.',
    );
  });

  it('recusa um ponto só, mais de 256 pontos ou coordenada quebrada', () => {
    const draft = island();
    const message = 'O traço 1 precisa ter de 2 a 256 pontos inteiros.';
    draft.trails = [{ ...trail(), points: [0, 0] }];
    expect(draftError(draft, known)).toBe(message);
    draft.trails = [
      { ...trail(), points: Array.from({ length: 514 }, () => 0) },
    ];
    expect(draftError(draft, known)).toBe(message);
    draft.trails = [{ ...trail(), points: [0, 0, 1] }];
    expect(draftError(draft, known)).toBe(message);
    draft.trails = [{ ...trail(), points: [0, 0, 1.5, 0] }];
    expect(draftError(draft, known)).toBe(message);
  });

  it('recusa um ponto fora da ilha', () => {
    const draft = island();
    draft.trails = [trail(), { ...trail(), points: [0, 0, 400, 0] }];
    expect(draftError(draft, known)).toBe(
      'O traço 2 tem um ponto fora da ilha.',
    );
  });

  it(`recusa mais de ${MAX_TRAILS} traços`, () => {
    const draft = island();
    draft.trails = Array.from({ length: MAX_TRAILS + 1 }, trail);
    expect(draftError(draft, known)).toBe('A ilha pode ter até 500 traços.');
  });

  it('leva os traços no hash, na ordem, e uma ilha sem traços tem o hash de antes', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.trails = [];
    expect(draftHash(draft)).toBe(plain);
    draft.trails = [trail(), { ...trail(), ground: 'cobble_floor' }];
    const two = draftHash(draft);
    expect(two).not.toBe(plain);
    draft.trails.reverse();
    expect(draftHash(draft)).not.toBe(two);
    expect(JSON.parse(canonicalDraft(draft)).trails[0]).toEqual({
      ground: 'cobble_floor',
      width: 22,
      points: [0, 0, 30, -2, 64, 0],
    });
  });
});

describe('as paredes (free-fences/01)', () => {
  const wall = () => ({ type: 'wood_fence', points: [0, 0, 64, 0] });

  it('aceita uma parede sobre a ilha', () => {
    const draft = island();
    draft.walls = [wall(), { type: 'invisible_wall', points: [0, 0, 30, 4] }];
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa uma parede com tipo que não existe', () => {
    const draft = island();
    draft.walls = [wall(), wall(), { ...wall(), type: 'lava_wall' }];
    expect(draftError(draft, known)).toBe(
      'A parede 3 tem um tipo que não existe.',
    );
  });

  it('recusa um ponto só, mais de 128 pontos ou coordenada quebrada', () => {
    const draft = island();
    const message = 'A parede 1 precisa ter de 2 a 128 pontos inteiros.';
    for (const points of [
      [0, 0],
      Array.from({ length: 258 }, () => 0),
      [0, 0, 1],
      [0, 0, 1.5, 0],
    ]) {
      draft.walls = [{ ...wall(), points }];
      expect(draftError(draft, known)).toBe(message);
    }
  });

  it('recusa um ponto fora da ilha', () => {
    const draft = island();
    draft.walls = [wall(), { ...wall(), points: [0, 0, 400, 0] }];
    expect(draftError(draft, known)).toBe(
      'A parede 2 tem um ponto fora da ilha.',
    );
  });

  it(`recusa mais de ${MAX_WALLS} paredes`, () => {
    const draft = island();
    draft.walls = Array.from({ length: MAX_WALLS + 1 }, wall);
    expect(draftError(draft, known)).toBe('A ilha pode ter até 2.000 paredes.');
  });

  it('leva as paredes no hash, na ordem, e uma ilha sem paredes tem o hash de antes', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.walls = [];
    expect(draftHash(draft)).toBe(plain);
    draft.walls = [wall(), { ...wall(), type: 'invisible_wall' }];
    const two = draftHash(draft);
    expect(two).not.toBe(plain);
    draft.walls.reverse();
    expect(draftHash(draft)).not.toBe(two);
    expect(JSON.parse(canonicalDraft(draft)).walls[0]).toEqual({
      type: 'invisible_wall',
      points: [0, 0, 64, 0],
    });
  });
});

describe('as pontes (bridges/01)', () => {
  const bridge = () => ({ type: 'wood_bridge', points: [0, 0, 64, 0] });

  it('aceita uma ponte com as duas pontas em terra', () => {
    const draft = island();
    draft.bridges = [
      bridge(),
      { type: 'rope_bridge', points: [-20, 4, 70, 6] },
    ];
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa uma ponte com tipo que não existe', () => {
    const draft = island();
    draft.bridges = [bridge(), { ...bridge(), type: 'lava_bridge' }];
    expect(draftError(draft, known)).toBe(
      'A ponte 2 tem um tipo que não existe.',
    );
  });

  it('recusa pontas que não são 2 pares de inteiros', () => {
    const draft = island();
    for (const points of [
      [0, 0],
      [0, 0, 64],
      [0, 0, 32, 0, 64, 0],
      [0, 0, 63.5, 0],
    ]) {
      draft.bridges = [{ ...bridge(), points }];
      expect(draftError(draft, known)).toBe('A ponte 1 precisa ter 2 pontas.');
    }
  });

  it('recusa uma ponta fora da ilha ou na água', () => {
    const draft = island();
    for (const points of [
      [0, 0, 400, 0],
      [0, 0, 32, 42],
    ]) {
      draft.bridges = [{ ...bridge(), points }];
      expect(draftError(draft, known)).toBe(
        'A ponta da ponte precisa ficar em terra.',
      );
    }
  });

  it('recusa pontas a menos de 16 px', () => {
    const draft = island();
    draft.bridges = [bridge(), { ...bridge(), points: [0, 0, 10, 12] }];
    expect(draftError(draft, known)).toBe(
      'A ponte 2 precisa ter pelo menos 16 px.',
    );
    draft.bridges = [{ ...bridge(), points: [0, 0, 16, 0] }];
    expect(draftError(draft, known)).toBeNull();
  });

  it('aceita a largura de 16 a 64 px e recusa fora disso', () => {
    const draft = island();
    for (const width of [16, 28, 64]) {
      draft.bridges = [{ ...bridge(), width }];
      expect(draftError(draft, known)).toBeNull();
    }
    for (const width of [15, 65, 20.5]) {
      draft.bridges = [bridge(), { ...bridge(), width }];
      expect(draftError(draft, known)).toBe(
        'A ponte 2 precisa ter de 16 a 64 px de largura.',
      );
    }
  });

  it('sem largura, a ponte tem 28 px, e a largura entra no hash', () => {
    const draft = island();
    draft.bridges = [bridge()];
    const missing = draftHash(draft);
    expect(JSON.parse(canonicalDraft(draft)).bridges[0].width).toBe(28);
    draft.bridges = [{ ...bridge(), width: 28 }];
    expect(draftHash(draft)).toBe(missing);
    draft.bridges = [{ ...bridge(), width: 40 }];
    expect(draftHash(draft)).not.toBe(missing);
  });

  it(`recusa mais de ${MAX_BRIDGES} pontes`, () => {
    const draft = island();
    draft.bridges = Array.from({ length: MAX_BRIDGES + 1 }, bridge);
    expect(draftError(draft, known)).toBe('A ilha pode ter até 500 pontes.');
  });

  it('leva as pontes no hash, na ordem, e uma ilha sem pontes tem o hash de antes', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.bridges = [];
    expect(draftHash(draft)).toBe(plain);
    draft.bridges = [bridge(), { ...bridge(), type: 'rope_bridge' }];
    const two = draftHash(draft);
    expect(two).not.toBe(plain);
    draft.bridges.reverse();
    expect(draftHash(draft)).not.toBe(two);
    expect(JSON.parse(canonicalDraft(draft)).bridges[0]).toEqual({
      type: 'rope_bridge',
      points: [0, 0, 64, 0],
      width: 28,
    });
  });
});

describe('os NPCs da ilha (island-npcs/01)', () => {
  const npc = (): DraftNpc => ({
    npcId: 1,
    q: 0,
    r: 0,
    still: false,
    tiles: [
      { q: 1, r: 0 },
      { q: 0, r: 1 },
    ],
    dialogue: 'Bem-vindo!\n\nO Refúgio fica ali.',
    actionTypeId: REFUGE,
  });
  // Na ilha de teste, (0, 1) é água; aqui ela vira terra para o passeio.
  const landIsland = (): IslandDraft => {
    const draft = island();
    draft.tiles[2] = { q: 0, r: 1, biome: 'temperate', height: 1, variant: 1 };
    return draft;
  };
  const withNpcs = (...npcs: DraftNpc[]): IslandDraft => ({
    ...landIsland(),
    npcs,
  });

  it('aceita NPCs parados, passeando, sem diálogo e sem ação', () => {
    expect(
      draftError(
        withNpcs(npc(), {
          ...npc(),
          npcId: 2,
          still: true,
          tiles: [],
          dialogue: '',
          actionTypeId: null,
        }),
        known,
      ),
    ).toBeNull();
  });

  it.each<[string, Partial<DraftNpc>, string]>([
    ['fora do catálogo', { npcId: 9 }, 'O NPC 2 não existe no catálogo.'],
    [
      'nascendo fora da ilha',
      { q: 3, r: 1 },
      'O NPC 2 fica em (3, 1), que não é da ilha.',
    ],
    [
      'passeando fora da ilha',
      { tiles: [{ q: 4, r: 1 }] },
      'O NPC 2 passeia por (4, 1), que não é da ilha.',
    ],
    [
      'repetindo um hexágono do passeio',
      {
        tiles: [
          { q: 1, r: 0 },
          { q: 1, r: 0 },
        ],
      },
      'O NPC 2 repete o hexágono (1, 0) no passeio.',
    ],
    [
      'repetindo o hexágono de nascimento',
      { tiles: [{ q: 0, r: 0 }] },
      'O NPC 2 repete o hexágono (0, 0) no passeio.',
    ],
    [
      'com diálogo de mais de 2.000 caracteres',
      { dialogue: 'a'.repeat(2_001) },
      'O diálogo do NPC 2 passa de 2.000 caracteres.',
    ],
    [
      'com uma ação que não existe',
      { actionTypeId: 9 },
      'O NPC 2 tem uma ação que não existe.',
    ],
  ])('recusa um NPC %s', (_label, change, message) => {
    expect(draftError(withNpcs(npc(), { ...npc(), ...change }), known)).toBe(
      message,
    );
  });

  it('recusa um NPC nascendo ou passeando na água (bridges/04)', () => {
    const draft: IslandDraft = { ...island(), npcs: [{ ...npc(), tiles: [] }] };
    expect(draftError(draft, known)).toBeNull();
    draft.npcs = [{ ...npc(), q: 0, r: 1, tiles: [] }];
    expect(draftError(draft, known)).toBe(
      'O NPC não pode ficar na água nem na lava.',
    );
    draft.npcs = [
      {
        ...npc(),
        tiles: [
          { q: 1, r: 0 },
          { q: 0, r: 1 },
        ],
      },
    ];
    expect(draftError(draft, known)).toBe(
      'O NPC não pode ficar na água nem na lava.',
    );
  });

  it('conta o diálogo em caracteres, não em unidades de UTF-16', () => {
    expect(
      draftError(withNpcs({ ...npc(), dialogue: '😀'.repeat(2_000) }), known),
    ).toBeNull();
  });

  it(`recusa mais de ${MAX_NPC_TILES} hexágonos no passeio`, () => {
    const draft = withNpcs(npc());
    const row = Array.from({ length: MAX_NPC_TILES + 1 }, (_, q) => ({
      q: q + 10,
      r: 5,
    }));
    draft.tiles.push(
      ...row.map((coord) => ({
        ...coord,
        biome: 'temperate' as const,
        height: 1,
        variant: 1,
      })),
    );
    draft.npcs = [npc(), { ...npc(), tiles: row.slice(0, MAX_NPC_TILES) }];
    expect(draftError(draft, known)).toBeNull();
    draft.npcs = [npc(), { ...npc(), tiles: row }];
    expect(draftError(draft, known)).toBe(
      'O NPC 2 passeia por mais de 40 hexágonos.',
    );
  });

  it(`recusa mais de ${MAX_NPCS} NPCs`, () => {
    const draft = withNpcs(...Array.from({ length: MAX_NPCS + 1 }, npc));
    expect(draftError(draft, known)).toBe('A ilha pode ter até 200 NPCs.');
  });

  it('uma ilha sem NPC tem o hash de antes', () => {
    const plain = draftHash(landIsland());
    expect(draftHash(withNpcs())).toBe(plain);
    expect(draftHash(withNpcs(npc()))).not.toBe(plain);
  });

  it('ordena os NPCs por (r, q, npc_id) e o passeio por (r, q)', () => {
    const later = { ...npc(), npcId: 2, q: 1, r: 0, tiles: [] };
    const first = { ...npc(), npcId: 2 };
    const draft = withNpcs(later, npc(), first);
    const reversed = withNpcs(first, npc(), later);
    expect(canonicalDraft(reversed)).toBe(canonicalDraft(draft));
    const npcs = JSON.parse(canonicalDraft(draft)).npcs;
    expect(npcs.map(({ npcId, q }: DraftNpc) => [npcId, q])).toEqual([
      [1, 0],
      [2, 0],
      [2, 1],
    ]);
    expect(npcs[0]).toEqual({
      npcId: 1,
      q: 0,
      r: 0,
      still: false,
      tiles: [
        { q: 1, r: 0 },
        { q: 0, r: 1 },
      ],
      dialogue: 'Bem-vindo!\n\nO Refúgio fica ali.',
      actionTypeId: REFUGE,
    });
    const shuffled = withNpcs({ ...npc(), tiles: [...npc().tiles].reverse() });
    expect(draftHash(shuffled)).toBe(draftHash(withNpcs(npc())));
    expect(draftHash(withNpcs({ ...npc(), still: true }))).not.toBe(
      draftHash(withNpcs(npc())),
    );
  });
});

describe('os itens no chão (auralis/09)', () => {
  const item = (): DraftItem => ({
    key: 77,
    itemId: 1,
    q: 1,
    r: 0,
    quantity: 2,
    once: true,
    hidden: false,
  });
  const withItems = (...items: DraftItem[]): IslandDraft => ({
    ...island(),
    items,
  });

  it('aceita itens visíveis e escondidos, que voltam ou não', () => {
    expect(
      draftError(
        withItems(item(), {
          ...item(),
          key: 3,
          itemId: 4,
          q: 0,
          r: 0,
          once: false,
          hidden: true,
        }),
        known,
      ),
    ).toBeNull();
  });

  it.each<[string, Partial<DraftItem>, string]>([
    ['com a key 0', { key: 0 }, 'O item no chão 2 tem a key inválida.'],
    [
      'com a key repetida',
      { key: 77, q: 0 },
      'Dois itens no chão têm a key 77.',
    ],
    [
      'fora do catálogo',
      { itemId: 9, q: 0 },
      'O item no chão 2 não existe no catálogo.',
    ],
    [
      'fora da ilha',
      { q: 5, r: 5 },
      'O item no chão 2 fica em (5, 5), que não é da ilha.',
    ],
    [
      'na água',
      { q: 0, r: 1 },
      'O item no chão não pode ficar na água nem na lava.',
    ],
    ['no hexágono de outro', {}, 'Dois itens ficam no hexágono (1, 0).'],
    [
      'com a quantidade 100',
      { q: 0, quantity: 100 },
      'O item no chão 2 precisa ter a quantidade de 1 a 99.',
    ],
  ])('recusa um item %s', (_label, change, message) => {
    expect(
      draftError(withItems(item(), { ...item(), key: 5, ...change }), known),
    ).toBe(message);
  });

  it(`recusa mais de ${MAX_GROUND_ITEMS} itens`, () => {
    const items = Array.from({ length: MAX_GROUND_ITEMS + 1 }, (_, index) => ({
      ...item(),
      key: index + 1,
    }));
    expect(draftError(withItems(...items), known)).toBe(
      'A ilha pode ter até 500 itens no chão.',
    );
  });

  it('não publica um item num hexágono bloqueado', () => {
    const draft = withItems(item());
    expect(publishError(draft, known)).toBeNull();
    const origin = flatCenter({ q: 0, r: 0 });
    const center = flatCenter({ q: 1, r: 0 });
    const x = center.x - origin.x;
    const y = center.y - origin.y;
    draft.walls = [{ type: 'invisible_wall', points: [x - 5, y, x + 5, y] }];
    expect(publishError(draft, known)).toBe(
      'O item no chão em (1, 0) fica num hexágono bloqueado.',
    );
  });

  it('uma ilha sem item tem o hash de antes, e a ordem da lista não muda o hash', () => {
    const plain = draftHash(island());
    expect(draftHash(withItems())).toBe(plain);
    const other = { ...item(), key: 3, q: 0, r: 0 };
    expect(draftHash(withItems(item(), other))).not.toBe(plain);
    expect(draftHash(withItems(other, item()))).toBe(
      draftHash(withItems(item(), other)),
    );
    expect(draftHash(withItems({ ...item(), hidden: true }))).not.toBe(
      draftHash(withItems(item())),
    );
  });
});

describe('o item no chão de uma missão (auralis/12)', () => {
  const item = (questId?: number | null): DraftItem => ({
    key: 2,
    itemId: 1,
    q: 1,
    r: 0,
    quantity: 1,
    once: true,
    hidden: false,
    ...(questId === undefined ? {} : { questId }),
  });
  const withItem = (entry: DraftItem): IslandDraft => ({
    ...island(),
    items: [entry],
  });
  const withQuests = { ...known, questIds: new Set([7]) };

  it('aceita uma missão desta ilha, e sem missão o item sempre aparece', () => {
    expect(draftError(withItem(item(7)), withQuests)).toBeNull();
    expect(draftError(withItem(item(null)), known)).toBeNull();
  });

  it('recusa uma missão que não é desta ilha', () => {
    expect(draftError(withItem(item(8)), withQuests)).toBe(
      'O item no chão 1 pede uma missão que não é desta ilha.',
    );
    expect(draftError(withItem(item(7)), known)).toBe(
      'O item no chão 1 pede uma missão que não é desta ilha.',
    );
  });

  it('o item sem missão tem o hash de antes, e a missão muda o hash', () => {
    const plain = draftHash(withItem(item()));
    expect(draftHash(withItem(item(null)))).toBe(plain);
    expect(draftHash(withItem(item(7)))).not.toBe(plain);
  });
});

describe('as linhas de bloqueio das peças (free-objects/01)', () => {
  const square = { closed: true, points: [-10, -10, 10, -10, 10, 10, -10, 10] };
  const atStart = () => ({
    propTypeId: BENCH,
    q: 0,
    r: 0,
    dx: 0,
    dy: 0,
    variant: 1,
    mirrored: false,
  });

  it('aceita uma peça com linhas ajustadas, abertas e fechadas', () => {
    const draft = island();
    draft.props[0]!.block = [square, { closed: false, points: [0, 0, 5, 5] }];
    expect(draftError(draft, known)).toBeNull();
  });

  it('recusa linhas fora dos limites', () => {
    const draft = island();
    const cases: [object, string][] = [
      [
        { closed: false, points: [0, 0] },
        'precisa ter de 2 a 64 pontos inteiros',
      ],
      [
        { closed: false, points: Array.from({ length: 130 }, () => 0) },
        'precisa ter de 2 a 64 pontos inteiros',
      ],
      [
        { closed: false, points: [0, 0, 1.5, 0] },
        'precisa ter de 2 a 64 pontos inteiros',
      ],
      [
        { closed: true, points: [0, 0, 5, 5] },
        'fechada precisa ter pelo menos 3 pontos',
      ],
      [
        { closed: false, points: [0, 0, 513, 0] },
        'tem um ponto a mais de 512 pixels do pé',
      ],
    ];
    for (const [line, message] of cases) {
      draft.props[0]!.block = [line as typeof square];
      expect(draftError(draft, known)).toBe(
        `A linha de bloqueio 1 da peça 1 ${message}.`,
      );
    }
    draft.props[0]!.block = Array.from({ length: 9 }, () => square);
    expect(draftError(draft, known)).toBe(
      'A peça 1 pode ter até 8 linhas de bloqueio.',
    );
  });

  it('recusa mais de 2.000 peças que bloqueiam, contando as linhas do tipo', () => {
    const typed: KnownIds = {
      ...known,
      propBlocks: new Map([[typeBlockKey(BENCH, 0), [square]]]),
    };
    const draft = island();
    const bench = { ...draft.props[0]!, propTypeId: BENCH, variant: 1 };
    draft.props = Array.from({ length: 2000 }, () => ({ ...bench }));
    expect(draftError(draft, typed)).toBeNull();
    draft.props.push({
      ...draft.props[0]!,
      propTypeId: FLOWERS,
      block: [square],
    });
    expect(draftError(draft, typed)).toBe(
      'A ilha pode ter até 2.000 peças que bloqueiam.',
    );
    draft.props[0]!.block = [];
    expect(draftError(draft, typed)).toBeNull();
  });

  it('recusa a chegada tocada pela linha de uma peça, do tipo ou ajustada', () => {
    const draft = island();
    draft.props = [atStart()];
    expect(publishError(draft, known)).toBeNull();
    const typed: KnownIds = {
      ...known,
      propBlocks: new Map([[typeBlockKey(BENCH, 0), [square]]]),
    };
    expect(publishError(draft, typed)).toBe(
      'A chegada não pode ficar num hexágono bloqueado.',
    );
    draft.props[0]!.block = [];
    expect(publishError(draft, typed)).toBeNull();
    draft.props[0]!.block = [{ closed: false, points: [-3, 0, 3, 0] }];
    expect(publishError(draft, known)).toBe(
      'A chegada não pode ficar num hexágono bloqueado.',
    );
  });

  it('recusa a chegada tocada por uma parede', () => {
    const draft = island();
    draft.walls = [{ type: 'invisible_wall', points: [0, 0, 20, 0] }];
    expect(publishError(draft, known)).toBe(
      'A chegada não pode ficar num hexágono bloqueado.',
    );
  });

  it('leva o bloqueio no hash só nas peças ajustadas', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.props[0]!.block = [];
    const empty = draftHash(draft);
    expect(empty).not.toBe(plain);
    draft.props[0]!.block = [square];
    expect(draftHash(draft)).not.toBe(empty);
    expect(JSON.parse(canonicalDraft(draft)).props[0].block).toEqual([square]);
    delete draft.props[0]!.block;
    expect(draftHash(draft)).toBe(plain);
  });
});

describe('a ação das peças (free-objects/03)', () => {
  it('aceita uma peça com ação que existe e recusa uma que não existe', () => {
    const draft = island();
    draft.props[0]!.actionTypeId = REFUGE;
    expect(draftError(draft, known)).toBeNull();
    draft.props[0]!.actionTypeId = 99;
    expect(draftError(draft, known)).toBe(
      'A peça 1 tem uma ação que não existe.',
    );
  });

  it('recusa mais de 500 peças com ação', () => {
    const draft = island();
    const prop = { ...draft.props[0]!, actionTypeId: REFUGE };
    draft.props = Array.from({ length: 500 }, () => ({ ...prop }));
    expect(draftError(draft, known)).toBeNull();
    draft.props.push({ ...prop });
    expect(draftError(draft, known)).toBe(
      'A ilha pode ter até 500 peças com ação.',
    );
  });

  it('leva a ação no hash só quando a peça tem uma', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.props[0]!.actionTypeId = REFUGE;
    expect(draftHash(draft)).not.toBe(plain);
    expect(JSON.parse(canonicalDraft(draft)).props[0].actionTypeId).toBe(
      REFUGE,
    );
    delete draft.props[0]!.actionTypeId;
    expect(draftHash(draft)).toBe(plain);
  });
});

describe('a fala das peças (prop-dialogue/01)', () => {
  it('aceita até 2.000 caracteres e recusa mais', () => {
    const draft = island();
    draft.props[0]!.dialogue = '🪧'.repeat(2000);
    expect(draftError(draft, known)).toBeNull();
    draft.props[0]!.dialogue += 'a';
    expect(draftError(draft, known)).toBe(
      'A fala da peça 1 passa de 2.000 caracteres.',
    );
  });

  it('leva a fala no hash só quando a peça tem texto', () => {
    const draft = island();
    const plain = draftHash(draft);
    draft.props[0]!.dialogue = 'Refúgio ao norte.';
    expect(draftHash(draft)).not.toBe(plain);
    draft.props[0]!.dialogue = '';
    expect(draftHash(draft)).toBe(plain);
  });
});

describe('as músicas das áreas (area-music/01)', () => {
  function withMusic(): IslandDraft {
    const draft = island();
    draft.areas[0]!.tracks = [4];
    draft.soundAreas = [
      { key: 3, name: 'Vila', colorHex: '#C08040', tracks: [2, 3] },
    ];
    draft.tiles[0]!.sound = 3;
    draft.tiles[1]!.sound = 3;
    return draft;
  }

  it('aceita listas nas áreas e as áreas de música', () => {
    expect(draftError(withMusic(), known)).toBeNull();
  });

  it('recusa música que não existe', () => {
    const draft = withMusic();
    draft.soundAreas![0]!.tracks = [2, 99];
    expect(draftError(draft, known)).toBe(
      'A área de música 3 tem uma música que não existe (99).',
    );
    const area = withMusic();
    area.areas[0]!.tracks = [99];
    expect(draftError(area, known)).toBe(
      'A área 1 tem uma música que não existe (99).',
    );
  });

  it('recusa música repetida na lista', () => {
    const draft = withMusic();
    draft.areas[0]!.tracks = [4, 4];
    expect(draftError(draft, known)).toBe('A área 1 repete a música 4.');
  });

  it('recusa mais de 20 músicas numa lista', () => {
    const draft = withMusic();
    const many = new Set(Array.from({ length: 21 }, (_, i) => i + 1));
    draft.soundAreas![0]!.tracks = [...many];
    expect(draftError(draft, { ...known, musicTrackIds: many })).toBe(
      'A área de música 3 passa de 20 músicas.',
    );
  });

  it('recusa área de música sem nenhuma música', () => {
    const draft = withMusic();
    draft.soundAreas![0]!.tracks = [];
    expect(draftError(draft, known)).toBe(
      'A área de música "Vila" não tem nenhuma música.',
    );
  });

  it('recusa nome e cor fora da regra', () => {
    const name = withMusic();
    name.soundAreas![0]!.name = '';
    expect(draftError(name, known)).toBe(
      'O nome da área de música 3 precisa ter de 1 a 40 caracteres.',
    );
    const color = withMusic();
    color.soundAreas![0]!.colorHex = 'red';
    expect(draftError(color, known)).toBe(
      'A cor da área de música 3 precisa ser #RRGGBB.',
    );
  });

  it('recusa mais áreas de música que o limite e keys repetidas', () => {
    const draft = withMusic();
    draft.soundAreas = Array.from({ length: MAX_SOUND_AREAS + 1 }, (_, i) => ({
      key: i + 1,
      name: `Área ${i + 1}`,
      colorHex: '#112233',
      tracks: [1],
    }));
    expect(draftError(draft, known)).toBe(
      'A ilha pode ter no máximo 100 áreas de música.',
    );
    const twice = withMusic();
    twice.soundAreas!.push({ ...twice.soundAreas![0]! });
    expect(draftError(twice, known)).toBe('Duas áreas de música têm a key 3.');
  });

  it('recusa hexágono apontando para área de música que não existe', () => {
    const draft = withMusic();
    draft.tiles[2]!.sound = 8;
    expect(draftError(draft, known)).toBe(
      'O hexágono (0, 1) aponta para a área de música 8, que não existe.',
    );
  });

  it('sem música, o hash é o de antes', () => {
    const plain = island();
    expect(canonicalDraft(plain)).not.toMatch(/sound|tracks/);
    const empty = island();
    empty.areas[0]!.tracks = [];
    empty.soundAreas = [];
    expect(draftHash(empty)).toBe(draftHash(plain));
  });

  it('a música entra no hash, com as áreas de música numeradas de novo', () => {
    const draft = withMusic();
    expect(draftHash(draft)).not.toBe(draftHash(island()));
    const canonical = canonicalDraft(draft);
    expect(canonical).toContain('"sound":1');
    expect(canonical).toContain(
      '"soundAreas":[{"key":1,"name":"Vila","colorHex":"#C08040","tracks":[2,3]}]',
    );
    expect(canonical).toContain('"tracks":[4]');
    const order = withMusic();
    order.soundAreas![0]!.tracks = [3, 2];
    expect(draftHash(order)).not.toBe(draftHash(draft));
  });
});
