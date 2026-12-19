import { always, makeEffect, makeSkill } from '../battle/testing.js';
import type { Combatant } from '../battle/types.js';
import { hexDistance, type HexCoord } from '../exploration/hex.js';
import { chooseEnemyVez } from './board-ai.js';
import { makeBoard } from './board.js';
import {
  at,
  boardCatalog,
  fighter,
  FIRE_GROUND,
  GROWL,
  makeBoardState,
  SCRATCH,
  wild,
} from './testing.js';

const catalog = boardCatalog();
const ENEMY = { side: 'enemy', position: 0 } as const;
const NO_PP = [
  { skillId: 1, currentPp: 0 },
  { skillId: 2, currentPp: 0 },
];

describe('a vez do selvagem', () => {
  it('a 2 hexágonos, anda 1 até o Ecobeast do jogador e ataca de onde chegou', () => {
    const scratcher = wild(30, { skills: [{ skillId: 1, currentPp: 35 }] });
    const state = makeBoardState([fighter(10)], [scratcher], {
      cells: { enemy: [at(1, 2)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.move).toBeDefined();
    expect(hexDistance(vez.move!, at(1, 4))).toBe(1);
    expect(vez.action).toMatchObject({ type: 'skill', target: at(1, 4) });
  });

  it('se já alcança alguém, fica onde está e ataca', () => {
    const state = makeBoardState([fighter(10)], [wild(30)], {
      cells: { enemy: [at(2, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.move).toBeUndefined();
    expect(vez.action.type).toBe('skill');
  });

  it('entre dois hexágonos igualmente bons, prefere o sem marca', () => {
    const onlyScratch = wild(30, { skills: [{ skillId: 1, currentPp: 35 }] });
    const state = makeBoardState(
      [fighter(10)],
      [onlyScratch],
      { cells: { enemy: [at(1, 2)] }, queue: [ENEMY] },
      {
        marks: [{ cell: at(1, 3), groundEffectId: FIRE_GROUND, remaining: 6 }],
      },
    );
    for (const roll of [0.1, 0.9]) {
      const vez = chooseEnemyVez(state, catalog, always(roll), ENEMY);
      expect(vez.move).toEqual(at(0, 3));
    }
  });

  it('sem PP, usa a emergência em quem está ao lado', () => {
    const state = makeBoardState([fighter(10)], [wild(30, { skills: NO_PP })], {
      cells: { enemy: [at(1, 2)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'emergency', target: at(1, 4) });
  });

  it('sem nada que alcance depois de andar, só se aproxima e espera', () => {
    const state = makeBoardState([fighter(10)], [wild(30, { skills: NO_PP })], {
      cells: { player: [at(1, 5)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.move).toBeDefined();
    expect(vez.action).toEqual({ type: 'wait' });
  });
});

describe('o selvagem e o countdown (skill-cooldown/01)', () => {
  it('não usa a Técnica bloqueada nem a emergência: só espera', () => {
    const blocked = wild(30, {
      skills: [{ skillId: 1, currentPp: 35, readyRound: 3 }],
    });
    const state = makeBoardState([fighter(10)], [blocked], {
      cells: { enemy: [at(1, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });

  it('com a Técnica de volta, ataca', () => {
    const ready = wild(30, {
      skills: [{ skillId: 1, currentPp: 35, readyRound: 1 }],
    });
    const state = makeBoardState([fighter(10)], [ready], {
      cells: { enemy: [at(1, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.action).toMatchObject({ type: 'skill', slot: 1 });
  });
});

describe('o selvagem e o alvo do time (skill-editor/03)', () => {
  const SUNBATH = makeSkill({
    id: 40,
    category: 'support',
    power: 0,
    targetSlug: 'ally',
    effects: [makeEffect({ effectSlug: 'heal', percent: 50 })],
  });
  const withSun = boardCatalog([SUNBATH]);

  function pack(allyHp: number) {
    const healer = wild(30, {
      skills: [{ skillId: SUNBATH.id, currentPp: 10 }],
    });
    return makeBoardState(
      [fighter(10)],
      [healer, wild(5, { currentHp: allyHp })],
      {
        slots: { player: 1, enemy: 2 },
        cells: { player: [at(1, 5)], enemy: [at(0, 1), at(1, 1)] },
        queue: [ENEMY],
      },
    );
  }

  it('cura o aliado ao lado com menos da metade do HP, sem andar', () => {
    const vez = chooseEnemyVez(pack(80), withSun, always(0.5), ENEMY);
    expect(vez.move).toBeUndefined();
    expect(vez.action).toEqual({ type: 'skill', slot: 1, target: at(1, 1) });
  });

  it('com todos acima da metade, não usa', () => {
    const vez = chooseEnemyVez(pack(150), withSun, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });
});

describe('o selvagem atordoado e o dano fixo (puffcoo-line/01)', () => {
  it('atordoado, não anda: espera de onde está', () => {
    const scratcher = wild(30, {
      isDazed: true,
      skills: [{ skillId: 1, currentPp: 35 }],
    });
    const state = makeBoardState([fighter(10)], [scratcher], {
      cells: { enemy: [at(1, 2)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.move).toBeUndefined();
    expect(vez.action).toEqual({ type: 'wait' });
  });

  it('uma Técnica de dano fixo com poder 0 conta como ataque', () => {
    const volley = makeSkill({
      id: 57,
      power: 0,
      category: 'special',
      areaShape: 'line',
      range: 6,
      minHits: 2,
      maxHits: 5,
      effects: [makeEffect({ effectSlug: 'fixed_damage', value: 15 })],
    });
    const archer = wild(30, { skills: [{ skillId: 57, currentPp: 10 }] });
    // De at(2, 1), a linha chega reta em at(1, 4).
    const state = makeBoardState([fighter(10)], [archer], {
      cells: { enemy: [at(2, 1)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(
      state,
      boardCatalog([volley]),
      always(0.5),
      ENEMY,
    );
    expect(vez.move).toBeUndefined();
    expect(vez.action).toMatchObject({
      type: 'skill',
      slot: 1,
      target: at(1, 4),
    });
  });
});

describe('o selvagem preso e o Jardim (field-effects/01)', () => {
  const GARDEN = 10;
  const withGarden = boardCatalog();
  withGarden.groundEffects.set(GARDEN, {
    damagePercent: null,
    healPercent: 6,
    statusSlug: null,
    stats: [],
  });
  const scratching = { skills: [{ skillId: 1, currentPp: 35 }] };

  it('preso, não anda: espera de onde está', () => {
    const state = makeBoardState(
      [fighter(10)],
      [wild(30, { trappedTurns: 2, ...scratching })],
      { cells: { enemy: [at(1, 2)] }, queue: [ENEMY] },
    );
    const vez = chooseEnemyVez(state, catalog, always(0.5), ENEMY);
    expect(vez.move).toBeUndefined();
  });

  it('ferido, anda até o Jardim ao alcance', () => {
    const state = makeBoardState(
      [fighter(10)],
      [wild(30, { currentHp: 60, ...scratching })],
      { cells: { enemy: [at(1, 1)] }, queue: [ENEMY] },
      { marks: [{ cell: at(2, 1), groundEffectId: GARDEN, remaining: 6 }] },
    );
    const vez = chooseEnemyVez(state, withGarden, always(0.5), ENEMY);
    expect(vez.move).toEqual(at(2, 1));
  });

  it('com o HP cheio, não vai ao Jardim', () => {
    const state = makeBoardState(
      [fighter(10)],
      [wild(30, scratching)],
      { cells: { enemy: [at(1, 1)] }, queue: [ENEMY] },
      { marks: [{ cell: at(2, 1), groundEffectId: GARDEN, remaining: 6 }] },
    );
    const vez = chooseEnemyVez(state, withGarden, always(0.5), ENEMY);
    expect(vez.move).not.toEqual(at(2, 1));
  });
});

describe('o Domador e o Curandeiro (creature-roles/03)', () => {
  const REVIVE = makeSkill({
    id: 151,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    effects: [makeEffect({ effectSlug: 'revive', percent: 25 })],
  });
  const TEA = makeSkill({
    id: 152,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    range: 2,
    effects: [makeEffect({ effectSlug: 'cleanse' })],
  });
  const healerCatalog = boardCatalog([REVIVE, TEA]);
  const down = (level: number, hp = 200) =>
    wild(5, {
      level,
      currentHp: 0,
      fainted: true,
      stats: { ...wild(5).stats, hp },
    });

  it('revive o caído de maior nível e, no empate, o de mais HP máximo', () => {
    const healer = wild(30, { skills: [{ skillId: REVIVE.id, currentPp: 3 }] });
    const state = makeBoardState(
      [fighter(10)],
      [healer, down(10), down(20, 150), down(20, 180)],
      { cells: { enemy: [at(1, 0)] }, queue: [ENEMY] },
    );
    const vez = chooseEnemyVez(state, healerCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'skill', slot: 1, team_index: 3 });
  });

  it('prefere reviver a atacar', () => {
    const healer = wild(30, {
      skills: [
        { skillId: 1, currentPp: 35 },
        { skillId: REVIVE.id, currentPp: 3 },
      ],
    });
    const state = makeBoardState([fighter(10)], [healer, down(10)], {
      cells: { enemy: [at(1, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, healerCatalog, always(0.5), ENEMY);
    expect(vez.action).toMatchObject({ slot: 2, team_index: 1 });
  });

  it('limpa o envenenado antes do confuso, e sem estado ruim não usa', () => {
    const healer = wild(30, { skills: [{ skillId: TEA.id, currentPp: 10 }] });
    const confused = wild(5, { confusionTurns: 3, isDazed: true });
    const poisoned = wild(5, { statusSlug: 'poison' });
    const state = makeBoardState([fighter(10)], [healer, confused, poisoned], {
      slots: { player: 1, enemy: 3 },
      cells: { enemy: [at(1, 0), at(0, 1), at(2, 1)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, healerCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'skill', slot: 1, target: at(2, 1) });

    state.enemy.team[1]!.confusionTurns = 0;
    state.enemy.team[1]!.isDazed = false;
    state.enemy.team[2]!.statusSlug = null;
    const idle = chooseEnemyVez(state, healerCatalog, always(0.5), ENEMY);
    expect(idle.action.type).toBe('wait');
  });
});

describe('o Guardião na IA (creature-roles/04)', () => {
  const PROVOKE = makeSkill({
    id: 153,
    category: 'support',
    power: 0,
    range: 3,
    effects: [
      makeEffect({ effectSlug: 'apply_status', statusSlug: 'provoked' }),
    ],
  });
  const GUARD = makeSkill({
    id: 155,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    effects: [
      makeEffect({ effectSlug: 'apply_status', statusSlug: 'guarded' }),
    ],
  });
  const guardianCatalog = boardCatalog([PROVOKE, GUARD]);
  const twoPlayers = (enemy: ReturnType<typeof wild>) =>
    makeBoardState([fighter(10), fighter(10)], [enemy], {
      slots: { player: 2, enemy: 1 },
      cells: { player: [at(1, 4), at(2, 4)], enemy: [at(1, 3)] },
      queue: [ENEMY],
    });

  it('Provocada, mira no provocador e usa só Técnica de dano', () => {
    const skills = [
      { skillId: 2, currentPp: 30 },
      { skillId: 1, currentPp: 35 },
    ];
    const calm = chooseEnemyVez(
      twoPlayers(wild(30, { skills })),
      guardianCatalog,
      always(0),
      ENEMY,
    );
    expect(calm.action).toEqual({ type: 'skill', slot: 1 });

    const provoked = wild(30, {
      skills,
      provokedTurns: 2,
      provokedBy: { side: 'player', position: 1, teamIndex: 1 },
    });
    const vez = chooseEnemyVez(
      twoPlayers(provoked),
      guardianCatalog,
      always(0),
      ENEMY,
    );
    expect(vez.action).toEqual({ type: 'skill', slot: 2, target: at(2, 4) });
  });

  it('não provoca quem já está Provocado', () => {
    const provoker = wild(30, {
      skills: [{ skillId: PROVOKE.id, currentPp: 15 }],
    });
    const state = makeBoardState(
      [
        fighter(10, {
          provokedTurns: 1,
          provokedBy: { side: 'enemy', position: 0, teamIndex: 0 },
        }),
      ],
      [provoker],
      { cells: { player: [at(1, 4)], enemy: [at(1, 3)] }, queue: [ENEMY] },
    );
    const vez = chooseEnemyVez(state, guardianCatalog, always(0.5), ENEMY);
    expect(vez.action.type).toBe('wait');
  });

  it('guarda o aliado ao lado mais ferido, e sem aliado mais ferido não usa', () => {
    const guard = wild(30, { skills: [{ skillId: GUARD.id, currentPp: 10 }] });
    const state = makeBoardState(
      [fighter(10)],
      [guard, wild(5, { currentHp: 100 }), wild(5, { currentHp: 50 })],
      {
        slots: { player: 1, enemy: 3 },
        cells: { enemy: [at(1, 0), at(0, 1), at(1, 1)] },
        queue: [ENEMY],
      },
    );
    const vez = chooseEnemyVez(state, guardianCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'skill', slot: 1, target: at(1, 1) });

    state.enemy.team[0]!.currentHp = 40;
    const idle = chooseEnemyVez(state, guardianCatalog, always(0.5), ENEMY);
    expect(idle.action.type).toBe('wait');
  });
});

describe('a Atração da IA (creature-roles/05)', () => {
  const PULL = makeSkill({
    id: 158,
    category: 'support',
    power: 0,
    accuracy: 90,
    range: 4,
    effects: [makeEffect({ effectSlug: 'pull', value: 2, percent: 10 })],
  });
  const pullCatalog = boardCatalog([PULL]);
  const puller = (skills: number[]) =>
    wild(30, { skills: skills.map((skillId) => ({ skillId, currentPp: 10 })) });

  it('puxa quando nenhuma Técnica de dano alcança o inimigo mais perto', () => {
    const state = makeBoardState([fighter(10)], [puller([1, PULL.id])], {
      cells: { enemy: [at(1, 0)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, pullCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'skill', slot: 2, target: at(1, 4) });
  });

  it('com um golpe de dano que alcança, não puxa', () => {
    const state = makeBoardState([fighter(10)], [puller([PULL.id, 1])], {
      cells: { enemy: [at(1, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, pullCatalog, always(0.5), ENEMY);
    expect(vez.action).toMatchObject({ type: 'skill', slot: 2 });
  });

  it('não puxa um vizinho', () => {
    const state = makeBoardState([fighter(10)], [puller([PULL.id])], {
      cells: { enemy: [at(1, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, pullCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });
});

describe('a área em volta na IA (creature-roles/06)', () => {
  const SPIN = makeSkill({ id: 90, areaShape: 'around', range: 1 });
  const TEA = makeSkill({
    id: 159,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    areaShape: 'around',
    range: 1,
    effects: [makeEffect({ effectSlug: 'heal', percent: 25 })],
  });
  const CHEER = makeSkill({
    id: 127,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    areaShape: 'around',
    range: 2,
    effects: [
      makeEffect({
        effectSlug: 'modify_stat',
        targetSlug: 'ally',
        statSlug: 'atk',
        stages: 2,
      }),
    ],
  });
  const aroundCatalog = boardCatalog([SPIN, TEA, CHEER]);
  const knows = (skillId: number, overrides = {}) =>
    wild(30, { skills: [{ skillId, currentPp: 10 }], ...overrides });
  const pair = (first: ReturnType<typeof wild>, second = wild(5)) =>
    makeBoardState([fighter(10)], [first, second], {
      slots: { player: 1, enemy: 2 },
      cells: { enemy: [at(1, 0), at(2, 0)] },
      queue: [ENEMY],
    });

  it('usa a Técnica em volta no Inimigo com um inimigo na área', () => {
    const state = makeBoardState([fighter(10)], [knows(SPIN.id)], {
      cells: { enemy: [at(1, 3)] },
      queue: [ENEMY],
    });
    const vez = chooseEnemyVez(state, aroundCatalog, always(0.5), ENEMY);
    expect(vez.action).toMatchObject({ type: 'skill', slot: 1 });
  });

  it('usa a cura em volta só com alguém ferido na área', () => {
    const hurt = pair(knows(TEA.id), wild(5, { currentHp: 50 }));
    expect(
      chooseEnemyVez(hurt, aroundCatalog, always(0.5), ENEMY).action,
    ).toMatchObject({ type: 'skill', slot: 1 });

    const healthy = pair(knows(TEA.id));
    expect(
      chooseEnemyVez(healthy, aroundCatalog, always(0.5), ENEMY).action,
    ).toEqual({ type: 'wait' });
  });

  it('usa o buff em volta só com um aliado na área', () => {
    const together = pair(knows(CHEER.id));
    expect(
      chooseEnemyVez(together, aroundCatalog, always(0.5), ENEMY).action,
    ).toMatchObject({ type: 'skill', slot: 1 });

    const alone = makeBoardState([fighter(10)], [knows(CHEER.id)], {
      cells: { enemy: [at(1, 0)] },
      queue: [ENEMY],
    });
    expect(
      chooseEnemyVez(alone, aroundCatalog, always(0.5), ENEMY).action,
    ).toEqual({ type: 'wait' });
  });
});

describe('o Escudo na IA (creature-roles/07)', () => {
  const ROCK = makeSkill({
    id: 160,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    range: 2,
    effects: [makeEffect({ effectSlug: 'shield', percent: 25 })],
  });
  const shieldCatalog = boardCatalog([ROCK]);
  const knows = (overrides = {}) =>
    wild(30, { skills: [{ skillId: ROCK.id, currentPp: 10 }], ...overrides });
  const pair = (
    first: ReturnType<typeof wild>,
    second: ReturnType<typeof wild>,
  ) =>
    makeBoardState([fighter(10)], [first, second], {
      slots: { player: 1, enemy: 2 },
      cells: { enemy: [at(1, 0), at(2, 0)] },
      queue: [ENEMY],
    });

  it('põe o escudo no aliado com espaço e de menor HP com escudo', () => {
    const state = pair(knows(), wild(5, { currentHp: 10 }));
    const vez = chooseEnemyVez(state, shieldCatalog, always(0.5), ENEMY);
    expect(vez.action).toMatchObject({
      type: 'skill',
      slot: 1,
      target: at(2, 0),
    });
  });

  it('não usa o escudo com todos no teto', () => {
    const full = (creature: ReturnType<typeof wild>) => {
      creature.shieldHp = Math.floor(creature.stats.hp / 2);
      return creature;
    };
    const state = pair(full(knows()), full(wild(5)));
    const vez = chooseEnemyVez(state, shieldCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });
});

describe('a Vez a mais na IA (creature-roles/08)', () => {
  const BIS = makeSkill({
    id: 163,
    category: 'support',
    power: 0,
    accuracy: 0,
    targetSlug: 'ally',
    range: 2,
    cooldown: 5,
    effects: [makeEffect({ effectSlug: 'extra_vez' })],
  });
  const bisCatalog = boardCatalog([BIS]);
  const galafly = () =>
    wild(30, { skills: [{ skillId: BIS.id, currentPp: 5 }] });
  const strong = (
    atk: number,
    skills = [{ skillId: SCRATCH.id, currentPp: 35 }],
  ) =>
    wild(5, {
      stats: { hp: 200, atk, def: 9, sp_atk: 11, sp_def: 9, spd: 5 },
      skills,
    });
  const trio = (first: Combatant, second: Combatant) =>
    makeBoardState([fighter(10)], [galafly(), first, second], {
      slots: { player: 1, enemy: 3 },
      cells: { enemy: [at(1, 0), at(0, 0), at(2, 0)] },
      queue: [ENEMY],
    });

  it('dá a vez ao aliado de maior ataque com uma Técnica de dano pronta', () => {
    const state = trio(
      strong(50, [{ skillId: GROWL.id, currentPp: 30 }]),
      strong(30),
    );
    const vez = chooseEnemyVez(state, bisCatalog, always(0.5), ENEMY);
    expect(vez.action).toMatchObject({
      type: 'skill',
      slot: 1,
      target: at(2, 0),
    });
  });

  it('não usa sem aliado com Técnica de dano pronta', () => {
    const growl = [{ skillId: GROWL.id, currentPp: 30 }];
    const state = trio(strong(50, growl), strong(30, growl));
    const vez = chooseEnemyVez(state, bisCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });

  it('não usa na vez a mais', () => {
    const state = trio(strong(50), strong(30));
    state.queue[0]!.extra = true;
    const vez = chooseEnemyVez(state, bisCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });
});

describe('o Obstáculo na IA (creature-roles/09)', () => {
  const WALL = makeSkill({
    id: 164,
    category: 'support',
    power: 0,
    accuracy: 0,
    range: 2,
    groundEffectId: 13,
    groundTurns: 6,
  });
  const wallCatalog = boardCatalog([WALL]);
  wallCatalog.groundEffects.set(13, {
    damagePercent: null,
    healPercent: null,
    statusSlug: null,
    stats: [],
    blocks: true,
  });
  const builder = () =>
    wild(30, { skills: [{ skillId: WALL.id, currentPp: 10 }] });
  const facing = (enemyCell: HexCoord) =>
    makeBoardState([fighter(10)], [builder()], {
      cells: { enemy: [enemyCell] },
      queue: [ENEMY],
    });

  it('põe o obstáculo ao lado do inimigo a 2 ou 3, no lado de quem usa', () => {
    const vez = chooseEnemyVez(
      facing(at(1, 0)),
      wallCatalog,
      always(0.5),
      ENEMY,
    );
    const from = vez.move ?? at(1, 0);
    expect(hexDistance(from, at(1, 4))).toBe(3);
    expect(vez.action).toMatchObject({ type: 'skill', slot: 1 });
    const aim = (vez.action as { target: HexCoord }).target;
    expect(hexDistance(aim, at(1, 4))).toBe(1);
    expect(hexDistance(aim, from)).toBe(2);
  });

  it('não usa com o inimigo longe', () => {
    const far = makeBoardState(
      [fighter(10)],
      [builder()],
      { cells: { player: [at(1, 10)], enemy: [at(1, 0)] }, queue: [ENEMY] },
      { board: makeBoard({ columns: 3, rows: 12 }) },
    );
    const vez = chooseEnemyVez(far, wallCatalog, always(0.5), ENEMY);
    expect(vez.action).toEqual({ type: 'wait' });
  });

  it('não usa com o inimigo ao lado', () => {
    const vez = chooseEnemyVez(
      facing(at(1, 3)),
      wallCatalog,
      always(0.5),
      ENEMY,
    );
    expect(vez.action).toEqual({ type: 'wait' });
  });
});
