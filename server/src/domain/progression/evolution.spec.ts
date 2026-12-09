import {
  type EvolutionRule,
  evolutionOffer,
  evolvedTraitId,
  type SpeciesTraitRow,
} from './evolution.js';

const RUVO = 1;
const RUVAK = 2;

const rules: EvolutionRule[] = [
  {
    id: 1,
    speciesId: RUVO,
    evolvedSpeciesId: RUVAK,
    trigger: 'level',
    minLevel: 16,
  },
  {
    id: 2,
    speciesId: RUVAK,
    evolvedSpeciesId: 3,
    trigger: 'level',
    minLevel: 36,
  },
  { id: 3, speciesId: 7, evolvedSpeciesId: 8, trigger: 'item', minLevel: null },
];

describe('evolutionOffer', () => {
  it('oferece ao chegar ao nível mínimo', () => {
    expect(evolutionOffer(RUVO, 15, 16, rules, 'day')).toBe(RUVAK);
  });

  it('oferece de novo a quem já passou do nível e subiu outra vez', () => {
    expect(evolutionOffer(RUVO, 17, 18, rules, 'day')).toBe(RUVAK);
  });

  it('não oferece abaixo do nível mínimo', () => {
    expect(evolutionOffer(RUVO, 14, 15, rules, 'day')).toBeNull();
  });

  it('não oferece sem subir de nível', () => {
    expect(evolutionOffer(RUVO, 20, 20, rules, 'day')).toBeNull();
  });

  it('só olha o gatilho de nível', () => {
    expect(evolutionOffer(7, 1, 50, rules, 'day')).toBeNull();
  });

  it('com duas regras, vale a de menor id', () => {
    const twoWays: EvolutionRule[] = [
      {
        id: 9,
        speciesId: RUVO,
        evolvedSpeciesId: 5,
        trigger: 'level',
        minLevel: 10,
      },
      ...rules,
    ];
    expect(evolutionOffer(RUVO, 15, 16, twoWays, 'day')).toBe(RUVAK);
  });

  describe('por horário', () => {
    const MANTORN = 26;
    const branched: EvolutionRule[] = [
      {
        id: 58,
        speciesId: MANTORN,
        evolvedSpeciesId: 27,
        trigger: 'time_of_day',
        minLevel: 36,
        timeOfDay: 'day',
      },
      {
        id: 59,
        speciesId: MANTORN,
        evolvedSpeciesId: 28,
        trigger: 'time_of_day',
        minLevel: 36,
        timeOfDay: 'night',
      },
    ];

    it('de dia, oferece a regra do dia', () => {
      expect(evolutionOffer(MANTORN, 35, 36, branched, 'day')).toBe(27);
    });

    it('à noite, oferece a regra da noite', () => {
      expect(evolutionOffer(MANTORN, 35, 36, branched, 'night')).toBe(28);
    });

    it('não oferece abaixo do nível mínimo', () => {
      expect(evolutionOffer(MANTORN, 34, 35, branched, 'day')).toBeNull();
    });

    it('sem nível mínimo, vale em qualquer nível', () => {
      const anyLevel: EvolutionRule[] = [{ ...branched[1]!, minLevel: null }];
      expect(evolutionOffer(MANTORN, 1, 2, anyLevel, 'night')).toBe(28);
      expect(evolutionOffer(MANTORN, 1, 2, anyLevel, 'day')).toBeNull();
    });

    it('com a regra de nível e a de horário, vale a de menor id', () => {
      const mixed: EvolutionRule[] = [
        ...branched,
        {
          id: 60,
          speciesId: MANTORN,
          evolvedSpeciesId: 99,
          trigger: 'level',
          minLevel: 30,
        },
      ];
      expect(evolutionOffer(MANTORN, 35, 36, mixed, 'night')).toBe(28);
    });
  });

  describe('por Vínculo', () => {
    const HUSHLING = 15;
    const SNEKIT = 23;
    const bonded: EvolutionRule[] = [
      {
        id: 48,
        speciesId: HUSHLING,
        evolvedSpeciesId: 16,
        trigger: 'bond',
        minLevel: null,
        minBond: 220,
      },
      {
        id: 56,
        speciesId: SNEKIT,
        evolvedSpeciesId: 24,
        trigger: 'bond',
        minLevel: 32,
        minBond: 220,
      },
    ];

    it('o Hushling evolui ao subir de nível com 220', () => {
      expect(evolutionOffer(HUSHLING, 10, 11, bonded, 'day', 220)).toBe(16);
    });

    it('o Hushling não evolui com 220 sem subir de nível', () => {
      expect(evolutionOffer(HUSHLING, 11, 11, bonded, 'day', 220)).toBeNull();
    });

    it('o Hushling não evolui com 219', () => {
      expect(evolutionOffer(HUSHLING, 10, 11, bonded, 'day', 219)).toBeNull();
    });

    it('o Snekit não evolui no nível 31 com 255', () => {
      expect(evolutionOffer(SNEKIT, 30, 31, bonded, 'day', 255)).toBeNull();
    });

    it('o Snekit não evolui no nível 32 com 219', () => {
      expect(evolutionOffer(SNEKIT, 31, 32, bonded, 'day', 219)).toBeNull();
    });

    it('o Snekit evolui no nível 32 com 220', () => {
      expect(evolutionOffer(SNEKIT, 31, 32, bonded, 'night', 220)).toBe(24);
    });

    it('sem o Vínculo informado, não evolui', () => {
      expect(evolutionOffer(SNEKIT, 31, 32, bonded, 'day')).toBeNull();
    });

    it('as regras de nível continuam iguais com o Vínculo informado', () => {
      expect(evolutionOffer(RUVO, 15, 16, rules, 'day', 0)).toBe(RUVAK);
    });
  });
});

describe('evolvedTraitId', () => {
  const ruvo: SpeciesTraitRow[] = [
    { traitId: 10, slot: 1, isHidden: false },
    { traitId: 11, slot: 2, isHidden: false },
    { traitId: 12, slot: 3, isHidden: true },
  ];
  const ruvak: SpeciesTraitRow[] = [
    { traitId: 20, slot: 1, isHidden: false },
    { traitId: 21, slot: 2, isHidden: false },
    { traitId: 22, slot: 3, isHidden: true },
  ];

  it('vai para o mesmo slot da espécie nova', () => {
    expect(evolvedTraitId(11, ruvo, ruvak)).toBe(21);
    expect(evolvedTraitId(12, ruvo, ruvak)).toBe(22);
  });

  it('sem o slot equivalente, vai para o de slot 1 não oculto', () => {
    expect(evolvedTraitId(11, ruvo, [ruvak[0]!])).toBe(20);
  });

  it('sem o slot equivalente nem o slot 1, vai para o primeiro não oculto', () => {
    const onlySlot2 = [{ traitId: 30, slot: 2, isHidden: false }];
    expect(evolvedTraitId(12, ruvo, onlySlot2)).toBe(30);
  });

  it('sem Traço nenhum na espécie nova, mantém o atual', () => {
    expect(evolvedTraitId(10, ruvo, [])).toBe(10);
  });
});
