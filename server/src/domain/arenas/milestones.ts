/** Os marcos alcançados ao passar de `before` para `after` insígnias (arenas-league/03). */
export function milestonesReached<T extends { badges: number }>(
  before: number,
  after: number,
  milestones: readonly T[],
): T[] {
  return milestones
    .filter(({ badges }) => badges > before && badges <= after)
    .sort((a, b) => a.badges - b.badges);
}
