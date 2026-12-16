import { describe, expect, it } from 'vitest';
import {
  FIRST_STEP_KINDS,
  firstStepProgress,
  usesBase,
} from './first-steps.js';

describe('firstStepProgress', () => {
  it('conta o que veio depois do base', () => {
    expect(firstStepProgress(5, 4, 2)).toBe(1);
  });

  it('para na meta', () => {
    expect(firstStepProgress(9, 1, 3)).toBe(3);
  });

  it('abaixo do base fica em 0', () => {
    expect(firstStepProgress(1, 3, 2)).toBe(0);
  });
});

describe('usesBase', () => {
  it('só o time de batalha conta o de agora', () => {
    expect(usesBase(FIRST_STEP_KINDS.ranked_team)).toBe(false);
    expect(usesBase(FIRST_STEP_KINDS.counter)).toBe(true);
    expect(usesBase(FIRST_STEP_KINDS.quests_claimed)).toBe(true);
    expect(usesBase(FIRST_STEP_KINDS.badges)).toBe(true);
  });
});
