export const NO_ITEM = 'Você não tem esse item.';
export const CANNOT_USE = 'Esse item não pode ser usado agora.';
export const CANNOT_REVIVE = 'Só o Refúgio recupera um Ecobeast sem HP.';
export const NO_EFFECT = 'Não teria efeito.';
export const STILL_STANDING = 'Ele ainda está de pé.';
export const CHOOSE_SKILL = 'Escolha uma Técnica.';

export interface UsableItem {
  healAmount: number | null;
  curesStatus: boolean;
  /** A porcentagem do HP máximo curada (new-items/01). */
  healPercent?: number | null;
  /** Levanta um caído com essa porcentagem do HP máximo (new-items/01). */
  revivePercent?: number | null;
  /** Enche o PP de uma Técnica (new-items/01). */
  restoresPp?: boolean;
}

export interface ItemTarget {
  currentHp: number;
  maxHp: number;
  hasStatus: boolean;
  /** A Técnica escolhida, para o Néctar. */
  skill?: { currentPp: number; maxPp: number } | null;
}

export interface ItemEffect {
  healed: number;
  curesStatus: boolean;
  revived?: true;
  ppRestored?: number;
}

export function isUsableOnCreature(item: UsableItem): boolean {
  return (
    item.healAmount !== null ||
    item.curesStatus ||
    (item.healPercent ?? null) !== null ||
    (item.revivePercent ?? null) !== null ||
    item.restoresPp === true
  );
}

export function resolveItem(
  item: UsableItem,
  target: ItemTarget,
): ItemEffect | { error: string } {
  if (!isUsableOnCreature(item)) return { error: CANNOT_USE };
  if ((item.revivePercent ?? null) !== null) return revive(item, target);
  if (item.restoresPp) return restorePp(target);
  if (target.currentHp === 0) return { error: CANNOT_REVIVE };

  const amount =
    item.healAmount ??
    (item.healPercent ? Math.ceil((target.maxHp * item.healPercent) / 100) : 0);
  const healed = Math.min(amount, target.maxHp - target.currentHp);
  const curesStatus = item.curesStatus && target.hasStatus;
  if (healed === 0 && !curesStatus) return { error: NO_EFFECT };
  return { healed, curesStatus };
}

function revive(
  item: UsableItem,
  target: ItemTarget,
): ItemEffect | { error: string } {
  if (target.currentHp > 0) return { error: STILL_STANDING };
  const healed = Math.max(
    1,
    Math.floor((target.maxHp * item.revivePercent!) / 100),
  );
  return { healed, curesStatus: target.hasStatus, revived: true };
}

function restorePp(target: ItemTarget): ItemEffect | { error: string } {
  if (!target.skill) return { error: CHOOSE_SKILL };
  const ppRestored = target.skill.maxPp - target.skill.currentPp;
  if (ppRestored <= 0) return { error: NO_EFFECT };
  return { healed: 0, curesStatus: false, ppRestored };
}
