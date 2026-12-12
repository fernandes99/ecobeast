import 'dotenv/config';
import { mkdir, writeFile } from 'node:fs/promises';
import { PrismaPg } from '@prisma/adapter-pg';
import { loadBattleCatalog } from '../src/battle/battle-catalog.js';
import { toResponse } from '../src/board-battle/board-battle.mapper.js';
import { noStages } from '../src/domain/battle/stages.js';
import type {
  BattleCatalog,
  BattleEvent,
  Combatant,
  Random,
} from '../src/domain/battle/types.js';
import {
  applyBoardVez,
  startBoardBattle,
} from '../src/domain/board/board-engine.js';
import { makeBoard } from '../src/domain/board/board.js';
import type { BoardState } from '../src/domain/board/types.js';
import type { HexCoord } from '../src/domain/exploration/hex.js';
import { calculateStats } from '../src/domain/rules/stat-calculator.js';
import {
  STAT_SLUGS,
  type StatBlock,
  type TemperamentEffect,
} from '../src/domain/rules/types.js';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { loadCreatureBlueprint } from '../src/player/creature-params.js';
import type { PrismaService } from '../src/prisma/prisma.service.js';

const OUT_DIR = new URL('../../client/tutorial/', import.meta.url);

const PLAYER_LEVEL = 5;
const WILD_LEVEL = 4;
const BOARD = makeBoard({ columns: 8, rows: 8 });

const GLIMSHELL = 33;
const HOPLING = 31;
const BUDFLIT = 45;

const LIGHT_TONIC = 4;
const WILD_BERRY = 17;
const BOND_SEED = 1;

/** Sem erro (só Técnicas de precisão 100), sem crítico, sem estado sorteado e a IA sempre igual. */
const NO_LUCK = 0.99;
const SURE_CAPTURE = 0;

const NEUTRAL: TemperamentEffect = {
  increasedStat: 'atk',
  decreasedStat: 'atk',
};
const STRONG_AND_SLOW: TemperamentEffect = {
  increasedStat: 'atk',
  decreasedStat: 'spd',
};
const FAST_AND_WEAK: TemperamentEffect = {
  increasedStat: 'spd',
  decreasedStat: 'atk',
};

const PLAYER_GENES: Partial<StatBlock> = { hp: 31, def: 31, sp_def: 31 };
const DEFAULT_GENE = 15;

interface Fighter {
  speciesId: number;
  level: number;
  skills: string[];
  genes?: Partial<StatBlock>;
  temperament?: TemperamentEffect;
}

type Action =
  | { type: 'skill'; slot: number; target?: HexCoord }
  | { type: 'item'; item_id: number; team_index: number }
  | { type: 'berry' | 'capture'; item_id: number; target: HexCoord }
  | { type: 'wait' };

interface Starter extends Fighter {
  slug: string;
  /** A Técnica de espera (vaga 2) na rodada 2: com alvo, ou em si mesmo. */
  waitSkill: Action;
}

/** O tabuleiro tem as posições 0 (o inicial), 1 (o Glimshell) e 2 (o Hopling), que são também o `team_index`. */
const STARTER = 0;
const GLIM = 1;
const HOP = 2;

const at = (q: number, r: number): HexCoord => ({ q, r });

/** Onde estão os 3 Budflit quando o jogador age pela 1ª vez: a esquerda, o meio e a direita. */
const LEFT_BUDFLIT = at(-1, 3);
const MIDDLE_BUDFLIT = at(1, 4);
const RIGHT_BUDFLIT = at(3, 3);
/** O meio, que fica fraco e é capturado, anda até o Hopling na rodada 4. */
const LAST_BUDFLIT = at(2, 4);

/**
 * A Velocidade decide a fila de cada rodada: os 3 Budflit (13, 12 e 11, e +1 estágio do
 * Vento a Favor na entrada), o inicial (10), o Hopling (9) e o Glimshell (8).
 */
const STARTERS: Starter[] = [
  {
    slug: 'ruvo',
    speciesId: 1,
    level: PLAYER_LEVEL,
    skills: ['arranhao', 'rugido_feroz'],
    temperament: STRONG_AND_SLOW,
    waitSkill: { type: 'skill', slot: 2, target: LEFT_BUDFLIT },
  },
  {
    slug: 'nilu',
    speciesId: 4,
    level: PLAYER_LEVEL,
    skills: ['beliscao', 'couraca'],
    waitSkill: { type: 'skill', slot: 2 },
  },
  {
    slug: 'seedlet',
    speciesId: 7,
    level: PLAYER_LEVEL,
    skills: ['espinho_venenoso', 'olhar_manhoso'],
    temperament: STRONG_AND_SLOW,
    waitSkill: { type: 'skill', slot: 2, target: LEFT_BUDFLIT },
  },
];

