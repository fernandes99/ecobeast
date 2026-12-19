import {
  dealsDamage,
  pickSlot,
  skillWeight,
  type SkillOption,
} from '../battle/ai.js';
import { badStatuses } from '../battle/effects.js';
import { hasPp } from '../battle/emergency.js';
import { combatantAt } from '../battle/field.js';
import { hasStatus } from '../battle/status.js';
import type {
  BattleCatalog,
  BattleSkill,
  Combatant,
  Random,
  Spot,
} from '../battle/types.js';
import {
  HEX_DIRECTIONS,
  type HexCoord,
  hexDistance,
} from '../exploration/hex.js';
import {
  ALLY_TARGET,
  AROUND_AREA,
  areaOf,
  isCleanse,
  isDash,
  isRevive,
  isTeleport,
} from './areas.js';
import {
  cellOf,
  isFree,
  MOVE_RANGE,
  reachable,
  standingOnBoard,
} from './board.js';
import { isReady } from './cooldown.js';
import { SHIELD_EFFECT, shieldCap, shieldOf } from '../battle/shield.js';
import { displacementOf, PULL_EFFECT } from './displacement.js';
import { inExtraVez, isExtraVez } from './extra-vez.js';
import { isObstacle, obstacleAim } from './obstacle.js';
import {
  appliesStatus,
  GUARDED_STATUS,
  isGuard,
  PROVOKED_STATUS,
  provokerOf,
} from './guardian.js';
import { markAt } from './marks.js';
import type { BoardAction, BoardState, BoardVez } from './types.js';

/** A IA só cura quem está com esta fração do HP ou menos (a revisar). */
export const HEAL_BELOW = 0.5;
/** A IA foge pelo Teleporte de quem chega a esta distância (veilmoth-line/03, a revisar). */
export const ESCAPE_DISTANCE = 2;
/** Um Ecobeast a mais vale mais que qualquer cura (creature-roles/03, a revisar). */
export const REVIVE_WEIGHT = 100;

interface Attack {
  target: HexCoord;
  foe: Spot;
}

function pick<Item>(items: Item[], random: Random): Item {
  return items.length > 1
    ? items[Math.floor(random() * items.length)]!
    : items[0]!;
}

export function chooseEnemyVez(
  state: BoardState,
  catalog: BattleCatalog,
  random: Random,
  spot: Spot,
): BoardVez {
  const { position } = spot;
  const from = cellOf(state, spot)!;
  const targets = standingOnBoard(state, 'player');
  if (targets.length === 0) return { position, action: { type: 'wait' } };

  const me = combatantAt(state, spot);
  const provoker = provokerOf(state, me);
  const nearest = Math.min(
    ...targets.map((target) => hexDistance(from, cellOf(state, target)!)),
  );
  const target =
    provoker ??
    pick(
      targets.filter(
        (candidate) => hexDistance(from, cellOf(state, candidate)!) === nearest,
      ),
      random,
    );
  const usable = me.skills.flatMap((learned, index) => {
    const skill = catalog.skills.get(learned.skillId);
    return skill &&
      learned.currentPp > 0 &&
      isReady(learned, state.round) &&
      (!provoker || dealsDamage(skill)) &&
      !(isExtraVez(skill) && inExtraVez(state))
      ? [{ slot: index + 1, skill }]
      : [];
  });
  const escape = teleportEscape(state, spot, from, usable);
  if (escape) return { position, action: escape };
  const damaging = usable.filter(
    ({ skill }) => dealsDamage(skill) && skill.targetSlug !== 'self',
  );

  const reachesNow =
    damaging.some(({ skill }) =>
      attackFrom(state, spot, from, skill, target),
    ) ||
    usable.some(
      ({ skill }) =>
        skill.targetSlug === ALLY_TARGET &&
        allyTarget(state, spot, from, skill, catalog),
    );
  const stuck = me.isDazed || (me.trappedTurns ?? 0) > 0;
  const garden =
    !stuck && me.currentHp < me.stats.hp * HEAL_BELOW
      ? gardenNear(state, catalog, from)
      : null;
  const destination = stuck
    ? from
    : (garden ??
      (reachesNow
        ? from
        : approach(state, from, cellOf(state, target)!, random)));
  const move = destination === from ? {} : { move: destination };
  const action = chooseAction(
    state,
    catalog,
    random,
    spot,
    destination,
    target,
    usable,
  );
  return { position, ...move, action };
}

