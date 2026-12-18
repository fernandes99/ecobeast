import { combatantAt } from './field.js';
import type { BattleEvent, Combatant, Spot, TurnContext } from './types.js';

/** O Escudo (creature-roles/07): segura todo dano até quebrar, numa fração do HP máximo de quem recebe. */
export const SHIELD_EFFECT = 'shield';
/** Os escudos somam até esta fração do HP máximo. */
export const SHIELD_CAP = 0.5;

/** O que o evento de HP ganha quando o escudo segurou parte do dano. */
export type ShieldFields = { absorbed?: number; shield?: number };

export function shieldOf(creature: Combatant): number {
  return creature.shieldHp ?? 0;
}

export function shieldCap(creature: Combatant): number {
  return Math.floor(creature.stats.hp * SHIELD_CAP);
}

/** Dá o escudo da Técnica, somando ao que já tem até o teto. */
export function grantShield(
  context: TurnContext,
  spot: Spot,
  percent: number,
): void {
  const creature = combatantAt(context.state, spot);
  const room = shieldCap(creature) - shieldOf(creature);
  if (room <= 0) {
    context.events.push({ type: 'shield_full', ...spot });
    return;
  }
  const amount = Math.min(
    Math.max(1, Math.floor((creature.stats.hp * percent) / 100)),
    room,
  );
  creature.shieldHp = shieldOf(creature) + amount;
  context.events.push({
    type: 'shielded',
    ...spot,
    amount,
    shield: creature.shieldHp,
  });
}

/** Tira do escudo até `amount` e devolve quanto ele segurou. */
export function absorb(creature: Combatant, amount: number): number {
  const absorbed = Math.min(shieldOf(creature), amount);
  if (absorbed > 0) creature.shieldHp = shieldOf(creature) - absorbed;
  return absorbed;
}

/** O dano vai primeiro no escudo e o resto no HP; `amount` é o dano todo que de fato saiu. */
export function loseHp(
  creature: Combatant,
  damage: number,
): { amount: number; absorbed: number } {
  const absorbed = absorb(creature, damage);
  const lost = Math.min(damage - absorbed, creature.currentHp);
  creature.currentHp -= lost;
  return { amount: absorbed + lost, absorbed };
}

export function shieldFields(
  creature: Combatant,
  absorbed: number,
): ShieldFields {
  return absorbed > 0 ? { absorbed, shield: shieldOf(creature) } : {};
}

/** Depois do evento de HP: o escudo que chegou a 0 quebra. */
export function breakShield(
  events: BattleEvent[],
  spot: Spot,
  creature: Combatant,
  absorbed: number,
): void {
  if (absorbed > 0 && shieldOf(creature) === 0) {
    delete creature.shieldHp;
    events.push({ type: 'shield_broken', ...spot });
  }
}
