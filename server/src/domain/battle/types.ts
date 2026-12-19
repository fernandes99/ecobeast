import type { HexCoord } from '../exploration/hex.js';
import type { UsableItem } from '../items/use-item.js';
import type { StatBlock } from '../rules/types.js';

export type Random = () => number;

export type StageSlug =
  'atk' | 'def' | 'sp_atk' | 'sp_def' | 'spd' | 'accuracy' | 'evasion';

export type BattleStatSlug = Exclude<StageSlug, 'accuracy' | 'evasion'>;

export interface CombatantSkill {
  skillId: number;
  currentPp: number;
  /** A rodada a partir da qual a Técnica pode ser usada de novo; sem ela, já pode. */
  readyRound?: number;
}

export interface Combatant {
  /** Nulo no inimigo selvagem, que não existe no banco. */
  creatureUid: string | null;
  speciesId: number;
  elementIds: number[];
  level: number;
  traitSlug: string;
  stats: StatBlock;
  currentHp: number;
  statusSlug: string | null;
  sleepTurns: number;
  confusionTurns: number;
  isFeared: boolean;
  /** Vezes que faltam presa (não anda nem troca), encharcada e revigorada (field-effects/01, status-descriptions/02). */
  trappedTurns: number;
  soakedTurns: number;
  invigoratedTurns: number;
  /** Não anda na próxima vez do tabuleiro. */
  isDazed: boolean;
  isProtected: boolean;
  /** Provocado: as vezes que faltam e quem provocou (creature-roles/04). */
  provokedTurns?: number;
  provokedBy?: Spot & { teamIndex: number };
  /** Guardado: o guarda-costas, do mesmo lado (creature-roles/04). */
  guardedBy?: { position: number; teamIndex: number };
  /** O escudo que segura todo dano antes do HP (creature-roles/07). */
  shieldHp?: number;
  /** A rodada em que ganhou uma vez a mais (creature-roles/08). */
  extraVezRound?: number;
  stages: Record<StageSlug, number>;
  skills: CombatantSkill[];
  foughtBy: number[];
  xpEarned: number;
  captured: boolean;
  /** A fruta que o selvagem comeu nesta luta (berries/01). */
  berryItemId?: number;
  /** O item equipado (held-items/01). */
  heldItemId?: number;
  /** Chegou a 0 de HP em algum momento desta luta, mesmo se voltou (bond/01). */
  fainted?: boolean;
  /** A porcentagem somada a cada atributo pelos itens nesta luta (new-items/01). */
  statPercent?: Partial<Record<BattleStatSlug, number>>;
  /** Quantas vezes cada item foi usado neste Ecobeast nesta luta (new-items/01). */
  itemUses?: Record<number, number>;
  /** Vezes que o selvagem acalmado pelo Apito ainda perde (new-items/01). */
  calmTurns?: number;
  /** O que o item equipado faz nesta luta, copiado do catálogo no começo (new-items/03). */
  held?: HeldEffects;
}

export interface HeldEffects {
  statPercent?: Partial<Record<BattleStatSlug, number>>;
  statusChanceFactor?: number;
  /** Verdadeiro até o Coração Teimoso salvar uma vez. */
  endure?: boolean;
  movesFirst?: boolean;
  immovable?: boolean;
}

export interface BattleSkillEffect {
  effectSlug: string;
  chance: number;
  targetSlug: string | null;
  statusSlug: string | null;
  statSlug: StageSlug | null;
  stages: number | null;
  percent: number | null;
  value: number | null;
}

export interface BattleSkill {
  id: number;
  elementId: number | null;
  elementSlug: string | null;
  category: 'physical' | 'special' | 'support';
  power: number;
  /** 0 = nunca erra. */
  accuracy: number;
  maxPp: number;
  /** Rodadas em que a Técnica fica bloqueada depois de usada. */
  cooldown: number;
  priority: number;
  critStage: number;
  minHits: number;
  maxHits: number;
  targetSlug: string;
  effects: BattleSkillEffect[];
  areaShape: AreaShape;
  range: number;
  pierces: boolean;
  groundEffectId: number | null;
  groundTurns: number | null;
}

export type AreaShape = 'single' | 'line' | 'triangle' | 'around';

export interface BattleGroundEffectStat {
  statSlug: StageSlug;
  stages: number;
}

export interface BattleGroundEffect {
  damagePercent: number | null;
  healPercent: number | null;
  statusSlug: string | null;
  stats: BattleGroundEffectStat[];
  /** O Obstáculo (creature-roles/09). */
  blocks?: boolean;
}