/**
 * Com metade do HP ou menos e um inimigo perto, ela se teleporta para o hexágono livre mais
 * longe dos Ecobeasts do jogador; no empate, o primeiro na ordem do tabuleiro.
 */
function teleportEscape(
  state: BoardState,
  spot: Spot,
  from: HexCoord,
  usable: { slot: number; skill: BattleSkill }[],
): BoardAction | null {
  const me = combatantAt(state, spot);
  const option = usable.find(({ skill }) => isTeleport(skill));
  if (!option || me.currentHp > me.stats.hp * HEAL_BELOW) return null;
  const foes = standingOnBoard(state, 'player').map((foe) =>
    cellOf(state, foe)!,
  );
  const gap = (cell: HexCoord) =>
    Math.min(...foes.map((foe) => hexDistance(cell, foe)));
  if (gap(from) > ESCAPE_DISTANCE) return null;
  let best: HexCoord | null = null;
  for (const cell of state.board.cells) {
    if (isFree(state, cell) && gap(cell) > (best ? gap(best) : gap(from))) {
      best = cell;
    }
  }
  return best
    ? { type: 'skill', slot: option.slot, target: from, destination: best }
    : null;
}

/** Um hexágono com marca que cura ao alcance de um passo, de onde está ou vizinho. */
function gardenNear(
  state: BoardState,
  catalog: BattleCatalog,
  from: HexCoord,
): HexCoord | null {
  const heals = (cell: HexCoord) => {
    const mark = markAt(state, cell);
    return (
      mark !== undefined &&
      (catalog.groundEffects.get(mark.groundEffectId)?.healPercent ?? null) !==
        null
    );
  };
  if (heals(from)) return from;
  for (const path of reachable(state, from, MOVE_RANGE).values()) {
    if (heals(path.at(-1)!)) return path.at(-1)!;
  }
  return null;
}

function approach(
  state: BoardState,
  from: HexCoord,
  goal: HexCoord,
  random: Random,
): HexCoord {
  const cells = [
    from,
    ...[...reachable(state, from, MOVE_RANGE).values()].map((path) =>
      path.at(-1)!,
    ),
  ];
  const best = Math.min(...cells.map((cell) => hexDistance(cell, goal)));
  if (hexDistance(from, goal) === best) return from;
  const closest = cells.filter((cell) => hexDistance(cell, goal) === best);
  const unmarked = closest.filter((cell) => !markAt(state, cell));
  return pick(unmarked.length > 0 ? unmarked : closest, random);
}

function attackFrom(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
  preferred: Spot,
  accepts: (foe: Spot) => boolean = () => true,
): Attack | null {
  if (isDash(skill)) return dashFrom(state, spot, cell, skill, preferred);
  const candidates = [
    preferred,
    ...standingOnBoard(state, 'player').filter(
      (other) => other.position !== preferred.position,
    ),
  ];
  for (const candidate of candidates) {
    const targetCell = cellOf(state, candidate)!;
    const area = areaOf(state, spot, cell, skill, targetCell);
    const foe = 'error' in area ? undefined : area.foes.find(accepts);
    if (!foe) continue;
    return { target: targetCell, foe };
  }
  return null;
}

/**
 * A chegada que atravessa mais Ecobeasts do jogador, depois a que atravessa o alvo
 * preferido; no empate, a primeira na ordem das direções (starter-skills/07).
 */
