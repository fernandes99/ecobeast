import type { BattleStatSlug, Combatant } from '../battle/types.js';

export const DUST_LIMIT = 'Não dá para usar mais nesta luta.';
export const WILD_ONLY = 'Esse item não pode ser usado agora.';
export const CANNOT_FLEE = 'Não dá para fugir agora.';
export const CHOOSE_WILD = 'Escolha um selvagem.';
export const NOT_ON_BOARD = 'Ele precisa estar lutando.';

export interface BoostItem {
  battleStatSlug?: BattleStatSlug | null;
  battleStatPercent?: number | null;
  battleStatMax?: number | null;
}

export function isBoostItem(item: BoostItem): boolean {
  return (item.battleStatSlug ?? null) !== null;
}

/** Quantas vezes este item já foi usado neste Ecobeast nesta luta. */
export function itemUses(creature: Combatant, itemId: number): number {
  return creature.itemUses?.[itemId] ?? 0;
}

export function boostRefusal(
  item: BoostItem,
  creature: Combatant,
  itemId: number,
): string | null {
  return itemUses(creature, itemId) >= item.battleStatMax! ? DUST_LIMIT : null;
}

/** Soma o Pó no Ecobeast e devolve a porcentagem total do atributo. */
export function applyBoost(
  item: BoostItem,
  creature: Combatant,
  itemId: number,
): number {
  const slug = item.battleStatSlug!;
  creature.statPercent = {
    ...creature.statPercent,
    [slug]: (creature.statPercent?.[slug] ?? 0) + item.battleStatPercent!,
  };
  creature.itemUses = {
    ...creature.itemUses,
    [itemId]: itemUses(creature, itemId) + 1,
  };
  return creature.statPercent[slug]!;
}
