import { makeCombatant } from '../battle/testing.js';
import {
  borrowedCombatant,
  borrowedTeam,
  DEBUG_TEAM_UID,
  lentTeam,
  SKILL_TEST_UID,
} from './skill-test.js';

describe('Ecobeast emprestado da luta de teste (skill-test/01)', () => {
  const sorted = makeCombatant({
    creatureUid: null,
    skills: [
      { skillId: 1, currentPp: 35 },
      { skillId: 2, currentPp: 30 },
      { skillId: 3, currentPp: 25 },
    ],
  });

  it('põe a Técnica testada no 1º espaço, com o PP cheio, e as duas últimas sorteadas', () => {
    const borrowed = borrowedCombatant(sorted, { id: 9, maxPp: 15 });
    expect(borrowed.skills).toEqual([
      { skillId: 9, currentPp: 15 },
      { skillId: 2, currentPp: 30 },
      { skillId: 3, currentPp: 25 },
    ]);
    expect(borrowed.creatureUid).toBe(SKILL_TEST_UID);
  });

  it('não repete a Técnica testada quando ele já a sorteou', () => {
    const borrowed = borrowedCombatant(sorted, { id: 2, maxPp: 30 });
    expect(borrowed.skills.map(({ skillId }) => skillId)).toEqual([2, 1, 3]);
  });

  it('o time emprestado tem a Técnica em todos, cada um com o seu uid', () => {
    const team = borrowedTeam([sorted, sorted, sorted], { id: 9, maxPp: 15 });
    expect(team.map(({ creatureUid }) => creatureUid)).toEqual([
      `${SKILL_TEST_UID}-1`,
      `${SKILL_TEST_UID}-2`,
      `${SKILL_TEST_UID}-3`,
    ]);
    for (const creature of team) {
      expect(creature.skills[0]).toEqual({ skillId: 9, currentPp: 15 });
    }
  });

  it('não muda o Ecobeast sorteado', () => {
    borrowedCombatant(sorted, { id: 9, maxPp: 15 });
    expect(sorted.skills).toHaveLength(3);
    expect(sorted.creatureUid).toBeNull();
  });
});

describe('o lado emprestado da luta de teste do Hub (debug-panels/02)', () => {
  const sorted = makeCombatant({
    creatureUid: null,
    skills: [
      { skillId: 1, currentPp: 35 },
      { skillId: 2, currentPp: 30 },
    ],
  });

  it('cada um ganha o seu uid e fica com as Técnicas sorteadas', () => {
    const team = lentTeam([sorted, sorted]);
    expect(team.map(({ creatureUid }) => creatureUid)).toEqual([
      `${DEBUG_TEAM_UID}-1`,
      `${DEBUG_TEAM_UID}-2`,
    ]);
    expect(team[0]!.skills).toEqual(sorted.skills);
    expect(team[0]!.skills).not.toBe(sorted.skills);
    expect(sorted.creatureUid).toBeNull();
  });
});
