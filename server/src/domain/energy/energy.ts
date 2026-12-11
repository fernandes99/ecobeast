/** Os números da energia (energy_rules, energy/01). */
export interface EnergyRules {
  maxEnergy: number;
  regenSeconds: number;
  battleCost: number;
  levelUpEnergy: number;
  refillEnergy: number;
  refillPearlPrice: number;
  energyCap: number;
}

/** O saldo guardado no jogador: `at` é a hora a partir da qual o tempo conta. */
export interface StoredEnergy {
  energy: number;
  at: Date;
}

export interface CurrentEnergy extends StoredEnergy {
  /** A hora do próximo ponto; nula com o saldo no máximo ou acima. */
  nextAt: Date | null;
}

/** O saldo agora, com os pontos que o tempo devolveu desde `at`. */
export function currentEnergy(
  stored: StoredEnergy,
  now: Date,
  rules: EnergyRules,
): CurrentEnergy {
  if (stored.energy >= rules.maxEnergy) {
    return { energy: stored.energy, at: now, nextAt: null };
  }
  const period = rules.regenSeconds * 1000;
  const elapsed = Math.max(0, now.getTime() - stored.at.getTime());
  const points = Math.floor(elapsed / period);
  const energy = Math.min(rules.maxEnergy, stored.energy + points);
  if (energy >= rules.maxEnergy) return { energy, at: now, nextAt: null };
  const at = new Date(stored.at.getTime() + points * period);
  return { energy, at, nextAt: new Date(at.getTime() + period) };
}

/**
 * O que gravar depois de somar `delta` (negativo para gastar) ao saldo de agora.
 * Quem cai do máximo para baixo dele começa a contar agora; quem já estava
 * abaixo guarda o pedaço de tempo que já tinha passado.
 */
export function changeEnergy(
  current: CurrentEnergy,
  delta: number,
  now: Date,
  rules: EnergyRules,
): CurrentEnergy {
  const energy = current.energy + delta;
  if (energy >= rules.maxEnergy) return { energy, at: now, nextAt: null };
  const at = current.energy >= rules.maxEnergy ? now : current.at;
  return {
    energy,
    at,
    nextAt: new Date(at.getTime() + rules.regenSeconds * 1000),
  };
}

/** Os pontos que `levels` níveis de Domador dão, sem passar do máximo nem baixar um saldo acima dele. */
export function levelUpGain(
  energy: number,
  levels: number,
  rules: EnergyRules,
): number {
  if (levels <= 0 || energy >= rules.maxEnergy) return 0;
  return Math.min(rules.maxEnergy, energy + levels * rules.levelUpEnergy) - energy;
}
