/** Quantos Domadores de treino da sala o Domador ainda não venceu (first-arenas/01). */
export function trainersLeft(
  trainerIds: readonly number[],
  wonIds: ReadonlySet<number>,
): number {
  return trainerIds.filter((id) => !wonIds.has(id)).length;
}

/** A recusa da luta contra o Mestre com Domadores de treino por vencer. */
export function trainersFirstText(left: number): string {
  return `Vença os Domadores da Arena antes: ${left === 1 ? 'falta 1' : `faltam ${left}`}.`;
}
