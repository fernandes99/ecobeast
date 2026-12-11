export const NOT_HOLDABLE = 'Esse item não pode ser equipado.';

export interface HoldableItem {
  xpBoost?: number | null;
  endTurnHeal?: number | null;
  bondBoost?: number | null;
  /** Os equipáveis da new-items/03. */
  statusChanceFactor?: number | null;
  endureOnce?: boolean;
  movesFirst?: boolean;
  immovable?: boolean;
  /** Quantas linhas o item tem em `item_stat_modifiers`. */
  statModifierCount?: number;
}

export interface HoldChange {
  /** O item que sai da Mochila. */
  take: number | null;
  /** O item que volta para a Mochila. */
  give: number | null;
}

export function isHoldable(item: HoldableItem): boolean {
  return (
    [
      item.xpBoost,
      item.endTurnHeal,
      item.bondBoost,
      item.statusChanceFactor,
    ].some((effect) => (effect ?? null) !== null) ||
    item.endureOnce === true ||
    item.movesFirst === true ||
    item.immovable === true ||
    (item.statModifierCount ?? 0) > 0
  );
}

export function holdChange(
  held: number | null,
  next: number | null,
): HoldChange {
  if (held === next) return { take: null, give: null };
  return { take: next, give: held };
}
