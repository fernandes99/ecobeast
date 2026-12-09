export const NOT_HOLDABLE = 'Esse item não pode ser equipado.';

export interface HoldableItem {
  xpBoost?: number | null;
  endTurnHeal?: number | null;
  bondBoost?: number | null;
}

export interface HoldChange {
  /** O item que sai da Mochila. */
  take: number | null;
  /** O item que volta para a Mochila. */
  give: number | null;
}

export function isHoldable(item: HoldableItem): boolean {
  return [item.xpBoost, item.endTurnHeal, item.bondBoost].some(
    (effect) => (effect ?? null) !== null,
  );
}

export function holdChange(
  held: number | null,
  next: number | null,
): HoldChange {
  if (held === next) return { take: null, give: null };
  return { take: next, give: held };
}
