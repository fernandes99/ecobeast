# Area music: arquitetura

## As tabelas

| Tabela | Colunas | Regras |
| --- | --- | --- |
| `music_tracks` | `id`, `slug`, `name` | Catálogo. `slug` em `^[a-z0-9_]+$`, único, e o arquivo é `res://assets/music/<slug>.ogg`. `name` de 1 a 40 caracteres, mostrado no F2 |
| `island_area_tracks` | `area_id`, `music_track_id`, `position` | A lista de uma área de Ecobeasts. PK (`area_id`, `music_track_id`), `on delete cascade` na área e `restrict` na música. De 0 a 20 por área |
| `island_sound_areas` | `id`, `island_map_id`, `name`, `color_hex` | Uma área de música do rascunho ou da ilha publicada. `name` de 1 a 40, `color_hex` em `^#[0-9A-Fa-f]{6}$` (só para o editor). Até 100 por ilha |
| `island_sound_area_tracks` | `sound_area_id`, `music_track_id`, `position` | A lista de uma área de música, de 1 a 20 músicas |
| `island_tiles.sound_area_id` | FK nula para `island_sound_areas`, `on delete set null` | A área de música do hexágono |

A carga inicial de `music_tracks`: 1 `explore` (Explorar), 2 `town_1` (Cidade 1), 3 `town_2` (Cidade 2), 4 `calm_1` (Campo 1), 5 `calm_2` (Campo 2), 6 `danger_1` (Perigo 1) e 7 `danger_2` (Perigo 2). `music_tracks` entra em `CATALOG_TABLES`.

## O rascunho

- `DraftTile.sound?: number`, a `key` de uma área de música.
- `DraftArea.tracks?: number[]`, os ids de `music_tracks` em ordem, sem repetir.
- `IslandDraft.soundAreas?: DraftSoundArea[]`, com `{ key, name, colorHex, tracks }`.
- O `canonicalDraft` só põe `sound`, `tracks` e `soundAreas` quando há, para uma ilha sem música manter o hash de antes. As áreas de música são numeradas de novo de 1 em diante, como as de Ecobeasts.

## O mapa de Explorar numa ilha

O servidor resolve a lista de cada hexágono, e o jogo não precisa saber das áreas:

```json
"map": {
  "music": [{ "id": 1, "tracks": ["town_1", "town_2"] }],
  "tiles": [{ "q": 0, "r": 0, "...": "...", "music": 1 }]
}
```

- `music` lista só as listas usadas, com o `id` de 1 em diante e os slugs em ordem.
- O hexágono ganha `music` só quando tem lista: a da área de música; sem ela, a da área de Ecobeasts, se não for vazia.
- Duas áreas com a mesma lista (as mesmas músicas, na mesma ordem) viram o mesmo `id`.

## No jogo

- `Music.play_list(slugs: PackedStringArray)`: se já toca uma música desta lista, não faz nada; senão, troca suavemente para uma sorteada. Quando ela acaba, sorteia a próxima, sem repetir a anterior.
- A música da lista toca sem repetir sozinha (a cópia do stream fica com `loop = false`), para o fim dela puxar a próxima.
- `Music.play_explore()` continua para o mapa sorteado e para o hexágono sem lista.
- A tela Explorar confere a lista sempre que o Domador muda de hexágono e quando volta da luta.

## No F2

- O painel da área de Ecobeasts ganha a seção Músicas: as músicas do catálogo com uma caixa de marcar e o ▶ para ouvir.
- A ferramenta Música, ao lado da Área: a lista das áreas de música (nome, cor e músicas), pintar e apagar hexágonos, e uma camada nas Camadas que mostra as cores.