function dashFrom(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
  preferred: Spot,
): Attack | null {
  const me = combatantAt(state, spot);
  if (me.isDazed || (me.trappedTurns ?? 0) > 0) return null;
  let best: { attack: Attack; score: number } | null = null;
  for (const direction of HEX_DIRECTIONS) {
    for (let step = 1; step <= skill.range; step++) {
      const target = {
        q: cell.q + direction.q * step,
        r: cell.r + direction.r * step,
      };
      const area = areaOf(state, spot, cell, skill, target);
      if ('error' in area || area.foes.length === 0) continue;
      const hitsPreferred = area.foes.some(
        (foe) => foe.position === preferred.position,
      );
      const score = area.foes.length * 2 + Number(hitsPreferred);
      if (!best || score > best.score) {
        const foe = hitsPreferred ? preferred : area.foes[0]!;
        best = { attack: { target, foe }, score };
      }
    }
  }
  return best?.attack ?? null;
}

function allyTarget(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
  catalog: BattleCatalog,
): HexCoord | null {
  if (isGuard(skill)) return guardedAlly(state, spot, cell, skill);
  if (isExtraVez(skill)) {
    return extraVezAlly(state, spot, cell, skill, catalog);
  }
  if (isShield(skill) && skill.areaShape !== AROUND_AREA) {
    return shieldedAlly(state, spot, cell, skill);
  }
  if (skill.areaShape === AROUND_AREA) {
    return aroundAllies(state, spot, cell, skill) ? cell : null;
  }
  return isCleanse(skill)
    ? troubledAlly(state, spot, cell, skill)
    : hurtAlly(state, spot, cell, skill);
}

/** A área em volta no Meu time (creature-roles/06): a cura com alguém ferido, o Limpar com alguém com estado ruim, o resto com um aliado além dela. */
function aroundAllies(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
): boolean {
  const area = areaOf(state, spot, cell, skill, cell);
  if ('error' in area) return false;
  const creatures = area.foes.map((ally) => combatantAt(state, ally));
  if (isShield(skill)) return creatures.some(hasShieldRoom);
  if (skill.effects.some((effect) => effect.effectSlug === 'heal')) {
    return creatures.some(
      (creature) => creature.currentHp <= creature.stats.hp * HEAL_BELOW,
    );
  }
  if (isCleanse(skill)) {
    return creatures.some((creature) => badStatuses(creature).length > 0);
  }
  return area.foes.length > 1;
}

/** O aliado ao lado, sem guarda-costas, com a menor fração do HP, se menor que a de quem usa (RF-15). */
function guardedAlly(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
): HexCoord | null {
  const fractionOf = (ally: Spot) => {
    const creature = combatantAt(state, ally);
    return creature.currentHp / creature.stats.hp;
  };
  const mine = fractionOf(spot);
  const allies = standingOnBoard(state, spot.side)
    .filter(
      (ally) =>
        ally.position !== spot.position &&
        !hasStatus(combatantAt(state, ally), GUARDED_STATUS) &&
        fractionOf(ally) < mine &&
        !('error' in areaOf(state, spot, cell, skill, cellOf(state, ally)!)),
    )
    .sort((a, b) => fractionOf(a) - fractionOf(b));
  return allies[0] ? cellOf(state, allies[0])! : null;
}

/** O caído de maior nível e, no empate, o de maior HP máximo. */
function reviveChoice(state: BoardState, spot: Spot): number | null {
  const fallen = state[spot.side].team
    .map((creature, index) => ({ creature, index }))
    .filter(({ creature }) => creature.currentHp === 0 && !creature.captured)
    .sort(
      (a, b) =>
        b.creature.level - a.creature.level ||
        b.creature.stats.hp - a.creature.stats.hp,
    );
  return fallen[0]?.index ?? null;
}

