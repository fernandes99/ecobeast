import type { ClimateSlug } from './map-generator.js';

/** O `MAX_HEIGHT` do gerador, repetido porque o gerador importa as pedras, que importam isto. */
const PEAK_HEIGHT = 10;

/** O Pico nevado: o miolo de um maciço de Montanha, fora do clima Quente (more-zones/01). */
export function isSnowcap(height: number, climate: ClimateSlug): boolean {
  return height >= PEAK_HEIGHT && climate !== 'hot';
}