export interface BattleItem extends UsableItem {
  captureBonus: number | null;
  /** O multiplicador da fruta na captura (berries/01); nulo ou ausente no que não é fruta. */
  captureBoost?: number | null;
  /** O multiplicador do XP de quem segura o item (held-items/01). */
  xpBoost?: number | null;
  /** O divisor do HP máximo curado no fim da vez de quem segura (held-items/01). */
  endTurnHeal?: number | null;
  /** O atributo, a porcentagem e o teto por Ecobeast do Pó (new-items/01). */
  battleStatSlug?: BattleStatSlug | null;
  battleStatPercent?: number | null;
  battleStatMax?: number | null;
  /** A fuga contra selvagens sempre dá certo (new-items/01). */
  sureFlee?: boolean;
  /** Vezes que o selvagem perde com o Apito (new-items/01). */
  calmTurns?: number | null;
  /** Os equipáveis da new-items/03. */
  statusChanceFactor?: number | null;
  endureOnce?: boolean;
  movesFirst?: boolean;
  immovable?: boolean;
  statModifiers?: Partial<Record<BattleStatSlug, number>>;
}

/** O tempo preso no começo de uma luta de Explorar (weather/04). */
export interface BattleWeather {
  id: number;
  elementId: number | null;
  bonusPercent: number;
}

export interface BattleCatalog {
  skills: Map<number, BattleSkill>;
  efficacy: Map<string, number>;
  statusImmunities: Map<string, number[]>;
  items: Map<number, BattleItem>;
  captureRates: Map<number, number>;
  xpYields: Map<number, number>;
  groundEffects: Map<number, BattleGroundEffect>;
  /** O tempo desta luta; ausente fora de Explorar. Fica com a luta até o fim. */
  weather?: BattleWeather | null;
}

export type BattlePhase = 'choose_action' | 'choose_next' | 'ended';
export type BattleResult = 'victory' | 'defeat' | 'fled' | 'captured';
export type SideSlug = 'player' | 'enemy';
export type CapturedTo = 'party' | 'storage';

export interface BattleSide {
  team: Combatant[];
  /**
   * Por posição em campo, da esquerda para a direita: o índice na equipe de
   * quem está ali, ou nulo com a vaga vazia. O tamanho é o número de vagas.
   */
  activeIndices: (number | null)[];
}

export interface Spot {
  side: SideSlug;
  position: number;
}

export interface BattleBagItem {
  itemId: number;
  quantity: number;
  used: number;
}

export type Opponent = 'wild' | 'tamer';

export interface BattleState {
  phase: BattlePhase;
  result: BattleResult | null;
  turn: number;
  canFlee: boolean;
  opponent: Opponent;
  player: BattleSide;
  enemy: BattleSide;
  pendingPositions: number[];
  bag: BattleBagItem[];
  godMode: boolean;
  coins: number;
  coinsChange: number;
  /** O XP de cada inimigo derrubado antes da divisão, para o XP do Domador (tamer-level/01). */
  rawEnemyXp: number;
  partyFree: number;
  /** A luta de teste da Técnica (skill-test/01): sem XP e sem moedas. */
  noRewards?: boolean;
  /** Os efeitos do Domador presos no começo da luta (new-items/06): XP e moedas ganhas. */
  tamerBoosts?: { xp: number; coins: number };
}

export type BattleAction = { position?: number } & (
  | { type: 'skill'; slot: number; target?: number }
  | { type: 'emergency'; target?: number }
  | { type: 'flee' }
  | { type: 'switch'; team_index: number }
  | { type: 'item'; item_id: number; team_index: number; skill_slot?: number }
  | { type: 'capture'; item_id: number; target?: number }
);

export type CannotActReason = 'fear' | 'freeze' | 'sleep' | 'paralysis';

/**
 * `side` e `position` são sempre de quem sofre o evento; em `missed`, de quem
 * errou.
 */
