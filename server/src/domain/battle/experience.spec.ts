import { awardXp, recordEntry } from './experience.js';
import { faintIfDown } from './status.js';
import {
  contextOf,
  ENEMY,
  eventsOf,
  makeCatalog,
  makeCombatant,
  makeState,
  PLAYER,
} from './testing.js';
import type { BattleState, Combatant } from './types.js';

const NILU = 4;
const catalog = makeCatalog({}, [], {}, {}, { [NILU]: 62 });

function fighter(overrides: Partial<Combatant> = {}): Combatant {
  return makeCombatant(overrides);
}

function wild(overrides: Partial<Combatant> = {}): Combatant {
  return makeCombatant({ creatureUid: null, speciesId: NILU, ...overrides });
}

function defeat(state: BattleState) {
  const turn = contextOf(state, catalog);
  turn.state.enemy.team[0]!.currentHp = 0;
  faintIfDown(turn, ENEMY);
  return turn;
}

function afterSwitch(first: Combatant, second: Combatant = fighter()) {
  return makeState([first, second], wild({ foughtBy: [0, 1] }), {
    player: { team: [first, second], activeIndices: [1] },
  });
}

describe('quem esteve em campo', () => {
  it('o inimigo que entra começa com quem está em campo do outro lado', () => {
    const turn = contextOf(makeState([fighter(), fighter()], wild()), catalog);
    turn.state.enemy.team[0]!.foughtBy = [];
    recordEntry(turn, ENEMY);
    expect(turn.state.enemy.team[0]!.foughtBy).toEqual([0]);
  });

  it('quem entra numa troca passa a contar, sem repetir', () => {
    const turn = contextOf(makeState([fighter(), fighter()], wild()), catalog);
    turn.state.player.activeIndices[0] = 1;
    recordEntry(turn, PLAYER);
    turn.state.player.activeIndices[0] = 0;
    recordEntry(turn, PLAYER);
    expect(turn.state.enemy.team[0]!.foughtBy).toEqual([0, 1]);
  });
});

describe('XP com a Fita do Aprendiz (held-items/01)', () => {
  const RIBBON = 19;
  const withRibbon = makeCatalog(
    {},
    [],
    { [RIBBON]: { healAmount: null, curesStatus: false, xpBoost: 1.05 } },
    {},
    { [NILU]: 62 },
  );

  function defeatWith(state: BattleState) {
    const turn = contextOf(state, withRibbon);
    turn.state.enemy.team[0]!.currentHp = 0;
    faintIfDown(turn, ENEMY);
    return turn;
  }

  it('quem segura a Fita ganha 5% a mais, arredondado para baixo', () => {
    const { events } = defeatWith(
      makeState(fighter({ heldItemId: RIBBON }), wild()),
    );
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 0, amount: 73 },
    ]);
  });

  it('sem item, a parte não muda', () => {
    const { events } = defeatWith(makeState(fighter(), wild()));
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 0, amount: 70 },
    ]);
  });

  it('de dois que dividem, só quem segura a Fita ganha a mais', () => {
    const { state, events } = defeatWith(
      afterSwitch(fighter({ heldItemId: RIBBON })),
    );
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 0, amount: 36 },
      { type: 'xp_gained', team_index: 1, amount: 35 },
    ]);
    expect(state.player.team.map((creature) => creature.xpEarned)).toEqual([
      36, 35,
    ]);
  });

  it('um item sem xp_boost não muda o XP', () => {
    const { events } = defeatWith(
      makeState(fighter({ heldItemId: 999 }), wild()),
    );
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 0, amount: 70 },
    ]);
  });
});

describe('XP ao derrubar o inimigo', () => {
  it('quem venceu sozinho recebe tudo, logo depois do desmaio', () => {
    const { state, events } = defeat(makeState(fighter(), wild()));
    expect(events).toEqual([
      { type: 'fainted', side: 'enemy', position: 0 },
      { type: 'xp_gained', team_index: 0, amount: 70 },
    ]);
    expect(state.player.team[0]!.xpEarned).toBe(70);
  });

  it('dois que entraram em campo dividem', () => {
    const { state, events } = defeat(afterSwitch(fighter()));
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 0, amount: 35 },
      { type: 'xp_gained', team_index: 1, amount: 35 },
    ]);
    expect(state.player.team.map((creature) => creature.xpEarned)).toEqual([
      35, 35,
    ]);
  });

  it('quem desmaiou fica de fora, e quem sobrou recebe tudo', () => {
    const { events } = defeat(afterSwitch(fighter({ currentHp: 0 })));
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 1, amount: 70 },
    ]);
  });

  it('quem nunca entrou em campo não recebe', () => {
    const { state, events } = defeat(makeState([fighter(), fighter()], wild()));
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 0, amount: 70 },
    ]);
    expect(state.player.team[1]!.xpEarned).toBe(0);
  });

  it('quem está no nível 100 não recebe nem conta na divisão', () => {
    const { events } = defeat(afterSwitch(fighter({ level: 100 })));
    expect(eventsOf(events, 'xp_gained')).toEqual([
      { type: 'xp_gained', team_index: 1, amount: 70 },
    ]);
  });

  it('sem ninguém para receber, não há evento', () => {
    const { events } = defeat(makeState(fighter({ level: 100 }), wild()));
    expect(eventsOf(events, 'xp_gained')).toEqual([]);
  });

  it('o XP bruto do inimigo soma mesmo sem ninguém para receber', () => {
    const turn = defeat(makeState(fighter({ level: 100 }), wild()));
    expect(turn.state.rawEnemyXp).toBe(70);
  });

  it('o XP bruto não divide entre quem recebe', () => {
    const turn = defeat(afterSwitch(fighter()));
    expect(turn.state.rawEnemyXp).toBe(70);
  });

  it('a luta sem recompensa não soma XP bruto', () => {
    const turn = defeat(makeState(fighter(), wild(), { noRewards: true }));
    expect(turn.state.rawEnemyXp).toBe(0);
  });

  it('o XP soma a cada inimigo derrubado', () => {
    const turn = contextOf(makeState(fighter(), [wild(), wild()]), catalog);
    for (const enemy of turn.state.enemy.team) {
      awardXp(turn, { ...enemy, foughtBy: [0] });
    }
    expect(turn.state.player.team[0]!.xpEarned).toBe(140);
  });

  it('o Incenso do Domador multiplica o XP ganho (new-items/06)', () => {
    const turn = defeat(
      makeState(fighter(), wild(), { tamerBoosts: { xp: 2, coins: 1 } }),
    );
    expect(turn.state.player.team[0]!.xpEarned).toBe(140);
    expect(turn.state.rawEnemyXp).toBe(70);
  });

  it('o do jogador que cai não dá XP', () => {
    const turn = contextOf(
      makeState(fighter({ currentHp: 0 }), wild()),
      catalog,
    );
    faintIfDown(turn, PLAYER);
    expect(eventsOf(turn.events, 'xp_gained')).toEqual([]);
  });
});
