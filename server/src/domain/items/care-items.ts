import type { Random } from '../battle/types.js';
import type { LearnsetEntry } from '../rules/creature-factory.js';
import { MAX_LEVEL } from '../rules/xp-curve.js';
import { NO_EFFECT } from './use-item.js';

export const MAX_TRAINING_POINTS = 252;
export const STAT_MAXED = 'Esse atributo já está no máximo.';
export const NOTHING_TO_REMEMBER = 'Ele não tem Técnica para lembrar.';
export const CHOOSE_STAT = 'Escolha um atributo.';
export const CHOOSE_REMEMBERED = 'Escolha uma Técnica para lembrar.';
export const CANNOT_REMEMBER = 'Ele não pode lembrar essa Técnica.';
export const CHOOSE_FORGET = 'Escolha a Técnica que ele vai esquecer.';
export const MAX_SKILLS = 3;

export const ALREADY_KNOWS = 'Ele já sabe esta Técnica.';
export const wrongElement = (element: string) =>
  `Só um Ecobeast de ${element} aprende esta Técnica.`;
export const STONE_NO_EFFECT = 'Esta Pedra não faz efeito nele.';
export const needsLevel = (level: number) =>
  `Ele ainda precisa de nível ${level}.`;
export const NEEDS_BOND = 'Ele ainda precisa de mais Vínculo.';

export interface CareItem {
  xpAmount?: number | null;
  trainingPoints?: number | null;
  rerollsTemperament?: boolean;
  relearnsSkill?: boolean;
  teachesSkillId?: number | null;
  /** Verdadeiro quando alguma evolução usa o item (as Pedras). */
  evolves?: boolean;
}

export function isCareItem(item: CareItem): boolean {
  return (
    (item.xpAmount ?? null) !== null ||
    (item.trainingPoints ?? null) !== null ||
    item.rerollsTemperament === true ||
    item.relearnsSkill === true ||
    (item.teachesSkillId ?? null) !== null ||
    item.evolves === true
  );
}

/** O Pergaminho: só quem tem o Elemento da Técnica e ainda não a sabe. */
export function scrollRefusal(
  skill: { id: number; elementId: number; elementName: string },
  creature: { elementIds: number[]; known: number[] },
): string | null {
  if (!creature.elementIds.includes(skill.elementId)) {
    return wrongElement(skill.elementName);
  }
  return creature.known.includes(skill.id) ? ALREADY_KNOWS : null;
}

export interface StoneEvolution {
  evolvedSpeciesId: number;
  minLevel: number | null;
  minBond: number | null;
}

/** A Pedra: a evolução da espécie com ela, com o nível e o Vínculo cumpridos. */
export function stoneEvolution(
  rule: StoneEvolution | undefined,
  creature: { level: number; bond: number },
): number | { error: string } {
  if (!rule) return { error: STONE_NO_EFFECT };
  if (rule.minLevel !== null && creature.level < rule.minLevel) {
    return { error: needsLevel(rule.minLevel) };
  }
  if (rule.minBond !== null && creature.bond < rule.minBond) {
    return { error: NEEDS_BOND };
  }
  return rule.evolvedSpeciesId;
}

export function xpCandyRefusal(level: number): string | null {
  return level >= MAX_LEVEL ? NO_EFFECT : null;
}

/** Os pontos de Treino depois dos Grãos, sem passar de 252. */
export function addTrainingPoints(
  current: number,
  amount: number,
): number | { error: string } {
  if (current >= MAX_TRAINING_POINTS) return { error: STAT_MAXED };
  return Math.min(MAX_TRAINING_POINTS, current + amount);
}

export function rerollTemperament(
  currentId: number,
  temperamentIds: number[],
  random: Random,
): number | { error: string } {
  const others = temperamentIds.filter((id) => id !== currentId);
  if (others.length === 0) return { error: NO_EFFECT };
  return others[Math.floor(random() * others.length)]!;
}

/** As Técnicas da espécie de nível até o atual que o Ecobeast não sabe mais. */
export function rememberableSkills(
  learnset: LearnsetEntry[],
  level: number,
  known: number[],
): number[] {
  return [
    ...new Set(
      learnset
        .filter(
          (entry) =>
            entry.method === 'level_up' &&
            entry.level !== null &&
            entry.level <= level &&
            !known.includes(entry.skillId),
        )
        .sort((a, b) => a.level! - b.level! || a.skillId - b.skillId)
        .map(({ skillId }) => skillId),
    ),
  ];
}

/**
 * A vaga onde a Técnica nova entra: a escolhida para esquecer, ou a primeira vaga
 * livre. Com as 3 vagas cheias, é preciso escolher.
 */
export function skillSlotFor(
  usedSlots: number[],
  forgetSlot: number | undefined,
): number | { error: string } {
  if (forgetSlot !== undefined) {
    if (forgetSlot < 1 || forgetSlot > MAX_SKILLS) {
      return { error: CHOOSE_FORGET };
    }
    return forgetSlot;
  }
  for (let slot = 1; slot <= MAX_SKILLS; slot += 1) {
    if (!usedSlots.includes(slot)) return slot;
  }
  return { error: CHOOSE_FORGET };
}

/** O HP atual quando o máximo muda: quem está de pé ganha ou perde a diferença. */
export function adjustedHp(
  currentHp: number,
  maxBefore: number,
  maxAfter: number,
): number {
  if (currentHp <= 0) return 0;
  return Math.min(maxAfter, Math.max(1, currentHp + maxAfter - maxBefore));
}
