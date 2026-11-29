import { levelCapBlockers } from './level-cap.js';

const team = [
  { id: 'a', speciesId: 1, level: 30, fainted: false },
  { id: 'b', speciesId: 4, level: 31, fainted: true },
  { id: 'c', speciesId: 7, level: 40, fainted: false },
];

describe('levelCapBlockers', () => {
  it('sem nível máximo, ninguém barra', () => {
    expect(levelCapBlockers(team, null)).toEqual([]);
  });

  it('barra quem passa do máximo, desmaiado também, e o próprio máximo passa', () => {
    expect(levelCapBlockers(team, 30).map(({ id }) => id)).toEqual(['b', 'c']);
  });
});