export type BattleEvent =
  | { type: 'battle_started' }
  | {
      type: 'creature_entered';
      side: SideSlug;
      position: number;
      team_index: number;
      species_id: number;
      level: number;
      max_hp: number;
      hp: number;
      status: string | null;
      cell?: HexCoord;
    }
  | {
      type: 'skill_used';
      side: SideSlug;
      position: number;
      skill_id: number | null;
      cells?: HexCoord[];
    }
  | {
      type: 'cannot_act';
      side: SideSlug;
      position: number;
      reason: CannotActReason;
    }
  | { type: 'woke_up'; side: SideSlug; position: number }
  | { type: 'thawed'; side: SideSlug; position: number }
  | {
      type: 'confused_hit';
      side: SideSlug;
      position: number;
      damage: number;
      hp: number;
      absorbed?: number;
      shield?: number;
    }
  | { type: 'missed'; side: SideSlug; position: number }
  | { type: 'blocked'; side: SideSlug; position: number }
  | { type: 'no_effect'; side: SideSlug; position: number }
  | { type: 'multi_hit'; side: SideSlug; position: number; hits: number }
  | { type: 'effect_failed'; side: SideSlug; position: number }
  | {
      type: 'damage';
      side: SideSlug;
      position: number;
      damage: number;
      hp: number;
      multiplier: number;
      is_critical: boolean;
      absorbed?: number;
      shield?: number;
    }
  | {
      type: 'recoil';
      side: SideSlug;
      position: number;
      damage: number;
      hp: number;
      absorbed?: number;
      shield?: number;
    }
  | {
      type: 'shielded';
      side: SideSlug;
      position: number;
      amount: number;
      shield: number;
    }
  | { type: 'shield_full'; side: SideSlug; position: number }
  | { type: 'shield_broken'; side: SideSlug; position: number }
  | { type: 'extra_vez'; side: SideSlug; position: number }
  | {
      type: 'healed';
      side: SideSlug;
      position: number;
      amount: number;
      hp: number;
    }
  | {
      type: 'revived';
      side: SideSlug;
      position: number;
      team_index: number;
      species_id: number;
      hp: number;
      max_hp: number;
      entered: boolean;
    }
  | {
      type: 'status_cleansed';
      side: SideSlug;
      position: number;
      statuses: string[];
    }
  | { type: 'status_applied'; side: SideSlug; position: number; status: string }
  | {
      type: 'status_damage';
      side: SideSlug;
      position: number;
      status: string;
      damage: number;
      hp: number;
      absorbed?: number;
      shield?: number;
    }
  | { type: 'status_ended'; side: SideSlug; position: number; status: string }
  | {
      type: 'held_heal';
      side: SideSlug;
      position: number;
      item_id: number;
      amount: number;
      hp: number;
    }
  | {
      type: 'status_heal';
      side: SideSlug;
      position: number;
      status: string;
      amount: number;
      hp: number;
    }
  | {
      type: 'stat_changed';
      side: SideSlug;
      position: number;
      stat: StageSlug;
      stages: number;
      value: number;
    }
  | { type: 'fainted'; side: SideSlug; position: number }
  | { type: 'xp_gained'; team_index: number; amount: number }
  | { type: 'coins_gained'; amount: number; species_id: number }
  | { type: 'coins_lost'; amount: number; species_ids: number[] }
  | {
      type: 'item_used';
      side: 'player';
      position: number;
      item_id: number;
      team_index: number;
      healed: number;
      hp: number;
      cured_status: string | null;
      /** new-items/01: o Sopro de Volta levantou o Ecobeast. */
      revived?: boolean;
      /** new-items/01: o Néctar encheu o PP da Técnica nesta vaga. */
      pp_restored?: { slot: number; pp: number };
      /** new-items/01: o Pó somou no atributo, com a porcentagem total. */
      stat_boost?: { stat: BattleStatSlug; percent: number };
      /** new-items/01: a Fumaça de Fuga. */
      fled?: boolean;
      /** new-items/01: o selvagem acalmado pelo Apito. */
      calmed?: Spot;
    }
  | { type: 'calmed_wait'; side: SideSlug; position: number }
  | {
      type: 'berry_eaten';
      side: 'player';
      position: number;
      item_id: number;
      target: number;
    }
  | {
      type: 'capture_attempted';
      item_id: number;
      success: boolean;
      target: number;
      captured_to: CapturedTo | null;
    }
  | { type: 'creature_left'; side: SideSlug; position: number }
  | { type: 'flee_failed' }
  | { type: 'battle_ended'; result: BattleResult }
  | { type: 'round_started'; round: number; queue: Spot[] }
  | { type: 'vez_started'; side: SideSlug; position: number }
  | { type: 'moved'; side: SideSlug; position: number; path: HexCoord[] }
  | {
      type: 'teleported';
      side: SideSlug;
      position: number;
      from: HexCoord;
      to: HexCoord;
    }
  | {
      type: 'displaced';
      side: SideSlug;
      position: number;
      from: HexCoord;
      to: HexCoord;
      path: HexCoord[];
      pull: boolean;
    }
  | {
      type: 'collided';
      side: SideSlug;
      position: number;
      amount: number;
      hp: number;
      against: Spot | null;
      absorbed?: number;
      shield?: number;
    }
  | {
      type: 'collision_damage';
      side: SideSlug;
      position: number;
      amount: number;
      hp: number;
      absorbed?: number;
      shield?: number;
    }
  | {
      type: 'dashed';
      side: SideSlug;
      position: number;
      from: HexCoord;
      to: HexCoord;
      path: HexCoord[];
    }
  | { type: 'waited'; side: SideSlug; position: number }
  | {
      type: 'guarded_hit';
      side: SideSlug;
      position: number;
      guard_position: number;
    }
  | { type: 'endured'; side: SideSlug; position: number; item_id: number }
  | { type: 'held_firm'; side: SideSlug; position: number; item_id: number }
  | {
      type: 'mark_placed';
      cell: HexCoord;
      ground_effect_id: number;
      remaining: number;
    }
  | { type: 'mark_ended'; cell: HexCoord }
  | {
      type: 'ground_damage';
      side: SideSlug;
      position: number;
      amount: number;
      hp: number;
      ground_effect_id: number;
      absorbed?: number;
      shield?: number;
    }
  | {
      type: 'ground_heal';
      side: SideSlug;
      position: number;
      amount: number;
      hp: number;
      ground_effect_id: number;
    };

export interface TurnContext {
  state: BattleState;
  catalog: BattleCatalog;
  random: Random;
  events: BattleEvent[];
}
