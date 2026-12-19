import { resolveSkill } from '../battle/actions.js';
import {
  captureChance,
  NOT_CAPTURABLE,
  TAMER_CREATURE,
  WILD_ONLY_BERRY,
} from '../battle/capture.js';
import { EMERGENCY_SKILL, hasPp } from '../battle/emergency.js';
import {
  CHOOSE_TARGET,
  FLEE_FAIL_CHANCE,
  inFieldRefusal,
  itemEffect,
  newSide,
  ownedItem,
  resultWithoutEnemies,
  skillRefusal,
  spendItem,
  switchRefusal,
  type BattleRefusal,
} from '../battle/engine.js';
import { recordEntry, settleCoins } from '../battle/experience.js';
import {
  combatantAt,
  hasCreatureStanding,
  isStanding,
  occupiedSpots,
  reserveIndices,
  rollChance,
} from '../battle/field.js';
import { noStages } from '../battle/stages.js';
import {
  applyHeldHeal,
  applyInvigoratedHeal,
  applyStatusDamage,
  canAct,
  clearVolatile,
  countVolatiles,
  faintIfDown,
  rollSleepTurns,
} from '../battle/status.js';
import { applyDefeatTrait, applyEntryTrait } from '../battle/traits.js';
import type {
  BattleBagItem,
  BattleCatalog,
  BattleEvent,
  BattleResult,
  BattleSkill,
  Combatant,
  Opponent,
  Random,
  SideSlug,
  Spot,
} from '../battle/types.js';
import {
  applyBoost,
  boostRefusal,
  CANNOT_FLEE,
  CHOOSE_WILD,
  isBoostItem,
  NOT_ON_BOARD,
  WILD_ONLY,
} from '../items/battle-items.js';
import { equipHeldEffects } from '../items/held-effects.js';
import { CANNOT_USE, NO_ITEM, STILL_STANDING } from '../items/use-item.js';
import { type HexCoord, hexDistance, hexKey } from '../exploration/hex.js';
import {
  ALLY_TARGET,
  ANY_TARGET,
  AROUND_AREA,
  areaOf,
  CELL_NOT_FREE,
  isDash,
  isRevive,
  isTeleport,
  REVIVE_EFFECT,
  NO_ENEMY_THERE,
} from './areas.js';
import { chooseEnemyVez } from './board-ai.js';
import { linkedRefusal, startVezLinks, struckSpot } from './guardian.js';
import { displace, displacementOf } from './displacement.js';
import { extraVezRefusal, grantExtraVez, isExtraVez } from './extra-vez.js';
import { obstacleRefusal } from './obstacle.js';
import {
  cellOf,
  entryCellsFor,
  hasCell,
  isBlocked,
  isFree,
  makeBoard,
  MOVE_RANGE,
  reachable,
  sameCell,
  spotAt,
  standingAt,
  standingOnBoard,
  startCell,
} from './board.js';
import { isReady, NOT_READY, startCooldown } from './cooldown.js';
import { ageMarks, applyMarks, leaveTrail, placeMarks } from './marks.js';
import { roundQueue } from './queue.js';
import type {
  BoardAction,
  BoardContext,
  BoardEntry,
  Board,
  BoardInput,
  BoardState,
  BoardVez,
  GroundMark,
} from './types.js';

export const NOT_YOUR_VEZ = 'Não é a vez desse Ecobeast.';
export const CANNOT_REACH = 'Não dá para chegar lá.';
export const FLEE_NO_MOVE = 'Fugir não combina com andar.';
export const DAZED_NO_MOVE = 'Atordoado: não dá para andar nesta vez.';
export const TRAPPED_NO_MOVE = 'Preso: não dá para andar nesta vez.';
export const ENTRY_NOT_FREE = 'Esse hexágono não está livre para entrar.';
export const CHOOSE_DESTINATION = 'Escolha para onde.';
export const DESTINATION_NOT_FREE = CELL_NOT_FREE;
export const DAZED_NO_DASH = 'Atordoado: não dá para avançar nesta vez.';
export const TRAPPED_NO_DASH = 'Preso: não dá para avançar nesta vez.';
export const NO_DESTINATION = 'Essa Técnica não escolhe destino.';
export const NOBODY_DOWN = 'Ninguém caiu.';
export const CHOOSE_REVIVED = 'Escolha quem volta.';
export const NOT_IN_TEAM = 'Esse Ecobeast não está na sua equipe.';
export const REVIVE_STANDING = STILL_STANDING;
const CHOOSE_NEXT = 'Escolha o próximo Ecobeast.';
const NOBODY_WAITING = 'Ninguém está esperando para entrar.';

