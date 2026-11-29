import { badgeCase } from './badges.js';

const arena = (
  id: number,
  islandId: number,
  position: number,
  name = `Arena ${id}`,
) => ({
  id,
  islandId,
  position,
  name,
  badgeSlug: 'fire',
  badgeColor: '#E5534B',
});

const ISLANDS = [
  { id: 20, order: 2, name: 'Brisa', open: false },
  { id: 10, order: 1, name: 'Liora', open: true },
];

describe('badgeCase', () => {
  it('ordena pela ilha do Arquipélago e pela posição na ilha', () => {
    const list = badgeCase(
      [arena(3, 20, 1), arena(2, 10, 2), arena(1, 10, 1)],
      ISLANDS,
      new Set(),
    );
    expect(list.map(({ id }) => id)).toEqual([1, 2, 3]);
  });

  it('esconde o nome e a ilha das Arenas de ilha fechada', () => {
    const [open, closed] = badgeCase(
      [arena(1, 10, 1, 'Fogo'), arena(2, 20, 1, 'Gelo')],
      ISLANDS,
      new Set(),
    );
    expect(open).toMatchObject({ name: 'Fogo', islandName: 'Liora' });
    expect(closed).toMatchObject({ name: null, islandName: null });
  });

  it('marca as ganhas, mesmo numa ilha fechada', () => {
    const list = badgeCase(
      [arena(1, 10, 1), arena(2, 20, 1)],
      ISLANDS,
      new Set([2]),
    );
    expect(list.map(({ won }) => won)).toEqual([false, true]);
  });

  it('deixa de fora as Arenas de ilha fora do Arquipélago', () => {
    expect(badgeCase([arena(1, 99, 1)], ISLANDS, new Set())).toEqual([]);
  });
});
