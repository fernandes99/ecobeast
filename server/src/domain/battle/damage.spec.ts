import { calculateDamage, rollDamageFactor, typeMultiplier } from './damage.js';
import {
  always,
  INSTINCT,
  FIRE,
  FLORA,
  makeCatalog,
  makeCombatant,
  makeSkill,
  WATER,
} from './testing.js';
import type { Combatant } from './types.js';

const NO_CATALOG = makeCatalog();

function damage(
  options: {
    attacker?: Partial<Combatant>;
    defender?: Partial<Combatant>;
    skill?: Parameters<typeof makeSkill>[0];
    catalog?: typeof NO_CATALOG;
    isCritical?: boolean;
    randomFactor?: number;
  } = {},
): number {
  return calculateDamage({
    attacker: makeCombatant(options.attacker),
    defender: makeCombatant({ elementIds: [FLORA], ...options.defender }),
    skill: makeSkill(options.skill),
    catalog: options.catalog ?? NO_CATALOG,
    isCritical: options.isCritical ?? false,
    randomFactor: options.randomFactor ?? 1,
  });
}

describe('rollDamageFactor', () => {
  it('fica entre 0,85 e 1', () => {
    expect(rollDamageFactor(always(0))).toBe(0.85);
    expect(rollDamageFactor(always(0.5))).toBeCloseTo(0.925);
    expect(rollDamageFactor(always(0.999999))).toBeLessThan(1);
  });
});

describe('typeMultiplier', () => {
  const catalog = makeCatalog({ '1:3': 2, '1:2': 0.5, '4:5': 0 });

  it('par sem linha vale 1', () => {
    expect(typeMultiplier(INSTINCT, [FLORA], catalog)).toBe(1);
  });

  it('multiplica os dois Elementos do defensor', () => {
    expect(typeMultiplier(FIRE, [FLORA, WATER], catalog)).toBe(1);
    expect(typeMultiplier(FIRE, [FLORA, FLORA], catalog)).toBe(4);
  });

  it('sem Elemento, vale 1', () => {
    expect(typeMultiplier(null, [FLORA], catalog)).toBe(1);
  });
});

describe('calculateDamage', () => {
  it('Arranhão de um Ruvo nível 5 causa 5', () => {
    expect(damage()).toBe(5);
  });

  it('com STAB, causa 8', () => {
    expect(damage({ attacker: { elementIds: [INSTINCT] } })).toBe(8);
  });

  it('com Tipo 2, causa 11', () => {
    const catalog = makeCatalog({ '13:3': 2 });
    expect(damage({ catalog })).toBe(11);
  });

  it('com Aleatório 0,85, causa 4', () => {
    expect(damage({ randomFactor: 0.85 })).toBe(4);
  });

  it('crítico multiplica por 1,5', () => {
    expect(damage({ isCritical: true })).toBe(8);
  });

  it('especial usa Atq.E e Def.E', () => {
    const stats = { hp: 19, atk: 1, def: 200, sp_atk: 10, sp_def: 9, spd: 11 };
    expect(
      damage({
        attacker: { stats },
        defender: { stats },
        skill: { category: 'special' },
      }),
    ).toBe(5);
  });

  it('considera os estágios', () => {
    const attacker = makeCombatant();
    attacker.stages.atk = 2;
    expect(damage({ attacker })).toBe(9);
  });

  it('crítico ignora estágio negativo do atacante', () => {
    const attacker = makeCombatant();
    attacker.stages.atk = -6;
    expect(damage({ attacker, isCritical: true })).toBe(8);
  });

  it('crítico ignora estágio positivo do defensor', () => {
    const defender = makeCombatant({ elementIds: [FLORA] });
    defender.stages.def = 6;
    expect(damage({ defender, isCritical: true })).toBe(8);
  });

  it('crítico mantém estágio positivo do atacante', () => {
    const attacker = makeCombatant();
    attacker.stages.atk = 2;
    expect(damage({ attacker, isCritical: true })).toBe(13);
  });

  it('Queimado causa metade com Técnica física', () => {
    expect(damage({ attacker: { statusSlug: 'burn' } })).toBe(2);
  });

  it('Queimado causa o normal com Técnica especial', () => {
    const stats = { hp: 19, atk: 10, def: 9, sp_atk: 10, sp_def: 9, spd: 11 };
    expect(
      damage({
        attacker: { statusSlug: 'burn', stats },
        defender: { stats },
        skill: { category: 'special' },
      }),
    ).toBe(5);
  });

  describe('Fúrias', () => {
    const fury = {
      traitSlug: 'blazing_fury',
      stats: { hp: 21, atk: 10, def: 9, sp_atk: 10, sp_def: 9, spd: 11 },
    };
    const fire = { elementId: FIRE, elementSlug: 'fire' };

    it('vale com o HP exatamente em 1/3', () => {
      expect(damage({ attacker: { ...fury, currentHp: 7 }, skill: fire })).toBe(
        12,
      );
    });

    it('não vale com um HP acima', () => {
      expect(damage({ attacker: { ...fury, currentHp: 8 }, skill: fire })).toBe(
        8,
      );
    });

    it('só vale no Elemento do Traço', () => {
      expect(damage({ attacker: { ...fury, currentHp: 7 } })).toBe(5);
    });

    it.each([
      ['tidal_fury', WATER, 'water'],
      ['rooted_fury', FLORA, 'flora'],
    ])('%s vale no seu Elemento', (traitSlug, elementId, elementSlug) => {
      expect(
        damage({
          attacker: { ...fury, traitSlug, elementIds: [], currentHp: 7 },
          skill: { elementId, elementSlug },
        }),
      ).toBe(8);
    });
  });

  it('Tipo 0 causa 0', () => {
    const catalog = makeCatalog({ '13:3': 0 });
    expect(damage({ catalog })).toBe(0);
  });

  it('o mínimo é 1 quando há efetividade', () => {
    const catalog = makeCatalog({ '13:3': 0.25 });
    const attacker = makeCombatant({ statusSlug: 'burn' });
    expect(damage({ attacker, catalog })).toBe(1);
  });

  it('não altera o que recebe', () => {
    const attacker = makeCombatant();
    const copy = structuredClone(attacker);
    damage({ attacker });
    expect(attacker).toEqual(copy);
  });
});