type SkillAction = Extract<BoardAction, { type: 'skill' | 'emergency' }>;

export interface BoardOutcome {
  state: BoardState;
  events: BattleEvent[];
}

export interface BoardOptions {
  godMode?: boolean;
  coins?: number;
  slots?: { player: number; enemy: number };
  partyFree?: number;
  canFlee?: boolean;
  opponent?: Opponent;
  board?: Board;
  freeSkills?: boolean;
  idleEnemies?: boolean;
  noRewards?: boolean;
  /** As marcas que já começam no chão, as da regra da casa da Arena. */
  marks?: GroundMark[];
  /** O XP e as moedas ganhas multiplicados pelos efeitos do Domador (new-items/06). */
  tamerBoosts?: { xp: number; coins: number };
}

export function startBoardBattle(
  player: Combatant[],
  enemy: Combatant[],
  catalog: BattleCatalog,
  random: Random,
  bag: BattleBagItem[] = [],
  {
    godMode = false,
    coins = 0,
    slots = { player: 1, enemy: 1 },
    partyFree = 0,
    canFlee = true,
    opponent = 'wild',
    board = makeBoard(),
    freeSkills = false,
    idleEnemies = false,
    noRewards = false,
    marks = [],
    tamerBoosts,
  }: BoardOptions = {},
): BoardOutcome {
  for (const combatant of [...player, ...enemy]) {
    equipHeldEffects(combatant, catalog);
  }
  const playerSide = newSide(player, slots.player);
  const enemySide = newSide(enemy, slots.enemy);
  const state: BoardState = {
    phase: 'choose_action',
    result: null,
    turn: 0,
    canFlee: canFlee && opponent !== 'tamer',
    opponent,
    player: playerSide,
    enemy: enemySide,
    pendingPositions: [],
    bag: structuredClone(bag),
    godMode,
    coins,
    coinsChange: 0,
    rawEnemyXp: 0,
    partyFree,
    board,
    cells: { player: [], enemy: [] },
    marks: structuredClone(marks),
    round: 0,
    queue: [],
    entryCells: [],
    freeSkills,
    idleEnemies,
    noRewards,
    ...(tamerBoosts && { tamerBoosts }),
  };
  const context: BoardContext = {
    state,
    catalog,
    random,
    events: [{ type: 'battle_started' }],
  };
  for (const side of ['player', 'enemy'] as SideSlug[]) {
    const count = state[side].activeIndices.length;
    state.cells[side] = state[side].activeIndices.map(() => null);
    for (const spot of occupiedSpots(state, side)) {
      enterBoard(
        context,
        spot,
        startCell(side, spot.position, count, state.board),
      );
    }
  }
  advance(context);
  return { state: context.state, events: context.events };
}

export function applyBoardVez(
  state: BoardState,
  input: BoardInput,
  catalog: BattleCatalog,
  random: Random,
): BoardOutcome | BattleRefusal {
  const error = refusalFor(state, input, catalog);
  if (error) return { error };

  const context: BoardContext = {
    state: structuredClone(state),
    catalog,
    random,
    events: [],
  };
  if ('entries' in input) {
    sendEntries(context, input.entries);
  } else {
    playVez(context, { side: 'player', position: input.position }, input);
  }
  advance(context);
  return { state: context.state, events: context.events };
}

function refusalFor(
  state: BoardState,
  input: BoardInput,
  catalog: BattleCatalog,
): string | null {
  if (state.phase === 'ended') return 'A batalha já terminou.';
  if ('entries' in input) {
    return state.phase === 'choose_next'
      ? entriesRefusal(state, input.entries)
      : NOBODY_WAITING;
  }
  if (state.phase === 'choose_next') return CHOOSE_NEXT;

  const head = state.queue[0];
  if (!head || head.side !== 'player' || head.position !== input.position) {
    return NOT_YOUR_VEZ;
  }
  const spot: Spot = { side: 'player', position: input.position };
  let from = cellOf(state, spot)!;
  if (input.move) {
    if (input.action.type === 'flee') return FLEE_NO_MOVE;
    if (!sameCell(input.move, from)) {
      if (combatantAt(state, spot).isDazed) return DAZED_NO_MOVE;
      if (isTrapped(combatantAt(state, spot))) return TRAPPED_NO_MOVE;
      if (!reachable(state, from, MOVE_RANGE).has(hexKey(input.move))) {
        return CANNOT_REACH;
      }
      from = input.move;
    }
  }
  return actionRefusal(state, spot, from, input.action, catalog);
}

