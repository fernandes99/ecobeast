import { hexKey } from '../exploration/hex.js';
import type { IslandDraft } from './island-draft.js';

export interface MusicList {
  id: number;
  tracks: string[];
}

/**
 * A lista de música de cada hexágono (area-music/01): a da área de música;
 * sem ela, a da área de Ecobeasts, se não for vazia. Listas iguais dividem o id.
 */
export function musicOfTiles(
  draft: IslandDraft,
  slugs: ReadonlyMap<number, string>,
): { lists: MusicList[]; byTile: Map<string, number> } {
  const soundTracks = new Map(
    (draft.soundAreas ?? []).map(({ key, tracks }) => [key, tracks]),
  );
  const areaTracks = new Map(
    draft.areas.map(({ key, tracks }) => [key, tracks ?? []]),
  );
  const lists: MusicList[] = [];
  const idOf = new Map<string, number>();
  const byTile = new Map<string, number>();
  const tiles = [...draft.tiles].sort((a, b) => a.r - b.r || a.q - b.q);
  for (const tile of tiles) {
    let ids =
      tile.sound === undefined ? undefined : soundTracks.get(tile.sound);
    if (!ids?.length && tile.area !== undefined)
      ids = areaTracks.get(tile.area);
    const tracks = (ids ?? [])
      .map((id) => slugs.get(id))
      .filter((slug): slug is string => slug !== undefined);
    if (tracks.length === 0) continue;
    const text = tracks.join(',');
    let id = idOf.get(text);
    if (id === undefined) {
      id = lists.length + 1;
      idOf.set(text, id);
      lists.push({ id, tracks });
    }
    byTile.set(hexKey(tile), id);
  }
  return { lists, byTile };
}