describe('Encharcado (field-effects/01)', () => {
  const VOLT = 4;
  const volt = { elementId: VOLT, elementSlug: 'volt', power: 80 };
  const fire = { elementId: FIRE, elementSlug: 'fire', power: 80 };
  const big = {
    stats: { hp: 200, atk: 100, def: 50, sp_atk: 100, sp_def: 50, spd: 50 },
    level: 50,
    elementIds: [WATER],
  };

  it('o Volt tira 1,5x num encharcado', () => {
    const dry = damage({ skill: volt, attacker: big, defender: big });
    const wet = damage({
      skill: volt,
      attacker: big,
      defender: { ...big, soakedTurns: 2 },
    });
    expect(Math.abs(wet - dry * 1.5)).toBeLessThan(2);
  });

  it('o Fogo tira metade num encharcado', () => {
    const dry = damage({ skill: fire, attacker: big, defender: big });
    const wet = damage({
      skill: fire,
      attacker: big,
      defender: { ...big, soakedTurns: 2 },
    });
    expect(Math.abs(wet - dry * 0.5)).toBeLessThan(1);
  });

  it('as outras Técnicas não mudam', () => {
    expect(
      damage({ attacker: big, defender: { ...big, soakedTurns: 2 } }),
    ).toBe(damage({ attacker: big, defender: big }));
  });
});

describe('o tempo da luta (weather/04)', () => {
  const big = {
    stats: { hp: 200, atk: 100, def: 50, sp_atk: 100, sp_def: 50, spd: 50 },
    level: 50,
    elementIds: [INSTINCT],
  };
  const water = { elementId: WATER, elementSlug: 'water', power: 80 };
  const rain = {
    ...makeCatalog(),
    weather: { id: 4, elementId: WATER, bonusPercent: 5 },
  };

  it('a Técnica do Elemento do tempo tira 5% a mais', () => {
    const dry = damage({
      skill: water,
      attacker: big,
      defender: big,
      randomFactor: 1,
    });
    const wet = damage({
      skill: water,
      attacker: big,
      defender: big,
      catalog: rain,
      randomFactor: 1,
    });
    expect(wet).toBeGreaterThan(dry);
    expect(Math.abs(wet - dry * 1.05)).toBeLessThan(1);
  });

  it('as Técnicas de outro Elemento e sem Elemento não mudam', () => {
    expect(damage({ attacker: big, defender: big, catalog: rain })).toBe(
      damage({ attacker: big, defender: big }),
    );
    const plain = { elementId: null, elementSlug: null, power: 80 };
    expect(
      damage({ skill: plain, attacker: big, defender: big, catalog: rain }),
    ).toBe(damage({ skill: plain, attacker: big, defender: big }));
  });

  it('sem tempo, ou com tempo sem Elemento, vale 1', () => {
    const cloudy = {
      ...makeCatalog(),
      weather: { id: 2, elementId: null, bonusPercent: 0 },
    };
    expect(
      damage({ skill: water, attacker: big, defender: big, catalog: cloudy }),
    ).toBe(damage({ skill: water, attacker: big, defender: big }));
  });
});