function actionRefusal(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  action: BoardAction,
  catalog: BattleCatalog,
): string | null {
  const creature = combatantAt(state, spot);
  switch (action.type) {
    case 'skill': {
      const refusal = skillRefusal(creature, action.slot, catalog);
      if (refusal) return refusal;
      const learned = creature.skills[action.slot - 1]!;
      if (!isReady(learned, state.round)) return NOT_READY;
      const skill = catalog.skills.get(learned.skillId)!;
      if (isRevive(skill)) {
        return (
          linkedRefusal(state, spot, from, skill, undefined) ??
          reviveRefusal(state, spot, action.team_index)
        );
      }
      return (
        dashRefusal(creature, skill) ??
        areaRefusal(state, spot, from, skill, action.target) ??
        destinationRefusal(state, spot, from, skill, action) ??
        extraVezRefusal(
          state,
          spot,
          from,
          skill,
          action.target ?? defaultAim(state, skill, from),
        ) ??
        obstacleRefusal(
          state,
          spot,
          from,
          skill,
          action.target ?? defaultAim(state, skill, from),
          catalog,
        ) ??
        linkedRefusal(
          state,
          spot,
          from,
          skill,
          action.target ?? defaultAim(state, skill, from),
        )
      );
    }
    case 'emergency':
      return hasPp(creature)
        ? 'Ainda há Técnicas com PP.'
        : (areaRefusal(state, spot, from, EMERGENCY_SKILL, action.target) ??
            linkedRefusal(
              state,
              spot,
              from,
              EMERGENCY_SKILL,
              action.target ?? defaultAim(state, EMERGENCY_SKILL, from),
            ));
    case 'item':
      return itemRefusal(state, action, catalog);
    case 'switch':
      return (
        switchRefusal(state, action.team_index) ??
        inFieldRefusal(state, action.team_index) ??
        (isTrapped(creature) ? 'Não dá para trocar agora.' : null)
      );
    case 'capture':
      return captureRefusal(state, action, catalog);
    case 'berry':
      return berryRefusal(state, action, catalog);
    case 'flee': {
      const trapped = standingOnBoard(state, 'player').some((other) =>
        isTrapped(combatantAt(state, other)),
      );
      return state.canFlee && !trapped ? null : 'Não dá para fugir agora.';
    }
    case 'wait':
      return null;
  }
}

function areaRefusal(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
  target: HexCoord | undefined,
): string | null {
  if (skill.targetSlug === 'self') return null;
  const aim = target ?? defaultAim(state, skill, from);
  if (!aim) return CHOOSE_TARGET;
  const area = areaOf(state, spot, from, skill, aim);
  return 'error' in area ? area.error : null;
}

export function reviveRefusal(
  state: BoardState,
  spot: Spot,
  teamIndex: number | undefined,
): string | null {
  const team = state[spot.side].team;
  if (!team.some(isRevivable)) return NOBODY_DOWN;
  if (teamIndex === undefined) return CHOOSE_REVIVED;
  const creature = team[teamIndex];
  if (!creature || creature.captured) return NOT_IN_TEAM;
  return isRevivable(creature) ? null : REVIVE_STANDING;
}

function isRevivable(creature: Combatant): boolean {
  return creature.currentHp === 0 && !creature.captured;
}

function dashRefusal(creature: Combatant, skill: BattleSkill): string | null {
  if (!isDash(skill)) return null;
  if (creature.isDazed) return DAZED_NO_DASH;
  return isTrapped(creature) ? TRAPPED_NO_DASH : null;
}

/** A área em volta (creature-roles/06) não depende da mira: vale a casa de quem usa. */
function defaultAim(
  state: BoardState,
  skill: BattleSkill,
  from: HexCoord,
): HexCoord | undefined {
  if (skill.areaShape === AROUND_AREA) return from;
  return skill.targetSlug === ALLY_TARGET ||
    skill.targetSlug === ANY_TARGET ||
    isDash(skill)
    ? undefined
    : onlyEnemyCell(state);
}

function destinationRefusal(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  skill: BattleSkill,
  action: Extract<BoardAction, { type: 'skill' }>,
): string | null {
  if (!isTeleport(skill)) return action.destination ? NO_DESTINATION : null;
  if (!action.destination) return CHOOSE_DESTINATION;
  return sameCell(action.destination, action.target!) ||
    !freeAfterMove(state, spot, from, action.destination)
    ? DESTINATION_NOT_FREE
    : null;
}

