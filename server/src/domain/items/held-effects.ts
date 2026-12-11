import type {
  BattleCatalog,
  BattleStatSlug,
  Combatant,
  HeldEffects,
} from '../battle/types.js';

/** Copia para o Ecobeast o que o item dele faz na luta, para as regras não lerem o catálogo. */
export function equipHeldEffects(
  combatant: Combatant,
  catalog: BattleCatalog,
): void {
  const item =
    combatant.heldItemId === undefined
      ? undefined
      : catalog.items.get(combatant.heldItemId);
  if (!item) return;
  const held: HeldEffects = {
    ...(item.statModifiers && { statPercent: { ...item.statModifiers } }),
    ...(item.statusChanceFactor && {
      statusChanceFactor: item.statusChanceFactor,
    }),
    ...(item.endureOnce && { endure: true }),
    ...(item.movesFirst && { movesFirst: true }),
    ...(item.immovable && { immovable: true }),
  };
  if (Object.keys(held).length > 0) combatant.held = held;
}

export function heldStatPercent(
  combatant: Combatant,
  slug: BattleStatSlug,
): number {
  return combatant.held?.statPercent?.[slug] ?? 0;
}

export function statusChanceFactor(combatant: Combatant): number {
  return combatant.held?.statusChanceFactor ?? 1;
}

/** O dano que fica de um golpe de Técnica: o Coração Teimoso deixa 1 de HP, uma vez por luta. */
export function endureHit(
  combatant: Combatant,
  damage: number,
): { dealt: number; endured: boolean } {
  if (!combatant.held?.endure || damage < combatant.currentHp) {
    return { dealt: damage, endured: false };
  }
  combatant.held.endure = false;
  return { dealt: Math.max(0, combatant.currentHp - 1), endured: true };
}