/** O aliado ao alcance com estado ruim: o principal primeiro, depois mais passageiros, depois menos HP. */
function troubledAlly(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
): HexCoord | null {
  const troubled = standingOnBoard(state, spot.side)
    .map((ally) => {
      const creature = combatantAt(state, ally);
      const statuses = badStatuses(creature);
      return {
        target: ally.position === spot.position ? cell : cellOf(state, ally)!,
        main: creature.statusSlug !== null,
        count: statuses.length,
        fraction: creature.currentHp / creature.stats.hp,
      };
    })
    .filter(
      ({ target, count }) =>
        count > 0 && !('error' in areaOf(state, spot, cell, skill, target)),
    )
    .sort(
      (a, b) =>
        Number(b.main) - Number(a.main) ||
        b.count - a.count ||
        a.fraction - b.fraction,
    );
  return troubled[0]?.target ?? null;
}

/** A Vez a mais (creature-roles/08): o aliado de maior ataque com uma Técnica de dano pronta. */
function extraVezAlly(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
  catalog: BattleCatalog,
): HexCoord | null {
  const options = standingOnBoard(state, spot.side)
    .filter((ally) => ally.position !== spot.position)
    .map((ally) => ({
      creature: combatantAt(state, ally),
      target: cellOf(state, ally)!,
    }))
    .filter(
      ({ creature, target }) =>
        creature.extraVezRound !== state.round &&
        creature.skills.some((learned) => {
          const known = catalog.skills.get(learned.skillId);
          return (
            known !== undefined &&
            dealsDamage(known) &&
            learned.currentPp > 0 &&
            isReady(learned, state.round)
          );
        }) &&
        !('error' in areaOf(state, spot, cell, skill, target)),
    )
    .sort(
      (a, b) =>
        Math.max(b.creature.stats.atk, b.creature.stats.sp_atk) -
        Math.max(a.creature.stats.atk, a.creature.stats.sp_atk),
    );
  return options[0]?.target ?? null;
}

function isShield(skill: BattleSkill): boolean {
  return skill.effects.some((effect) => effect.effectSlug === SHIELD_EFFECT);
}

function hasShieldRoom(creature: Combatant): boolean {
  return shieldOf(creature) < shieldCap(creature);
}

/** O Escudo (creature-roles/07): o aliado ao alcance com espaço até o teto e a menor fração de HP e escudo; no empate, o próprio autor. */
function shieldedAlly(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
): HexCoord | null {
  const options = standingOnBoard(state, spot.side)
    .map((ally) => {
      const self = ally.position === spot.position;
      const creature = combatantAt(state, ally);
      return {
        self,
        creature,
        target: self ? cell : cellOf(state, ally)!,
        fraction: (creature.currentHp + shieldOf(creature)) / creature.stats.hp,
      };
    })
    .filter(
      ({ creature, target }) =>
        hasShieldRoom(creature) &&
        !('error' in areaOf(state, spot, cell, skill, target)),
    )
    .sort((a, b) => a.fraction - b.fraction || Number(b.self) - Number(a.self));
  return options[0]?.target ?? null;
}

/** O aliado ao alcance mais ferido, pela fração do HP; no empate, o próprio autor. */
function hurtAlly(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  skill: BattleSkill,
): HexCoord | null {
  const hurt = standingOnBoard(state, spot.side)
    .map((ally) => {
      const self = ally.position === spot.position;
      const creature = combatantAt(state, ally);
      return {
        self,
        target: self ? cell : cellOf(state, ally)!,
        fraction: creature.currentHp / creature.stats.hp,
      };
    })
    .filter(
      ({ target, fraction }) =>
        fraction <= HEAL_BELOW &&
        !('error' in areaOf(state, spot, cell, skill, target)),
    )
    .sort((a, b) => a.fraction - b.fraction || Number(b.self) - Number(a.self));
  return hurt[0]?.target ?? null;
}