/** Livre depois do passo desta vez: o hexágono de onde o autor saiu conta como livre. */
function freeAfterMove(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  cell: HexCoord,
): boolean {
  if (!hasCell(state, cell) || sameCell(cell, from) || isBlocked(state, cell))
    return false;
  const occupant = spotAt(state, cell);
  return (
    occupant === null ||
    (occupant.side === spot.side && occupant.position === spot.position)
  );
}

function onlyEnemyCell(state: BoardState): HexCoord | undefined {
  const enemies = standingOnBoard(state, 'enemy');
  return enemies.length === 1 ? cellOf(state, enemies[0]!)! : undefined;
}

function captureRefusal(
  state: BoardState,
  action: Extract<BoardAction, { type: 'capture' }>,
  catalog: BattleCatalog,
): string | null {
  if (state.opponent === 'tamer') return TAMER_CREATURE;
  const item = ownedItem(state, action.item_id, catalog);
  if (!item) return NO_ITEM;
  if (item.captureBonus === null) return CANNOT_USE;
  const foe = spotAt(state, action.target);
  if (!foe || foe.side !== 'enemy' || !standingAt(state, foe)) {
    return NO_ENEMY_THERE;
  }
  const rate = catalog.captureRates.get(combatantAt(state, foe).speciesId);
  return rate ? null : NOT_CAPTURABLE;
}

export const BETTER_BERRY_EATEN =
  'Esse Ecobeast já comeu uma fruta igual ou melhor.';

function berryRefusal(
  state: BoardState,
  action: Extract<BoardAction, { type: 'berry' }>,
  catalog: BattleCatalog,
): string | null {
  if (state.opponent === 'tamer') return WILD_ONLY_BERRY;
  const item = ownedItem(state, action.item_id, catalog);
  if (!item) return NO_ITEM;
  if (!item.captureBoost) return CANNOT_USE;
  const foe = spotAt(state, action.target);
  if (!foe || foe.side !== 'enemy' || !standingAt(state, foe)) {
    return NO_ENEMY_THERE;
  }
  const enemy = combatantAt(state, foe);
  if (!catalog.captureRates.get(enemy.speciesId)) return NOT_CAPTURABLE;
  return berryBoostOf(enemy, catalog) >= item.captureBoost
    ? BETTER_BERRY_EATEN
    : null;
}

function berryBoostOf(creature: Combatant, catalog: BattleCatalog): number {
  if (creature.berryItemId === undefined) return 1;
  return catalog.items.get(creature.berryItemId)?.captureBoost ?? 1;
}

function entriesRefusal(
  state: BoardState,
  entries: BoardEntry[],
): string | null {
  const sorted = [...entries].sort((a, b) => a.position - b.position);
  if (
    sorted.map((entry) => entry.position).join() !==
    state.pendingPositions.join()
  ) {
    return CHOOSE_NEXT;
  }
  const teamIndices = new Set<number>();
  const cells = new Set<string>();
  for (const entry of sorted) {
    const refusal =
      switchRefusal(state, entry.team_index) ??
      inFieldRefusal(state, entry.team_index);
    if (refusal) return refusal;
    if (teamIndices.has(entry.team_index))
      return 'Esse Ecobeast já vai entrar.';
    teamIndices.add(entry.team_index);
    const key = hexKey(entry.cell);
    const allowed = state.entryCells.some((cell) => sameCell(cell, entry.cell));
    if (!allowed || cells.has(key)) return ENTRY_NOT_FREE;
    cells.add(key);
  }
  return null;
}

function advance(context: BoardContext): void {
  const { state, catalog, random } = context;
  while (state.phase === 'choose_action') {
    dropStale(state);
    if (state.queue.length === 0) {
      startRound(context);
      if (state.queue.length === 0) return;
      continue;
    }
    const head = state.queue[0]!;
    const spot: Spot = { side: head.side, position: head.position };
    combatantAt(state, spot).isProtected = false;
    context.events.push({ type: 'vez_started', ...spot });
    startVezLinks(context, spot);
    if (head.side === 'player') return;
    const calm = combatantAt(state, spot);
    if ((calm.calmTurns ?? 0) > 0) {
      calm.calmTurns! -= 1;
      context.events.push({ type: 'calmed_wait', ...spot });
      endVez(context, spot);
      continue;
    }
    playVez(
      context,
      spot,
      state.idleEnemies
        ? { position: spot.position, action: { type: 'wait' } }
        : chooseEnemyVez(state, catalog, random, spot),
    );
  }
}

