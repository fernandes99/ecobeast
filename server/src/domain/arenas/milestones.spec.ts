import { milestonesReached } from './milestones.js';

const MILESTONES = [
  { id: 3, badges: 9 },
  { id: 1, badges: 3 },
  { id: 2, badges: 6 },
];

describe('milestonesReached', () => {
  it('chegar a 3 insígnias dá o marco de 3', () => {
    expect(milestonesReached(2, 3, MILESTONES).map(({ id }) => id)).toEqual([
      1,
    ]);
  });

  it('pular de 2 para 7 dá o de 3 e o de 6, em ordem', () => {
    expect(milestonesReached(2, 7, MILESTONES).map(({ id }) => id)).toEqual([
      1, 2,
    ]);
  });

  it('sem insígnia nova, nenhum', () => {
    expect(milestonesReached(3, 3, MILESTONES)).toEqual([]);
  });
});
