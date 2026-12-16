import { toBattleDto } from '../battle/battle.mapper.js';
import type { BattleFinish } from '../battle/battle-records.service.js';
import type { BattleTamer } from '../battle/battle.store.js';
import type { BattleEvent } from '../domain/battle/types.js';
import type { EnergyView } from '../energy/energy.service.js';
import type { RankedResultDto } from '../ranked/ranked.dto.js';
import type {
  BoardAction,
  BoardInput,
  BoardState,
} from '../domain/board/types.js';
import type {
  BoardActionDto,
  BoardBattleDto,
  BoardBattleResponseDto,
  BoardVezBodyDto,
} from './board-battle.dto.js';

export function toBoardBattleDto(
  state: BoardState,
  tamer: BattleTamer | null = null,
): BoardBattleDto {
  const dto = toBattleDto(state);
  return {
    ...dto,
    round: state.round,
    board: {
      cells: state.board.cells,
      zones: state.board.zones,
      columns: state.board.size.columns,
      rows: state.board.size.rows,
      field_interior_id: state.board.fieldInteriorId ?? null,
    },
    marks: state.marks.map(({ cell, groundEffectId, remaining }) => ({
      ...cell,
      ground_effect_id: groundEffectId,
      remaining,
    })),
    queue: state.queue.map(({ side, position }) => ({ side, position })),
    player: {
      ...dto.player,
      cells: state.cells.player,
      entry_cells: state.entryCells,
    },
    enemy: { ...dto.enemy, cells: state.cells.enemy },
    tamer: tamer && {
      name_id: tamer.nameId,
      source: tamer.source,
      name: tamer.name ?? null,
    },
    weather: state.weather
      ? {
          id: state.weather.id,
          element_id: state.weather.elementId,
          bonus_percent: state.weather.bonusPercent,
        }
      : null,
  };
}

export const NOT_FINISHED: BattleFinish = {
  capturedTo: null,
  progression: [],
  registeredSpeciesIds: [],
  tamerProgress: null,
  islandUnlocked: null,
  arenaWon: null,
  milestones: [],
  league: null,
};

export function toResponse(
  state: BoardState,
  events: BattleEvent[],
  tamer: BattleTamer | null,
  {
    capturedTo,
    progression,
    registeredSpeciesIds,
    tamerProgress,
    islandUnlocked,
    arenaWon,
    milestones,
    league,
  }: BattleFinish = NOT_FINISHED,
  ranked: RankedResultDto | null = null,
  energy: EnergyView | null = null,
): BoardBattleResponseDto {
  return {
    ranked,
    energy: energy?.energy ?? null,
    energy_next_at: energy?.energy_next_at ?? null,
    battle: toBoardBattleDto(state, tamer),
    events,
    captured_to: capturedTo,
    spawn_id: null,
    tamer_id: null,
    progression,
    registered_species_ids: registeredSpeciesIds,
    discovered_species_ids: [],
    codex_seen_count: null,
    tamer_progress: tamerProgress,
    island_unlocked: islandUnlocked,
    arena_won: arenaWon && {
      id: arenaWon.id,
      name: arenaWon.name,
      next_interior_id: arenaWon.nextInteriorId,
    },
    league: league && {
      next_position: league.nextPosition,
      champion: league.champion,
    },
    milestones: milestones.map((milestone) => ({
      badges: milestone.badges,
      coins: milestone.coins,
      item_id: milestone.itemId,
      item_quantity: milestone.itemQuantity,
    })),
  };
}

export function toBoardInput(body: BoardVezBodyDto): BoardInput {
  if (body.entries) {
    return {
      entries: body.entries.map(({ position, team_index, cell }) => ({
        position,
        team_index,
        cell: { q: cell.q, r: cell.r },
      })),
    };
  }
  return {
    position: body.position!,
    ...(body.move && { move: { q: body.move.q, r: body.move.r } }),
    action: toBoardAction(body.action!),
  };
}

function toBoardAction(action: BoardActionDto): BoardAction {
  const target = action.target && { q: action.target.q, r: action.target.r };
  switch (action.type) {
    case 'skill':
      return {
        type: 'skill',
        slot: action.slot!,
        ...(target && { target }),
        ...(action.destination && {
          destination: { q: action.destination.q, r: action.destination.r },
        }),
        ...(action.team_index !== undefined && {
          team_index: action.team_index,
        }),
      };
    case 'emergency':
      return { type: 'emergency', ...(target && { target }) };
    case 'item':
      return {
        type: 'item',
        item_id: action.item_id!,
        team_index: action.team_index!,
        ...(action.skill_slot !== undefined && {
          skill_slot: action.skill_slot,
        }),
        ...(target && { target }),
      };
    case 'switch':
      return { type: 'switch', team_index: action.team_index! };
    case 'capture':
      return { type: 'capture', item_id: action.item_id!, target: target! };
    case 'berry':
      return { type: 'berry', item_id: action.item_id!, target: target! };
    case 'flee':
      return { type: 'flee' };
    case 'wait':
      return { type: 'wait' };
  }
}
