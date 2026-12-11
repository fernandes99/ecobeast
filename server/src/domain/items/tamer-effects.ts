export const TAMER_EFFECT_MAX_MINUTES = 120;
export const EFFECT_MAXED = 'O efeito já está no máximo.';
const MINUTE_MS = 60_000;

export interface ActiveEffect {
  value: number;
  endsAt: Date;
}

export interface TamerItem {
  tamerEffectId?: number | null;
  effectMinutes?: number | null;
  effectValue?: number | null;
}

export function isTamerItem(item: TamerItem): boolean {
  return (item.tamerEffectId ?? null) !== null;
}

export function isActive(effect: ActiveEffect, now: Date): boolean {
  return effect.endsAt.getTime() > now.getTime();
}

/**
 * O efeito depois de usar o item: soma os minutos ao que falta, até 2 horas a
 * partir de agora, e fica com o maior valor. Com as 2 horas cheias, recusa.
 */
export function extendEffect(
  current: ActiveEffect | null,
  minutes: number,
  value: number,
  now: Date,
): ActiveEffect | { error: string } {
  const active = current && isActive(current, now) ? current : null;
  const left = active ? active.endsAt.getTime() - now.getTime() : 0;
  const max = TAMER_EFFECT_MAX_MINUTES * MINUTE_MS;
  if (left >= max) return { error: EFFECT_MAXED };
  return {
    value: Math.max(value, active?.value ?? 0),
    endsAt: new Date(now.getTime() + Math.min(max, left + minutes * MINUTE_MS)),
  };
}

/** O multiplicador de um efeito na conta da luta: 1 sem ele ou vencido. */
export function boostOf(effect: ActiveEffect | undefined, now: Date): number {
  return effect && isActive(effect, now) ? effect.value : 1;
}