const GLIMSHELL_FIGHTER: Fighter = {
  speciesId: GLIMSHELL,
  level: PLAYER_LEVEL,
  skills: ['lampejo', 'beliscao'],
};

const HOPLING_FIGHTER: Fighter = {
  speciesId: HOPLING,
  level: PLAYER_LEVEL,
  skills: ['patada', 'erva_da_bolsa'],
  genes: { spd: 5 },
};

const HERD: Fighter[] = [
  {
    speciesId: BUDFLIT,
    level: WILD_LEVEL,
    skills: ['investida_veloz'],
    genes: { atk: 0, spd: 31 },
    temperament: FAST_AND_WEAK,
  },
  {
    speciesId: BUDFLIT,
    level: WILD_LEVEL,
    skills: ['investida_veloz'],
    genes: { atk: 0, spd: 31 },
  },
  {
    speciesId: BUDFLIT,
    level: WILD_LEVEL,
    skills: ['investida_veloz'],
    genes: { atk: 0, spd: 0 },
  },
];

const BAG = [
  { itemId: LIGHT_TONIC, quantity: 1, used: 0 },
  { itemId: WILD_BERRY, quantity: 1, used: 0 },
  { itemId: BOND_SEED, quantity: 1, used: 0 },
];

interface Vez {
  /** O passo do README da iniciativa, ou "auto" para a vez que o tutorial joga sozinho. */
  step: string;
  position: number;
  move?: HexCoord;
  action: Action;
}

/**
 * As vezes do jogador, na ordem. Antes de cada rodada os Budflit agem sozinhos: na 1ª eles só
 * andam; na 2ª, na 3ª e na 4ª eles atacam (o passo 5 é a da 2ª).
 */
function plan(starter: Starter): Vez[] {
  return [
    {
      step: '1, 2 e 3: rodada 1, o inicial anda e usa a Técnica no Budflit da esquerda',
      position: STARTER,
      move: at(-1, 4),
      action: { type: 'skill', slot: 1, target: LEFT_BUDFLIT },
    },
    {
      step: 'auto: o Hopling anda e usa a Patada no Budflit da direita',
      position: HOP,
      move: at(3, 4),
      action: { type: 'skill', slot: 1, target: RIGHT_BUDFLIT },
    },
    {
      step: '4: o Glimshell usa o Lampejo no Budflit da direita, Muito eficaz, e ele desmaia',
      position: GLIM,
      action: { type: 'skill', slot: 1, target: RIGHT_BUDFLIT },
    },
    {
      step: 'auto: rodada 2, depois do ataque do bando (passo 5), o inicial usa a Técnica de espera',
      position: STARTER,
      action: starter.waitSkill,
    },
    {
      step: 'auto: o Hopling usa a Erva da Bolsa no Glimshell',
      position: HOP,
      action: { type: 'skill', slot: 2, target: at(1, 5) },
    },
    {
      step: 'auto: o Glimshell anda e usa o Lampejo no Budflit do meio, que fica fraco',
      position: GLIM,
      move: at(0, 5),
      action: { type: 'skill', slot: 1, target: MIDDLE_BUDFLIT },
    },
    {
      step: '6 e 7: rodada 3, a Técnica de espera ainda volta; o Tônico cura o inicial',
      position: STARTER,
      action: { type: 'item', item_id: LIGHT_TONIC, team_index: STARTER },
    },
    {
      step: '8: o Hopling passa a vez',
      position: HOP,
      action: { type: 'wait' },
    },
    {
      step: 'auto: o Glimshell anda e usa o Lampejo no Budflit da esquerda, que desmaia (passo 9 depois)',
      position: GLIM,
      move: at(-1, 5),
      action: { type: 'skill', slot: 1, target: LEFT_BUDFLIT },
    },
    {
      step: '10: rodada 4, depois do ataque do último Budflit, o inicial lança a Fruta nele',
      position: STARTER,
      action: { type: 'berry', item_id: WILD_BERRY, target: LAST_BUDFLIT },
    },
    {
      step: '11: o Hopling lança a Semente, e o Budflit é capturado',
      position: HOP,
      action: { type: 'capture', item_id: BOND_SEED, target: LAST_BUDFLIT },
    },
  ];
}

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env['DIRECT_URL'] }),
});
const db = prisma as unknown as PrismaService;

