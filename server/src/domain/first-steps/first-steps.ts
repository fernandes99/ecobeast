/** Os ids fixos de `first_step_kinds` (hub-tour/03). */
export const FIRST_STEP_KINDS = {
  counter: 1,
  quests_claimed: 2,
  ranked_team: 3,
  badges: 4,
} as const;

export type FirstStepKindId =
  (typeof FIRST_STEP_KINDS)[keyof typeof FIRST_STEP_KINDS];

/** O que veio depois do `base`, de 0 até a meta. */
export function firstStepProgress(
  value: number,
  base: number,
  amount: number,
): number {
  return Math.min(Math.max(value - base, 0), amount);
}

/** O time de batalha conta o de agora; os outros, só o que veio depois da lista. */
export function usesBase(kindId: number): boolean {
  return kindId !== FIRST_STEP_KINDS.ranked_team;
}
