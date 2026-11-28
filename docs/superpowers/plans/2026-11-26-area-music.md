# Area music Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Listas de música por área nas ilhas (nas áreas de Ecobeasts e numa camada própria de áreas de música), escolhidas no F2 e tocadas em Explorar por sorteio, com troca suave entre listas.

**Architecture:** O catálogo `music_tracks` e as listas moram no banco com a ilha (rascunho e publicada). O servidor resolve a lista de cada hexágono e manda `map.music` + `tile.music` no mapa de Explorar; o autoload `Music` ganha `play_list`. O F2 edita as listas no painel da área e numa ferramenta nova, Música.

**Tech Stack:** NestJS + Prisma (Postgres), vitest e e2e; Godot 4.7 GDScript; Python (stdlib) + ffmpeg no `compose.py`.

**Spec:** `.specs/area-music/` (README, architecture, 01 a 04).

## Global Constraints

- Textos do jogador e mensagens de erro em pt-BR.
- Migration de SQL à mão em `server/prisma/migrations/20270225000000_area_music/migration.sql`; `npx prisma migrate deploy` só depois do "Aplicar" do dono. Os e2e que dependem da tabela nova rodam depois disso.
- Uma ilha sem música mantém o `content_hash` de antes: `sound`, `tracks` e `soundAreas` só entram no `canonicalDraft` quando há.
- Limites: até 20 músicas por lista, sem repetir; área de música com 1 a 20; área de Ecobeasts com 0 a 20; até 100 áreas de música por ilha; nome de 1 a 40; cor `^#[0-9A-Fa-f]{6}$`.
- Precedência no hexágono: área de música > lista não vazia da área de Ecobeasts > nada (`explore.ogg`).
- Carga de `music_tracks`: 1 `explore` "Explorar", 2 `town_1` "Cidade 1", 3 `town_2` "Cidade 2", 4 `calm_1` "Campo 1", 5 `calm_2` "Campo 2", 6 `danger_1` "Perigo 1", 7 `danger_2` "Perigo 2". Arquivo `res://assets/music/<slug>.ogg`.
- Troca suave de 1,5 s; nunca a mesma música duas vezes seguidas com 2 ou mais na lista.
- Poucos comentários no código. Pasta compartilhada: só os arquivos desta iniciativa entram no commit.

## Review Focus

- Hexágono com área de Ecobeasts de lista vazia e sem área de música: vem sem `music` (toca a `explore.ogg`).
- Duas áreas com a mesma lista na mesma ordem viram o mesmo `id` em `map.music`, e andar entre elas não reinicia a música.
- Lista com 1 música: quando acaba, toca a mesma de novo (não trava sem música).
- Apagar uma área de música no F2 deixa os hexágonos dela sem área de música, e o Ctrl+Z traz tudo de volta.
- Voltar da luta no mesmo hexágono não reinicia a música que já tocava da lista.

---

### Task 1: Catálogo e tabelas

**Files:**
- Create: `server/prisma/migrations/20270225000000_area_music/migration.sql`, `server/prisma/seed-data/music_tracks.json`
- Modify: `server/prisma/schema.prisma` (`MusicTrack`, `IslandAreaTrack`, `IslandSoundArea`, `IslandSoundAreaTrack`, `IslandTile.soundAreaId`), `server/src/catalog/catalog-tables.ts` (`table('music_tracks', 'musicTrack')`), `server/src/catalog/catalog-tables.spec.ts`

**Interfaces:**
- Produces: modelos Prisma `musicTrack`, `islandAreaTrack { areaId, musicTrackId, position }`, `islandSoundArea { id, islandMapId, name, colorHex }`, `islandSoundAreaTrack { soundAreaId, musicTrackId, position }`, `islandTile.soundAreaId`.

- [ ] Teste no `catalog-tables.spec.ts`: `music_tracks.json` tem os 7 ids/slugs da carga, cada slug com `client/assets/music/<slug>.ogg` existente (o teste das músicas novas fica `todo` até a Task 9, ou só confere `explore`).
- [ ] Migration com os CHECKs da architecture e o `INSERT` das 7 músicas; FKs: `island_area_tracks.area_id` cascade, `island_sound_areas.island_map_id` cascade, `island_sound_area_tracks.sound_area_id` cascade, `music_track_id` restrict, `island_tiles.sound_area_id` set null, com índices.
- [ ] `npx prisma generate` e `npx vitest run src/catalog/catalog-tables.spec.ts` passam.

