import { describe, expect, it } from 'vitest';
import { canReachHostile, HOSTILE_REACH, markHostile } from './hostile.js';
import type { MapSpawn } from './spawns.js';

const spawn = (id: number, speciesId: number): MapSpawn => ({
  id,
  speciesId,
  level: 5,
  q: id,
  r: -id,
});

describe('markHostile', () => {
  it('marca só os spawns das espécies hostis, sem mudar os outros campos', () => {
    const marked = markHostile([spawn(1, 7), spawn(2, 9)], new Set([9]));
    expect(marked).toEqual([
      { ...spawn(1, 7), hostile: false },
      { ...spawn(2, 9), hostile: true },
    ]);
  });

  it('devolve cópias, sem mudar os spawns de entrada', () => {
    const original = spawn(1, 9);
    markHostile([original], new Set([9]));
    expect(original.hostile).toBeUndefined();
  });
});

describe('canReachHostile', () => {
  const home = { q: 0, r: 0 };

  it('aceita no hexágono de casa e a HOSTILE_REACH hexágonos', () => {
    expect(HOSTILE_REACH).toBe(7);
    expect(canReachHostile(home, home)).toBe(true);
    expect(canReachHostile(home, { q: 7, r: 0 })).toBe(true);
    expect(canReachHostile(home, { q: 3, r: 4 })).toBe(true);
  });

  it('recusa a 8 hexágonos', () => {
    expect(canReachHostile(home, { q: 8, r: 0 })).toBe(false);
    expect(canReachHostile(home, { q: -4, r: -4 })).toBe(false);
  });
});
