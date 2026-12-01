import { trainersFirstText, trainersLeft } from './trainers-first.js';

describe('trainersLeft', () => {
  it('conta os de treino ainda não vencidos', () => {
    expect(trainersLeft([3, 4, 5], new Set([4]))).toBe(2);
  });

  it('sem Domadores de treino, nada falta', () => {
    expect(trainersLeft([], new Set())).toBe(0);
  });
});

describe('trainersFirstText', () => {
  it('fala no singular e no plural', () => {
    expect(trainersFirstText(1)).toBe(
      'Vença os Domadores da Arena antes: falta 1.',
    );
    expect(trainersFirstText(2)).toBe(
      'Vença os Domadores da Arena antes: faltam 2.',
    );
  });
});