function dropStale(state: BoardState): void {
  while (state.queue.length > 0) {
    const head = state.queue[0]!;
    const stillThere =
      state[head.side].activeIndices[head.position] === head.teamIndex &&
      standingAt(state, head);
    if (stillThere) return;
    state.queue.shift();
  }
}

function startRound(context: BoardContext): void {
  const { state, random, events } = context;
  state.round += 1;
  state.turn = state.round;
  state.queue = roundQueue(state, random);
  events.push({
    type: 'round_started',
    round: state.round,
    queue: state.queue.map(({ side, position }) => ({ side, position })),
  });
  ageMarks(context, true);
}

/**
 * Andar e depois agir. Quem dorme, está congelado, paralisado ou com medo
 * perde a vez inteira; item, troca, Semente e fuga sem andar são do Domador e
 * não passam por isso, como na luta de hoje.
 */
function playVez(context: BoardContext, spot: Spot, vez: BoardVez): void {
  const { state, events } = context;
  const { action } = vez;
  const usesBody =
    vez.move !== undefined ||
    action.type === 'skill' ||
    action.type === 'emergency' ||
    action.type === 'wait';
  if (usesBody && !canAct(context, spot)) {
    faintIfDown(context, spot);
    endVez(context, spot);
    return;
  }

  const from = cellOf(state, spot)!;
  const walker = combatantAt(state, spot);
  const canWalk = !walker.isDazed && !isTrapped(walker);
  if (vez.move && canWalk && !sameCell(vez.move, from)) {
    const path = reachable(state, from, MOVE_RANGE).get(hexKey(vez.move))!;
    state.cells[spot.side][spot.position] = vez.move;
    events.push({ type: 'moved', ...spot, path });
    leaveTrail(context, spot, from, path);
  }

  switch (action.type) {
    case 'skill':
    case 'emergency':
      useSkill(context, spot, action);
      break;
    case 'item':
      useItem(context, spot, action);
      break;
    case 'switch':
      state[spot.side].activeIndices[spot.position] = action.team_index;
      enterBoard(context, spot, cellOf(state, spot)!);
      break;
    case 'capture':
      tryCapture(context, action);
      break;
    case 'berry':
      throwBerry(context, spot, action);
      break;
    case 'flee':
      if (!rollChance(FLEE_FAIL_CHANCE, context.random)) {
        endBattle(context, 'fled');
        return;
      }
      events.push({ type: 'flee_failed' });
      break;
    case 'wait':
      events.push({ type: 'waited', ...spot });
      break;
  }
  endVez(context, spot);
}

function useSkill(
  context: BoardContext,
  spot: Spot,
  action: SkillAction,
): void {
  const { state, catalog, events } = context;
  const author = combatantAt(state, spot);
  const learned =
    action.type === 'skill' ? author.skills[action.slot - 1]! : null;
  const skill = learned
    ? catalog.skills.get(learned.skillId)!
    : EMERGENCY_SKILL;
  if (learned && isRevive(skill)) {
    reviveSkill(context, spot, learned, skill, action);
    return;
  }
  const here = cellOf(state, spot)!;
  const aim = action.target ?? defaultAim(state, skill, here);
  const area = areaOf(state, spot, here, skill, aim);
  const destination =
    action.type === 'skill' && isTeleport(skill) ? action.destination : null;
  const lost =
    destination !== null &&
    (!destination ||
      sameCell(destination, aim!) ||
      !freeAfterMove(state, spot, here, destination));
  const stuck = isDash(skill) && dashRefusal(author, skill) !== null;
  if ('error' in area || lost || stuck) {
    // Só a IA chega aqui, e só se o tabuleiro mudou: ela espera.
    events.push({ type: 'waited', ...spot });
    return;
  }

  if (learned && !(state.freeSkills && spot.side === 'player')) {
    learned.currentPp -= 1;
    startCooldown(learned, state.round, skill.cooldown);
  }
  events.push({
    type: 'skill_used',
    ...spot,
    skill_id: learned ? skill.id : null,
    cells: destination ? [...area.cells, destination] : area.cells,
  });
  if (destination) {
    teleport(context, spot, area.foes[0]!, destination);
    return;
  }
  if (area.trail) {
    state.cells[spot.side][spot.position] = area.cells.at(-1)!;
    events.push({
      type: 'dashed',
      ...spot,
      from: here,
      to: area.cells.at(-1)!,
      path: area.cells,
    });
  }
  let defeated = false;
  const displacement = displacementOf(skill);
  if (skill.targetSlug === 'self') {
    resolveSkill(context, spot, skill, null);
  } else {
    for (const foe of area.foes) {
      if (!standingAt(state, foe) || !isStanding(author)) continue;
      const struck = struckSpot(context, spot, skill, foe);
      const landed = resolveSkill(context, spot, skill, struck);
      if (
        struck.side !== spot.side &&
        combatantAt(state, struck).currentHp === 0
      ) {
        defeated = true;
      }
      faintIfDown(context, struck);
      if (landed && isExtraVez(skill)) grantExtraVez(context, struck);
      if (landed && displacement) {
        const fallen = displace(context, spot, struck, displacement);
        if (fallen.some((down) => down.side !== spot.side)) defeated = true;
      }
    }
  }
  if (skill.groundEffectId !== null && skill.groundTurns !== null) {
    placeMarks(
      context,
      area.trail ?? area.cells,
      skill.groundEffectId,
      skill.groundTurns,
    );
  }
  faintIfDown(context, spot);
  if (defeated && author.currentHp > 0) applyDefeatTrait(context, spot);
}

