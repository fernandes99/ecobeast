import { noStages } from '../domain/battle/stages.js';
import { cooldownLeft } from '../domain/board/cooldown.js';
import type { BattleState, Combatant } from '../domain/battle/types.js';
import type { NewCreature } from '../domain/rules/creature-factory.js';
import { Prisma } from '../generated/prisma/client.js';
import { creatureStats, PLAYER_INCLUDE } from '../player/player.mapper.js';
import type { BattleDto, EnemyCreatureDto } from './battle.dto.js';

const { creatures: PARTY } = PLAYER_INCLUDE;

export const BATTLE_PLAYER_INCLUDE = {
  creatures: {
    ...PARTY,
    include: {
      ...PARTY.include,
      species: {
        select: {
          ...PARTY.include.species.select,
          elements: { orderBy: { slot: 'asc' }, select: { elementId: true } },
        },
      },
      trait: { select: { slug: true } },
      statusCondition: { select: { slug: true } },
    },
  },
  inventory: true,
} satisfies Prisma.PlayerInclude;

export type BattleCreatureRow = Prisma.PlayerGetPayload<{
  include: typeof BATTLE_PLAYER_INCLUDE;
}>['creatures'][number];

const FRESH_IN_BATTLE = {
  sleepTurns: 0,
  confusionTurns: 0,
  isFeared: false,
  trappedTurns: 0,
  soakedTurns: 0,
  invigoratedTurns: 0,
  isDazed: false,
  isProtected: false,
  captured: false,
};

export function toCombatant(row: BattleCreatureRow): Combatant {
  return {
    ...FRESH_IN_BATTLE,
    creatureUid: row.uid,
    speciesId: row.speciesId,
    elementIds: row.species.elements.map((element) => element.elementId),
    level: row.level,
    traitSlug: row.trait.slug,
    stats: creatureStats(row),
    currentHp: row.currentHp,
    statusSlug: row.statusCondition?.slug ?? null,
    stages: noStages(),
    skills: row.skills.map(({ skillId, currentPp }) => ({
      skillId,
      currentPp,
    })),
    foughtBy: [],
    xpEarned: 0,
    ...(row.heldItemId !== null && { heldItemId: row.heldItemId }),
  };
}

export function toEnemyCombatant(
  creature: NewCreature,
  elementIds: number[],
  traitSlug: string,
): Combatant {
  return {
    ...FRESH_IN_BATTLE,
    creatureUid: null,
    speciesId: creature.speciesId,
    elementIds,
    level: creature.level,
    traitSlug,
    stats: creature.stats,
    currentHp: creature.currentHp,
    statusSlug: null,
    stages: noStages(),
    skills: creature.skills.map(({ skillId, currentPp }) => ({
      skillId,
      currentPp,
    })),
    foughtBy: [],
    xpEarned: 0,
  };
}

/**
 * O que o jogador vê: do inimigo, só quem está em campo. `active_index` e
 * `enemy.active` são o contrato de antes das vagas, até o jogo trocar
 * (battle-slots/02).
 */
export function toBattleDto(state: BattleState): BattleDto {
  const { player, enemy, bag } = state;
  const actives = enemy.activeIndices.map((index) =>
    index === null ? null : toVisibleCreature(enemy.team[index]!),
  );
  return {
    phase: state.phase,
    result: state.result,
    turn: state.turn,
    can_flee: state.canFlee,
    player: {
      active_indices: player.activeIndices,
      pending_positions: state.pendingPositions,
      active_index: player.activeIndices.find((index) => index !== null) ?? 0,
      team: player.team.map((creature) => ({
        ...toVisibleCreature(creature),
        uid: creature.creatureUid!,
        skills: creature.skills.map((skill) => ({
          skill_id: skill.skillId,
          current_pp: skill.currentPp,
          // Na luta de tabuleiro, o turno é a rodada.
          cooldown_left: cooldownLeft(skill, state.turn),
        })),
      })),
      items: bag
        .filter(({ quantity }) => quantity > 0)
        .map(({ itemId, quantity }) => ({ item_id: itemId, quantity })),
    },
    enemy: {
      actives,
      active: actives.find((creature) => creature !== null) ?? null,
      team_size: enemy.team.length,
      fainted: enemy.team.filter((creature) => creature.currentHp === 0).length,
    },
  };
}

function toVisibleCreature(creature: Combatant): EnemyCreatureDto {
  return {
    species_id: creature.speciesId,
    level: creature.level,
    hp: creature.currentHp,
    max_hp: creature.stats.hp,
    status: creature.statusSlug,
    confused: creature.confusionTurns > 0,
    dazed: creature.isDazed,
    trapped: (creature.trappedTurns ?? 0) > 0,
    soaked: (creature.soakedTurns ?? 0) > 0,
    invigorated: (creature.invigoratedTurns ?? 0) > 0,
    provoked: (creature.provokedTurns ?? 0) > 0,
    guarded: creature.guardedBy !== undefined,
    shield: creature.shieldHp ?? 0,
    stages: creature.stages,
    berry_item_id: creature.berryItemId ?? null,
    held_item_id: creature.heldItemId ?? null,
    calm_turns: creature.calmTurns ?? 0,
    item_uses: { ...creature.itemUses },
  };
}
