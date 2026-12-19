import type {
  BattleState,
  BattleWeather,
  SideSlug,
  Spot,
  TurnContext,
} from '../battle/types.js';
import type { HexCoord } from '../exploration/hex.js';

export interface BoardSize {
  columns: number;
  rows: number;
}

export interface Board {
  cells: HexCoord[];
  size: BoardSize;
  /** Em ordem de entrada: a linha da frente primeiro, e as colunas em ordem. */
  zones: Record<SideSlug, HexCoord[]>;
  /** A sala cujo campo de luta é este tabuleiro (arena-field/01); sem ela, o chão de Explorar. */
  fieldInteriorId?: number;
}

export interface GroundMark {
  cell: HexCoord;
  groundEffectId: number;
  remaining: number;
  /** Conta rodadas, e não vezes: some no começo da rodada em que chega a 0 (new-traits/01). */
  byRound?: boolean;
  /** O Obstáculo (creature-roles/09): ninguém pisa, e a linha para nele. */
  blocks?: boolean;
}

export interface QueueEntry extends Spot {
  teamIndex: number;
  /** A vez a mais do Bis! (creature-roles/08). */
  extra?: boolean;
}

export interface BoardState extends BattleState {
  board: Board;
  cells: Record<SideSlug, (HexCoord | null)[]>;
  marks: GroundMark[];
  round: number;
  queue: QueueEntry[];
  entryCells: HexCoord[];
  /** Luta de teste da Técnica (skill-test/01): o jogador não gasta PP nem espera o countdown. */
  freeSkills?: boolean;
  /** Luta de teste da Técnica: os inimigos só passam a vez. */
  idleEnemies?: boolean;
  /** O tempo preso no começo (weather/04), o mesmo do `BattleCatalog.weather`. */
  weather?: BattleWeather | null;
}

export interface BoardContext extends TurnContext {
  state: BoardState;
}

export type BoardAction =
  | {
      type: 'skill';
      slot: number;
      target?: HexCoord;
      destination?: HexCoord;
      /** No Reviver (creature-roles/03): o caído da equipe que volta. */
      team_index?: number;
    }
  | { type: 'emergency'; target?: HexCoord }
  | {
      type: 'item';
      item_id: number;
      team_index: number;
      /** O Néctar: a vaga da Técnica (new-items/01). */
      skill_slot?: number;
      /** O Apito Manso: o hexágono do selvagem (new-items/01). */
      target?: HexCoord;
    }
  | { type: 'switch'; team_index: number }
  | { type: 'capture'; item_id: number; target: HexCoord }
  | { type: 'berry'; item_id: number; target: HexCoord }
  | { type: 'flee' }
  | { type: 'wait' };

export interface BoardVez {
  position: number;
  move?: HexCoord;
  action: BoardAction;
}

export interface BoardEntry {
  position: number;
  team_index: number;
  cell: HexCoord;
}

export type BoardInput = BoardVez | { entries: BoardEntry[] };
