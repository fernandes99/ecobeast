export const LEAGUE_BADGES = 12;
export const SECRET_SLOTS = 3;

export interface BadgeArena {
  id: number;
  islandId: number;
  position: number;
  name: string;
  badgeSlug: string;
  badgeColor: string;
}

export interface BadgeIsland {
  id: number;
  order: number;
  name: string;
  open: boolean;
}

export interface BadgeEntry {
  id: number;
  name: string | null;
  islandName: string | null;
  badgeSlug: string;
  badgeColor: string;
  won: boolean;
}

/** O Estojo de Insígnias (arenas-league/01): as Arenas do Arquipélago em ordem. */
export function badgeCase(
  arenas: readonly BadgeArena[],
  islands: readonly BadgeIsland[],
  won: ReadonlySet<number>,
): BadgeEntry[] {
  const byId = new Map(islands.map((island) => [island.id, island]));
  return arenas
    .filter(({ islandId }) => byId.has(islandId))
    .sort(
      (a, b) =>
        byId.get(a.islandId)!.order - byId.get(b.islandId)!.order ||
        a.position - b.position,
    )
    .map((arena) => {
      const island = byId.get(arena.islandId)!;
      return {
        id: arena.id,
        name: island.open ? arena.name : null,
        islandName: island.open ? island.name : null,
        badgeSlug: arena.badgeSlug,
        badgeColor: arena.badgeColor,
        won: won.has(arena.id),
      };
    });
}