/** O caído volta com `percent` do HP e entra numa vaga vazia, perto de quem usou; sem vaga ou sem lugar, fica na reserva. */
function reviveSkill(
  context: BoardContext,
  spot: Spot,
  learned: Combatant['skills'][number],
  skill: BattleSkill,
  action: SkillAction,
): void {
  const { state, events } = context;
  const teamIndex = action.type === 'skill' ? action.team_index : undefined;
  if (reviveRefusal(state, spot, teamIndex)) {
    events.push({ type: 'waited', ...spot });
    return;
  }
  if (!(state.freeSkills && spot.side === 'player')) {
    learned.currentPp -= 1;
    startCooldown(learned, state.round, skill.cooldown);
  }
  events.push({ type: 'skill_used', ...spot, skill_id: skill.id, cells: [] });

  const creature = state[spot.side].team[teamIndex!]!;
  const percent =
    skill.effects.find((effect) => effect.effectSlug === REVIVE_EFFECT)
      ?.percent ?? 0;
  creature.currentHp = Math.max(
    1,
    Math.floor((creature.stats.hp * percent) / 100),
  );
  creature.statusSlug = null;
  creature.sleepTurns = 0;
  clearVolatile(creature);

  const position = state[spot.side].activeIndices.indexOf(null);
  const cell = position === -1 ? null : nearestFreeCell(state, spot);
  events.push({
    type: 'revived',
    ...spot,
    team_index: teamIndex!,
    species_id: creature.speciesId,
    hp: creature.currentHp,
    max_hp: creature.stats.hp,
    entered: cell !== null,
  });
  if (cell === null) return;
  state[spot.side].activeIndices[position] = teamIndex!;
  enterBoard(context, { side: spot.side, position }, cell);
}

/** O hexágono livre mais perto de quem está em `spot`; no empate, o primeiro do tabuleiro. */
function nearestFreeCell(state: BoardState, spot: Spot): HexCoord | null {
  const here = cellOf(state, spot)!;
  let best: HexCoord | null = null;
  for (const cell of state.board.cells) {
    if (!isFree(state, cell)) continue;
    if (best === null || hexDistance(cell, here) < hexDistance(best, here)) {
      best = cell;
    }
  }
  return best;
}

/** O Protegido do outro lado fica onde está; de resto, o alvo muda de hexágono e nada mais. */
function teleport(
  context: BoardContext,
  spot: Spot,
  mover: Spot,
  to: HexCoord,
): void {
  const { state, events } = context;
  const target = combatantAt(state, mover);
  if (mover.side !== spot.side && target.isProtected) {
    events.push({ type: 'blocked', ...mover });
    return;
  }
  if (mover.side !== spot.side && target.held?.immovable) {
    events.push({ type: 'held_firm', ...mover, item_id: target.heldItemId! });
    return;
  }
  const from = cellOf(state, mover)!;
  state.cells[mover.side][mover.position] = to;
  events.push({ type: 'teleported', ...mover, from, to });
}

type ItemAction = Extract<BoardAction, { type: 'item' }>;