### Task 2: O rascunho no domínio

**Files:** Modify `server/src/domain/islands/island-draft.ts`; Test `server/src/domain/islands/island-draft.spec.ts`

**Interfaces:**
- Produces: `DraftTile.sound?: number`; `DraftArea.tracks?: number[]`; `interface DraftSoundArea { key: number; name: string; colorHex: string; tracks: number[] }`; `IslandDraft.soundAreas?: DraftSoundArea[]`; `KnownIds.musicTrackIds: ReadonlySet<number>`; `MAX_AREA_TRACKS = 20`, `MAX_SOUND_AREAS = 100`.

- [ ] Testes: `draftError` devolve as mensagens para música inexistente, repetida, mais de 20, área de música sem música, nome/cor inválidos, mais de 100 áreas e `sound` sem área; `draftHash` de um rascunho sem música é igual ao de antes (o hash fixo de um rascunho do spec atual); com `soundAreas`, as keys renumeradas de 1.
- [ ] Implementar a validação em `draftError` e o `canonicalDraft` (tiles com `sound` renumerado; `areas[].tracks` só quando não vazio; `soundAreas` só quando há).
- [ ] `npx vitest run src/domain/islands` passa.

### Task 3: Rotas do editor e publicação

**Files:** Modify `server/src/editor/islands-editor.dto.ts` (`sound` no tile, `tracks` em `DraftAreaDto`, `DraftSoundAreaDto { key, name, color_hex, tracks }`, `sound_areas` opcional em `IslandDraftDto`), `server/src/editor/islands-editor.service.ts` (`toDraft`, `toDto`, `writeVersion`, `musicTrackIds` no `KnownIds`), `server/src/islands/islands.service.ts` (`readVersion`); Test `server/test/islands-editor.e2e-spec.ts`

- [ ] e2e: salvar rascunho com uma área de música (2 músicas) pintada em 2 hexágonos e uma área de Ecobeasts com `tracks: [4]`, ler de volta igual, publicar; erros do RF-02 dão 400 com a mensagem.
- [ ] `writeVersion` cria as áreas de música antes dos hexágonos (como as de Ecobeasts), com as músicas em `position`; `readVersion` lê e numera de novo.
- [ ] Unit tests passam; o e2e roda depois do "Aplicar".

### Task 4: A música no mapa de Explorar

**Files:** Create `server/src/domain/islands/area-music.ts` + `area-music.spec.ts`; Modify `server/src/exploration/exploration.service.ts`, `exploration.dto.ts` (`MapMusicDto { id, tracks: string[] }`, `MapTileDto.music?`); Test `server/test/exploration.e2e-spec.ts`

**Interfaces:**
- Produces: `musicOfTiles(draft: IslandDraft, slugs: ReadonlyMap<number, string>): { lists: { id: number; tracks: string[] }[]; byTile: Map<string, number> }` (chave `hexKey`).

- [ ] Testes: precedência (área de música > área de Ecobeasts com lista > nada), lista vazia não conta, listas iguais dividem o id, ids de 1 em diante na ordem de primeira aparição por (r, q).
- [ ] O serviço lê os slugs de `music_tracks` e põe `music` no mapa e nos hexágonos; o mapa sorteado não muda.
- [ ] `npx vitest run src/domain/islands/area-music.spec.ts` passa; e2e depois do "Aplicar".

### Task 5: O catálogo no jogo

**Files:** Modify `client/core/data/catalog_schema.gd` (`music_tracks`: id, slug, name), `client/core/data/catalog.gd` (`music_tracks() -> Array[Dictionary]`, `music_track(id) -> Dictionary`), `client/core/autoload/game_data.gd` (os mesmos), `client/core/data/catalog_validator.gd` (`_check_music`: existe `explore`)

