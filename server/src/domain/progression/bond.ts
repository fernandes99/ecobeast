export const MAX_BOND = 255;
export const WIN_FOUGHT = 3;
export const WIN_BENCH = 1;
export const PER_LEVEL = 2;
export const FAINT = 5;

/**
 * `fought`: enfrentou algum inimigo; `bench`: estava no time, de pé, sem lutar;
 * `out`: não lutou e terminou desmaiado (já entrou assim).
 */
export type BondRole = 'fought' | 'bench' | 'out';

export interface BondOutcome {
  bond: number;
  /** Só o resultado `victory`. */
  won: boolean;
  role: BondRole;
  /** Chegou a 0 de HP em algum momento da luta. */
  fainted: boolean;
  levelsGained: number;
  /** Os pontos do item equipado somados a cada ganho; 0 sem item. */
  bondBoost: number;
}

/** O Vínculo depois de uma luta (.specs/bond/01-bond-rules.md, RF-01). */
export function bondChange({
  bond,
  won,
  role,
  fainted,
  levelsGained,
  bondBoost,
}: BondOutcome): number {
  let change = levelsGained * (PER_LEVEL + bondBoost);
  if (fainted) change -= FAINT;
  else if (won && role === 'fought') change += WIN_FOUGHT + bondBoost;
  else if (won && role === 'bench') change += WIN_BENCH + bondBoost;
  return Math.min(MAX_BOND, Math.max(0, bond + change));
}