/** As recusas dos itens da luta, também os da new-items/01 (Pós, Fumaça e Apito). */
function itemRefusal(
  state: BoardState,
  action: ItemAction,
  catalog: BattleCatalog,
): string | null {
  const item = ownedItem(state, action.item_id, catalog);
  if (!item) return NO_ITEM;
  if (item.sureFlee) {
    return state.opponent === 'wild' && state.canFlee ? null : CANNOT_FLEE;
  }
  if (item.calmTurns) {
    if (state.opponent !== 'wild') return WILD_ONLY;
    const foe = action.target && spotAt(state, action.target);
    return foe && foe.side === 'enemy' ? null : CHOOSE_WILD;
  }
  if (isBoostItem(item)) {
    const creature = state.player.team[action.team_index];
    if (!creature) return CANNOT_USE;
    if (!state.player.activeIndices.includes(action.team_index)) {
      return NOT_ON_BOARD;
    }
    if (creature.currentHp === 0) return NOT_ON_BOARD;
    return boostRefusal(item, creature, action.item_id);
  }
  const effect = itemEffect(state, action, catalog);
  return 'error' in effect ? effect.error : null;
}

function useItem(context: BoardContext, spot: Spot, action: ItemAction): void {
  const { state, catalog, events } = context;
  const item = catalog.items.get(action.item_id)!;
  const target = state.player.team[action.team_index]!;
  const used = {
    type: 'item_used' as const,
    side: 'player' as const,
    position: spot.position,
    item_id: action.item_id,
    team_index: action.team_index,
    healed: 0,
    hp: target.currentHp,
    cured_status: null,
  };
  if (item.sureFlee) {
    spendItem(state, action.item_id);
    events.push({ ...used, fled: true });
    endBattle(context, 'fled');
    return;
  }
  if (item.calmTurns) {
    const foe = spotAt(state, action.target!)!;
    combatantAt(state, foe).calmTurns = item.calmTurns;
    spendItem(state, action.item_id);
    events.push({ ...used, calmed: foe });
    return;
  }
  if (isBoostItem(item)) {
    const percent = applyBoost(item, target, action.item_id);
    spendItem(state, action.item_id);
    events.push({
      ...used,
      stat_boost: { stat: item.battleStatSlug!, percent },
    });
    return;
  }
  const effect = itemEffect(state, action, catalog);
  if ('error' in effect) return;
  const curedStatus = effect.curesStatus ? target.statusSlug : null;
  target.currentHp += effect.healed;
  if (effect.curesStatus) {
    target.statusSlug = null;
    target.sleepTurns = 0;
  }
  if (effect.ppRestored) {
    target.skills[action.skill_slot! - 1]!.currentPp += effect.ppRestored;
  }
  spendItem(state, action.item_id);
  events.push({
    ...used,
    healed: effect.healed,
    hp: target.currentHp,
    cured_status: curedStatus,
    ...(effect.revived && { revived: true }),
    ...(effect.ppRestored && {
      pp_restored: {
        slot: action.skill_slot!,
        pp: target.skills[action.skill_slot! - 1]!.currentPp,
      },
    }),
  });
}

function tryCapture(
  context: BoardContext,
  action: Extract<BoardAction, { type: 'capture' }>,
): void {
  const { state, catalog, random, events } = context;
  const foe = spotAt(state, action.target)!;
  const enemy = combatantAt(state, foe);
  const chance = captureChance({
    currentHp: enemy.currentHp,
    maxHp: enemy.stats.hp,
    captureRate: catalog.captureRates.get(enemy.speciesId)!,
    captureBonus: catalog.items.get(action.item_id)!.captureBonus!,
    statusSlug: enemy.statusSlug,
    berryBoost: berryBoostOf(enemy, catalog),
  });
  spendItem(state, action.item_id);
  const success = rollChance(chance, random);
  let capturedTo: 'party' | 'storage' | null = null;
  if (success) {
    enemy.captured = true;
    capturedTo = state.partyFree > 0 ? 'party' : 'storage';
    if (capturedTo === 'party') state.partyFree -= 1;
  }
  events.push({
    type: 'capture_attempted',
    item_id: action.item_id,
    success,
    target: foe.position,
    captured_to: capturedTo,
  });
}

function throwBerry(
  context: BoardContext,
  spot: Spot,
  action: Extract<BoardAction, { type: 'berry' }>,
): void {
  const { state, events } = context;
  const foe = spotAt(state, action.target)!;
  combatantAt(state, foe).berryItemId = action.item_id;
  spendItem(state, action.item_id);
  events.push({
    type: 'berry_eaten',
    side: 'player',
    position: spot.position,
    item_id: action.item_id,
    target: foe.position,
  });
}

function isTrapped(creature: Combatant): boolean {
  return (creature.trappedTurns ?? 0) > 0;
}

/** Antes das marcas, para quem termina a vez no Redemoinho ficar atordoado de novo. */
function wakeFromDaze(context: BoardContext, actor: Spot): void {
  const creature = combatantAt(context.state, actor);
  if (!creature.isDazed) return;
  creature.isDazed = false;
  context.events.push({ type: 'status_ended', ...actor, status: 'dazed' });
}