- [ ] `godot --headless --path client --quit-after 120` sem erro de script, com a API local.

### Task 6: Tocar em Explorar

**Files:** Modify `client/core/autoload/music.gd`, `client/domain/models/hex_tile.gd` ou `exploration_map.gd` (`music_lists: Dictionary[int, PackedStringArray]`, `music_of(coord) -> PackedStringArray`), `client/screens/exploration/exploration_screen.gd`

**Interfaces:**
- Produces: `Music.play_list(slugs: PackedStringArray) -> void`, `Music.CROSSFADE := 1.5`.

- [ ] `play_list`: carrega `res://assets/music/<slug>.ogg` (pula o que falta com `push_warning`), duplica o stream com `loop = false`, sorteia sem repetir a anterior, troca suave com dois `AudioStreamPlayer` no barramento `Music`, e no `finished` sorteia a próxima. Lista vazia ou sem arquivo cai no `play_explore`. `play_explore` também passa a trocar suave quando vem de uma lista.
- [ ] Explorar: `_update_music()` chamado em `_begin`, na mudança de `_player_coord` (o passo e o teleporte) e no `_on_visibility_changed` (no lugar do `Music.play_explore(...)`).
- [ ] Cena temporária sem janela: `play_list(["explore"])` toca; trocar de lista troca o stream; `--quit-after` sem erro.

### Task 7: Músicas no painel da área (F2)

**Files:** Create `client/tools/map_editor/track_picker.gd` (`class_name TrackPicker extends VBoxContainer`, `signal changed(tracks: Array[int])`, `set_tracks(tracks: Array)`, ▶ por linha tocando num `AudioStreamPlayer` próprio no barramento `Music`, `stop_preview()`); Modify `client/tools/map_editor/island_draft.gd` (`tile_sounds: Dictionary[Vector2i, int]`, `sound_areas: Array`, `from_dict`/`to_dict`, `snapshot`/`restore` com o 8º campo, `remove_tile`, `sound_area_by_key`, `next_sound_area_key`, `sound_area_tile_counts`), `area_panel.gd` (seção Músicas com o `TrackPicker`, mudança no desfazer como as outras da área)

- [ ] `to_dict` só manda `sound_areas` e `tracks` quando há; o `snapshot` antigo de 7 campos continua aceito no `restore`.
- [ ] Headless sem erro; no F2, marcar músicas numa área e salvar volta marcado.

### Task 8: Ferramenta Música e camada (F2)

**Files:** Create `client/tools/map_editor/sound_area_panel.gd` (como o `AreaPanel`: lista, nome, cor, `TrackPicker`, Nova e Apagar), `client/tools/map_editor/icons/music.svg`; Modify `editor_tools.gd` (`Tool.MUSIC` no fim do enum, ícone, grupo Jogo depois de `AREA`, pintar/apagar em `tile_sounds`, mensagem sem área escolhida), `editor_history.gd` (`sound_areas_before/after` no `Step`), `editor_canvas.gd` (camada `_sound_layer` com a cor da área de música), `map_editor.gd` (check "Música" nas Camadas, confirmação de apagar)

- [ ] Headless sem erro; pintar, apagar, Ctrl+Z e a camada funcionando no F2.

### Task 9: As 6 músicas

**Files:** Modify `client/assets/music/compose.py` (6 funções `town_1()` … `danger_2()` com `Song(..., loop=False)`, de 60 a 90 s, terminando em cadência); Create os 6 `.ogg` e os `.import` (`loop=false`)

- [ ] `python client/assets/music/compose.py` escreve as 6 sem mudar as 4 de antes (mesmos bytes); `godot --headless --path client --import` gera os `.import`; o teste da Task 1 confere os 7 arquivos.

### Task 10: Specs e registros

**Files:** `.specs/area-music/*` (status e verificação), `.specs/README.md`, `.specs/roadmap.md`, `.specs/game-data/architecture.md`, `CLAUDE.md` (o parágrafo da iniciativa), `server/test/database.e2e-spec.ts` se contar tabelas.

- [ ] Suíte unitária do servidor passa; headless do cliente sem erro de script.
