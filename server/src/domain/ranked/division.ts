/** Os degraus de cada divisão, do III (o primeiro) ao I (ranked-ladder/01). */
export const DIVISION_STEPS = 3;

export interface DivisionRow {
  id: number;
  minGlory: number;
  stepGlory: number;
  lossPercent: number;
}

export interface DivisionPlace {
  divisionId: number;
  /** 3 é o III, 1 é o I. */
  step: number;
  stepMin: number;
  /** A Glória do próximo degrau; nula no último degrau da última divisão. */
  nextGlory: number | null;
  lossPercent: number;
}

/** A divisão e o degrau de uma Glória; `divisions` vem ordenada por `minGlory`. */
export function divisionOf(
  glory: number,
  divisions: readonly DivisionRow[],
): DivisionPlace {
  let index = 0;
  for (let i = 0; i < divisions.length; i++) {
    if (divisions[i].minGlory <= glory) index = i;
  }
  const division = divisions[index];
  const climbed = Math.min(
    Math.floor(Math.max(glory - division.minGlory, 0) / division.stepGlory),
    DIVISION_STEPS - 1,
  );
  const stepMin = division.minGlory + climbed * division.stepGlory;
  const lastStep = climbed === DIVISION_STEPS - 1;
  const next = divisions[index + 1];
  return {
    divisionId: division.id,
    step: DIVISION_STEPS - climbed,
    stepMin,
    nextGlory: !lastStep
      ? stepMin + division.stepGlory
      : next
        ? next.minGlory
        : null,
    lossPercent: division.lossPercent,
  };
}