async function combatant(
  fighter: Fighter,
  uid: string | null,
): Promise<Combatant> {
  const blueprint = await loadCreatureBlueprint(
    db,
    fighter.speciesId,
    fighter.level,
  );
  if (!blueprint) throw new Error(`A espécie ${fighter.speciesId} não existe.`);
  const { params } = blueprint;
  const genes = {} as StatBlock;
  const training = {} as StatBlock;
  for (const slug of STAT_SLUGS) {
    genes[slug] =
      fighter.genes?.[slug] ??
      (uid ? PLAYER_GENES[slug] : undefined) ??
      DEFAULT_GENE;
    training[slug] = 0;
  }
  const stats = calculateStats(
    params.species.baseStats,
    genes,
    training,
    fighter.level,
    fighter.temperament ?? NEUTRAL,
  );
  const rows = await prisma.skill.findMany({
    where: { slug: { in: fighter.skills } },
    select: { id: true, slug: true, maxPp: true },
  });
  const skills = fighter.skills.map((slug) => {
    const skill = rows.find((row) => row.slug === slug);
    const learned = params.learnset.some(
      (entry) =>
        entry.skillId === skill?.id &&
        entry.method === 'level_up' &&
        (entry.level ?? Infinity) <= fighter.level,
    );
    if (!skill || !learned) {
      throw new Error(
        `A espécie ${fighter.speciesId} não aprende ${slug} até o nível ${fighter.level}.`,
      );
    }
    return { skillId: skill.id, currentPp: skill.maxPp };
  });
  return {
    creatureUid: uid,
    speciesId: fighter.speciesId,
    elementIds: blueprint.elementIds,
    level: fighter.level,
    traitSlug: blueprint.traitSlugs.get(params.traitIds[0]!)!,
    stats,
    currentHp: stats.hp,
    statusSlug: null,
    sleepTurns: 0,
    confusionTurns: 0,
    isFeared: false,
    trappedTurns: 0,
    soakedTurns: 0,
    invigoratedTurns: 0,
    isDazed: false,
    isProtected: false,
    stages: noStages(),
    skills,
    foughtBy: [],
    xpEarned: 0,
    captured: false,
  };
}

function sortedKeys(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(sortedKeys);
  if (value === null || typeof value !== 'object') return value;
  return Object.fromEntries(
    Object.keys(value)
      .sort()
      .map((key) => [key, sortedKeys((value as Record<string, unknown>)[key])]),
  );
}

function checkEnd(slug: string, state: BoardState, events: BattleEvent[][]) {
  const all = events.flat();
  const captured = all.some(
    (event) => event.type === 'capture_attempted' && event.success,
  );
  const playerFainted = all.some(
    (event) => event.type === 'fainted' && event.side === 'player',
  );
  if (state.phase !== 'ended' || !captured || playerFainted) {
    throw new Error(
      `${slug}: a luta não terminou na captura sem ninguém do jogador desmaiar.`,
    );
  }
}

async function record(
  starter: Starter,
  catalog: BattleCatalog,
): Promise<string> {
  let luck = NO_LUCK;
  const random: Random = () => luck;
  const player = [
    await combatant(starter, 'tutorial-1'),
    await combatant(GLIMSHELL_FIGHTER, 'tutorial-2'),
    await combatant(HOPLING_FIGHTER, 'tutorial-3'),
  ];
  const herd = await Promise.all(HERD.map((wild) => combatant(wild, null)));
  const start = startBoardBattle(player, herd, catalog, random, BAG, {
    slots: { player: 3, enemy: 3 },
    board: BOARD,
    noRewards: true,
  });
  let state = start.state;
  const events = [start.events];
  const turns: { body: Omit<Vez, 'step'>; response: unknown }[] = [];
  for (const { step, ...body } of plan(starter)) {
    luck = body.action.type === 'capture' ? SURE_CAPTURE : NO_LUCK;
    const outcome = applyBoardVez(state, body, catalog, random);
    if ('error' in outcome) {
      throw new Error(`${starter.slug}, passo ${step}: ${outcome.error}`);
    }
    state = outcome.state;
    events.push(outcome.events);
    turns.push({ body, response: toResponse(state, outcome.events, null) });
  }
  checkEnd(starter.slug, state, events);
  return `${JSON.stringify(
    sortedKeys({
      starter_species_id: starter.speciesId,
      start: toResponse(start.state, start.events, null),
      turns,
    }),
    null,
    2,
  )}\n`;
}

try {
  const catalog = { ...(await loadBattleCatalog(db)), weather: null };
  await mkdir(OUT_DIR, { recursive: true });
  for (const starter of STARTERS) {
    const file = new URL(`battle_${starter.slug}.json`, OUT_DIR);
    await writeFile(file, await record(starter, catalog));
    console.log(`client/tutorial/battle_${starter.slug}.json gravado.`);
  }
} finally {
  await prisma.$disconnect();
}
