import type { StatBlock } from '../rules/types.js';
import {
  arenaDifficulty,
  type Band,
  type RatedCreature,
} from './difficulty.js';

const BANDS: Band[] = [
  { slug: 'very_hard', name: 'Muito difícil', minRatio: 0, color: '#E5534B' },
  { slug: 'hard', name: 'Difícil', minRatio: 0.65, color: '#F28C38' },
  { slug: 'challenging', name: 'Desafiadora', minRatio: 0.8, color: '#F2B33D' },
  { slug: 'even', name: 'Equilibrada', minRatio: 0.95, color: '#0DA4F6' },
  { slug: 'easy', name: 'Fácil', minRatio: 1.25, color: '#68C661' },
];
const FIRE = 1;
const WATER = 2;
const NORMAL = 3;
const EFFICACY = new Map([
  [`${WATER}:${FIRE}`, 2],
  [`${FIRE}:${WATER}`, 0.5],
]);

function stats(value: number): StatBlock {
  return {
    hp: value,
    atk: value,
    def: value,
    sp_atk: value,
    sp_def: value,
    spd: value,
  } as StatBlock;
}

const mon = (
  value: number,
  elementIds = [NORMAL],
  fainted = false,
): RatedCreature => ({
  stats: stats(value),
  elementIds,
  fainted,
});

describe('arenaDifficulty', () => {
  it('equipes iguais são equilibradas', () => {
    expect(arenaDifficulty([mon(50)], [mon(50)], EFFICACY, BANDS).slug).toBe(
      'even',
    );
  });

  it('o dobro da força é fácil, e a metade é muito difícil', () => {
    expect(arenaDifficulty([mon(100)], [mon(50)], EFFICACY, BANDS).slug).toBe(
      'easy',
    );
    expect(arenaDifficulty([mon(25)], [mon(50)], EFFICACY, BANDS).slug).toBe(
      'very_hard',
    );
  });

  it('a vantagem de Elemento muda a faixa', () => {
    expect(
      arenaDifficulty([mon(50, [WATER])], [mon(50, [FIRE])], EFFICACY, BANDS)
        .slug,
    ).toBe('easy');
    expect(
      arenaDifficulty([mon(50, [FIRE])], [mon(50, [WATER])], EFFICACY, BANDS)
        .slug,
    ).toBe('very_hard');
  });

  it('com dois Elementos, vale o melhor do atacante', () => {
    expect(
      arenaDifficulty(
        [mon(50, [NORMAL, WATER])],
        [mon(50, [FIRE])],
        EFFICACY,
        BANDS,
      ).slug,
    ).toBe('easy');
  });

  it('só os N mais fortes de pé contam, com N do tamanho da equipe do Mestre', () => {
    expect(
      arenaDifficulty(
        [mon(10), mon(50), mon(10, [NORMAL], false)],
        [mon(50)],
        EFFICACY,
        BANDS,
      ).slug,
    ).toBe('even');
    expect(
      arenaDifficulty(
        [mon(200, [NORMAL], true), mon(50)],
        [mon(50)],
        EFFICACY,
        BANDS,
      ).slug,
    ).toBe('even');
  });

  it('sem ninguém de pé é muito difícil', () => {
    expect(
      arenaDifficulty([mon(90, [NORMAL], true)], [mon(50)], EFFICACY, BANDS)
        .slug,
    ).toBe('very_hard');
    expect(arenaDifficulty([], [mon(50)], EFFICACY, BANDS).slug).toBe(
      'very_hard',
    );
  });
});
