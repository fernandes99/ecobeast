import { LEAGUE_SIZE } from './league.js';

/** O formulário da Arena da janela Arena / Liga do F2 (arena-editor/01). */
export interface ArenaForm {
  name: string;
  position: number;
  badgeSlug: string;
  badgeColor: string;
  levelCap: number | null;
  marks: { groundEffectId: number; count: number }[];
  bossNpcId: number;
}

export interface LeagueForm {
  name: string;
  requiredBadges: number;
  members: number[];
}

const NAME_MAX = 40;
const SLUG = /^[a-z0-9_]{1,40}$/;
const COLOR = /^#[0-9A-Fa-f]{6}$/;
const MAX_LEVEL = 100;
const MAX_MARK_COUNT = 12;

export function trimmedName(name: string): string {
  return name.trim().replace(/\s+/g, ' ');
}

const nameFits = (name: string): boolean => {
  const length = trimmedName(name).length;
  return length >= 1 && length <= NAME_MAX;
};

/** O que falta no formato da Arena, ou nulo; o que pede o banco fica no serviço. */
export function arenaFormError(form: ArenaForm): string | null {
  if (!nameFits(form.name)) {
    return 'O nome da Arena tem de ter de 1 a 40 letras.';
  }
  if (!Number.isInteger(form.position) || form.position < 1) {
    return 'A ordem na ilha começa em 1.';
  }
  if (!SLUG.test(form.badgeSlug)) return 'Símbolo inválido.';
  if (!COLOR.test(form.badgeColor)) return 'A cor tem de ser #RRGGBB.';
  if (
    form.levelCap !== null &&
    (!Number.isInteger(form.levelCap) ||
      form.levelCap < 1 ||
      form.levelCap > MAX_LEVEL)
  ) {
    return 'O nível máximo vai de 1 a 100.';
  }
  const effects = form.marks.map(({ groundEffectId }) => groundEffectId);
  if (new Set(effects).size !== effects.length) {
    return 'Cada marca entra uma vez só.';
  }
  if (
    form.marks.some(
      ({ count }) =>
        !Number.isInteger(count) || count < 1 || count > MAX_MARK_COUNT,
    )
  ) {
    return 'Cada marca vai de 1 a 12 casas.';
  }
  return null;
}

export function leagueFormError(form: LeagueForm): string | null {
  if (!nameFits(form.name)) {
    return 'O nome da Liga tem de ter de 1 a 40 letras.';
  }
  if (!Number.isInteger(form.requiredBadges) || form.requiredBadges < 1) {
    return 'A Liga pede pelo menos 1 insígnia.';
  }
  if (
    form.members.length !== LEAGUE_SIZE ||
    new Set(form.members).size !== LEAGUE_SIZE
  ) {
    return 'A Liga tem 4 Guardiões e o Campeão: escolha 5 NPCs diferentes.';
  }
  return null;
}

const plural = (count: number, one: string, many: string): string =>
  `${count} ${count === 1 ? one : many}`;

/** O aviso antes de apagar o que o jogador ganhou, ou nulo sem nada a perder. */
export function lossMessage(loss: {
  arenaWinners: number;
  leagueWins: number;
  leagueRuns: number;
}): string | null {
  const parts: string[] = [];
  if (loss.arenaWinners > 0) {
    parts.push(
      `Isso apaga a insígnia de ${plural(loss.arenaWinners, 'jogador', 'jogadores')}.`,
    );
  }
  if (loss.leagueWins > 0 || loss.leagueRuns > 0) {
    const pieces = [
      loss.leagueWins > 0 &&
        `${plural(loss.leagueWins, 'vitória', 'vitórias')} do Hall da Fama`,
      loss.leagueRuns > 0 && plural(loss.leagueRuns, 'tentativa', 'tentativas'),
    ].filter(Boolean);
    parts.push(`Isso apaga ${pieces.join(' e ')}.`);
  }
  return parts.length > 0 ? parts.join(' ') : null;
}
