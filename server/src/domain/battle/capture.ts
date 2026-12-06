export const NOT_CAPTURABLE = 'Esse Ecobeast não pode ser capturado.';
export const TAMER_CREATURE =
  'Não dá para capturar o Ecobeast de outro Domador.';
export const WILD_ONLY_BERRY = 'Frutas só funcionam em Ecobeasts selvagens.';

const STATUS_BONUS: Record<string, number> = {
  sleep: 2.5,
  freeze: 2.5,
  paralysis: 1.5,
  burn: 1.5,
  poison: 1.5,
};

export interface CaptureInput {
  currentHp: number;
  maxHp: number;
  captureRate: number;
  captureBonus: number;
  statusSlug: string | null;
  /** O `capture_boost` da fruta que o selvagem comeu (berries/01); 1 sem fruta. */
  berryBoost?: number;
}

export function captureChance({
  currentHp,
  maxHp,
  captureRate,
  captureBonus,
  statusSlug,
  berryBoost = 1,
}: CaptureInput): number {
  const statusBonus = statusSlug ? (STATUS_BONUS[statusSlug] ?? 1) : 1;
  const hpShare = (3 * maxHp - 2 * currentHp) / (3 * maxHp);
  return Math.min(
    (hpShare * captureRate * captureBonus * statusBonus * berryBoost) / 100,
    1,
  );
}