function endVez(context: BoardContext, actor: Spot): void {
  const { state } = context;
  state.queue.shift();
  if (standingAt(state, actor)) {
    applyStatusDamage(context, actor);
    applyInvigoratedHeal(context, actor);
    applyHeldHeal(context, actor);
    combatantAt(state, actor).isFeared = false;
    wakeFromDaze(context, actor);
    countVolatiles(context, actor);
  }
  applyMarks(context, actor);
  ageMarks(context);

  // As moedas contam quem estava em campo no fim, inclusive quem acabou de cair
  // e já vai sair do tabuleiro (progression/05, RF-01).
  const fielders = fieldedCreatures(state, 'player');
  const vacated = leaveFallen(context);
  if (!hasCreatureStanding(state, 'enemy')) {
    endBattle(context, resultWithoutEnemies(state), fielders);
    return;
  }
  if (!hasCreatureStanding(state, 'player')) {
    endBattle(context, 'defeat', fielders);
    return;
  }
  refillEnemy(context, vacated.enemy);
  const reserves = reserveIndices(state, 'player').length;
  const pending = vacated.player.slice(0, reserves);
  if (pending.length > 0) {
    state.phase = 'choose_next';
    state.pendingPositions = pending;
    state.entryCells = entryCellsFor(state, 'player');
  }
}

function leaveFallen(context: BoardContext): Record<SideSlug, number[]> {
  const { state, events } = context;
  const vacated: Record<SideSlug, number[]> = { player: [], enemy: [] };
  for (const side of ['player', 'enemy'] as SideSlug[]) {
    for (const spot of occupiedSpots(state, side)) {
      if (cellOf(state, spot) === null) continue;
      if (isStanding(combatantAt(state, spot))) continue;
      state.cells[side][spot.position] = null;
      state[side].activeIndices[spot.position] = null;
      events.push({ type: 'creature_left', ...spot });
      vacated[side].push(spot.position);
    }
  }
  return vacated;
}

function refillEnemy(context: BoardContext, positions: number[]): void {
  const { state } = context;
  for (const position of positions) {
    const next = reserveIndices(state, 'enemy')[0];
    const cell = state.board.zones.enemy.find((zoneCell) =>
      isFree(state, zoneCell),
    );
    if (next === undefined || !cell) return;
    state.enemy.activeIndices[position] = next;
    enterBoard(context, { side: 'enemy', position }, cell);
  }
}

function sendEntries(context: BoardContext, entries: BoardEntry[]): void {
  const { state } = context;
  state.phase = 'choose_action';
  state.pendingPositions = [];
  state.entryCells = [];
  for (const entry of [...entries].sort((a, b) => a.position - b.position)) {
    state.player.activeIndices[entry.position] = entry.team_index;
    enterBoard(
      context,
      { side: 'player', position: entry.position },
      entry.cell,
    );
  }
}

function fieldedCreatures(state: BoardState, side: SideSlug): Combatant[] {
  return occupiedSpots(state, side).map((spot) => combatantAt(state, spot));
}

function endBattle(
  context: BoardContext,
  result: BattleResult,
  fielders?: Combatant[],
): void {
  const { state, events } = context;
  state.phase = 'ended';
  state.result = result;
  state.pendingPositions = [];
  state.entryCells = [];
  state.queue = [];
  for (const side of ['player', 'enemy'] as SideSlug[]) {
    for (const spot of occupiedSpots(state, side)) {
      clearVolatile(combatantAt(state, spot));
    }
  }
  settleCoins(context, result, fielders);
  events.push({ type: 'battle_ended', result });
}

function enterBoard(context: BoardContext, spot: Spot, cell: HexCoord): void {
  const { state } = context;
  state.cells[spot.side][spot.position] = cell;
  recordEntry(context, spot);
  const creature = combatantAt(state, spot);
  creature.stages = noStages();
  clearVolatile(creature);
  if (creature.statusSlug === 'sleep') {
    creature.sleepTurns = rollSleepTurns(context.random);
  }
  context.events.push({
    type: 'creature_entered',
    ...spot,
    team_index: state[spot.side].activeIndices[spot.position]!,
    species_id: creature.speciesId,
    level: creature.level,
    max_hp: creature.stats.hp,
    hp: creature.currentHp,
    status: creature.statusSlug,
    cell,
  });
  applyEntryTrait(context, spot);
}