/** A Atração (creature-roles/05): um puxão sem dano. */
function isBarePull(skill: BattleSkill): boolean {
  return (
    !dealsDamage(skill) && displacementOf(skill)?.effectSlug === PULL_EFFECT
  );
}

function reachesWithDamage(
  state: BoardState,
  spot: Spot,
  cell: HexCoord,
  target: Spot,
  usable: { slot: number; skill: BattleSkill }[],
): boolean {
  return usable.some(
    ({ skill }) =>
      dealsDamage(skill) &&
      skill.targetSlug !== 'self' &&
      attackFrom(state, spot, cell, skill, target) !== null,
  );
}

function pullable(state: BoardState, cell: HexCoord, foe: Spot): boolean {
  return (
    hexDistance(cell, cellOf(state, foe)!) > 1 &&
    !combatantAt(state, foe).held?.immovable
  );
}

function chooseAction(
  state: BoardState,
  catalog: BattleCatalog,
  random: Random,
  spot: Spot,
  cell: HexCoord,
  target: Spot,
  usable: { slot: number; skill: BattleSkill }[],
): BoardAction {
  const me = combatantAt(state, spot);
  if (usable.length === 0) {
    if (hasPp(me)) return { type: 'wait' };
    const adjacent = standingOnBoard(state, 'player')
      .sort(
        (a, b) =>
          Number(b.position === target.position) -
          Number(a.position === target.position),
      )
      .find((other) => hexDistance(cell, cellOf(state, other)!) === 1);
    return adjacent
      ? { type: 'emergency', target: cellOf(state, adjacent)! }
      : { type: 'wait' };
  }
  const options: (SkillOption & { target?: HexCoord; teamIndex?: number })[] =
    [];
  for (const { slot, skill } of usable) {
    if (isTeleport(skill)) continue;
    if (isRevive(skill)) {
      const teamIndex = reviveChoice(state, spot);
      if (teamIndex !== null) {
        options.push({ slot, weight: REVIVE_WEIGHT, teamIndex });
      }
      continue;
    }
    if (skill.targetSlug === ALLY_TARGET) {
      const ally = allyTarget(state, spot, cell, skill, catalog);
      if (ally) {
        const weight = skillWeight(me, me, skill, catalog);
        options.push({ slot, weight, target: ally });
      }
      continue;
    }
    if (skill.targetSlug === 'self') {
      const weight = skillWeight(
        me,
        combatantAt(state, target),
        skill,
        catalog,
      );
      options.push({ slot, weight });
      continue;
    }
    if (isObstacle(skill, catalog)) {
      const aim = obstacleAim(state, spot, cell, skill);
      if (aim) {
        const weight = skillWeight(
          me,
          combatantAt(state, target),
          skill,
          catalog,
        );
        options.push({ slot, weight, target: aim });
      }
      continue;
    }
    const provokes =
      !dealsDamage(skill) && appliesStatus(skill, PROVOKED_STATUS);
    const pulls = isBarePull(skill);
    if (pulls && reachesWithDamage(state, spot, cell, target, usable)) continue;
    const attack = attackFrom(
      state,
      spot,
      cell,
      skill,
      target,
      provokes
        ? (foe) => !hasStatus(combatantAt(state, foe), PROVOKED_STATUS)
        : pulls
          ? (foe) => pullable(state, cell, foe)
          : undefined,
    );
    if (!attack) continue;
    const weight = skillWeight(
      me,
      combatantAt(state, attack.foe),
      skill,
      catalog,
    );
    options.push({ slot, weight, target: attack.target });
  }
  if (options.length === 0) return { type: 'wait' };
  const slot = pickSlot(options, random);
  const chosen = options.find((option) => option.slot === slot)!;
  if (chosen.teamIndex !== undefined) {
    return { type: 'skill', slot, team_index: chosen.teamIndex };
  }
  return chosen.target
    ? { type: 'skill', slot, target: chosen.target }
    : { type: 'skill', slot };
}
