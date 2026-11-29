# arena-editor Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** O dono marca, pelo F2, o prédio com sala como Arena, Liga ou nada, com a insígnia, a regra da casa, o Mestre, os 5 da Liga e a equipe de cada NPC da sala.

**Architecture:** Duas rotas novas do editor (`GET`/`PUT /v1/editor/islands/:islandId/venues/:interiorId`) num `VenuesEditorService`, com as regras puras do corpo em `src/domain/arenas/venue.ts`; a janela `VenueWindow` do F2 abre pelo painel da peça e reaproveita a `TamerWindow` para cada NPC da sala.

**Tech Stack:** NestJS 12 + Prisma 7 (Postgres), Vitest + supertest; Godot 4.7 GDScript.

**Spec:** `.specs/arena-editor/README.md`, `01-venue-api.md`, `02-venue-window.md`

## Global Constraints

- Textos em pt-BR; nada de termos do Pokémon (Arena, Insígnia, Mestre, Guardião, Campeão, Liga).
- Rotas sob `/v1/editor`, com `@UseGuards(AuthGuard, EditorGuard)`, documentadas no OpenAPI em pt-BR; respostas em `snake_case`.
- Regras puras em `src/domain/`, sem Nest nem Prisma, com testes de unidade.
- Nenhuma migration: as tabelas já existem (`arenas`, `arena_marks`, `leagues`, `league_members`, `tamers`).
- Limites do banco: `arenas.name` 1–40; `position` > 0 e única na ilha; `badge_slug` `^[a-z0-9_]{1,40}$`; `badge_color` `^#[0-9A-Fa-f]{6}$`; `level_cap` nulo ou 1–100; `arena_marks.count` 1–12; `leagues.name` 1–40; `required_badges` > 0; `league_members.position` 1–5.
- Os e2e que gravam no catálogo entram no grupo `e2e-catalog-writers` (`server/vitest.config.e2e.ts`, lista `CATALOG_WRITERS`), usam uma faixa própria de `archipelago_order` (**970_000**) e criam a Liga de teste com id negativo, para vir antes da do dono.
- Cliente: GDScript tipado, poucos comentários, cores pelo `UiPalette` (a cor da insígnia vem do dono), `class_name` novo pede `godot --editor --quit` antes da conferência sem janela; executável `C:\Godot\Godot_v4.7.2-stable_win64_console.exe`.
- Pasta dividida com outras sessões: nada de commit sem o dono pedir; no fim, só os arquivos desta iniciativa.
- Reuso das mensagens que já existem: `ISLAND_NOT_FOUND` ("Ilha não encontrada.", `src/islands/islands.service.ts`) e `EDITOR_INTERIOR_NOT_FOUND` ("Interior não encontrado.", `src/editor/interiors-editor.service.ts`). A spec 01 diz "Sala não encontrada.": troque o texto da spec para "Interior não encontrado." na Task 2.

## Review Focus

- A sala aberta por prédios de duas ilhas: a Arena é da ilha aberta (`arenas` por `island_id` + `interior_id`), a Liga é da sala; o GET de cada ilha mostra só a Arena dela. Teste na Task 2.
- Mudar de Arena para Liga numa sala cuja Arena não tem insígnias ganhas grava sem pedir `confirm_loss`; com insígnias, pede. Teste na Task 2.
- O PUT que falha no meio (por exemplo, o Mestre de outra Arena) não deixa nada gravado: tudo numa `$transaction`. Teste na Task 2 (a Arena de antes continua igual depois do 409).
- O GET de uma sala cujo NPC foi tirado da sala depois de virar Mestre: o `boss_npc_id` vem, mas o NPC não está em `npcs`; a janela mostra o Mestre em vermelho e o Salvar recusa. Teste na Task 4 (o `form_errors`).
- Apagar pela `TamerWindow` um dos 5 da Liga: 409, a Liga continua com 5. Teste na Task 3.

---

### Task 1: as regras puras do corpo

**Files:**
- Create: `server/src/domain/arenas/venue.ts`
- Test: `server/src/domain/arenas/venue.spec.ts`

**Interfaces:**
- Produces:
  - `export interface ArenaForm { name: string; position: number; badgeSlug: string; badgeColor: string; levelCap: number | null; marks: { groundEffectId: number; count: number }[]; bossNpcId: number }`
  - `export interface LeagueForm { name: string; requiredBadges: number; members: number[] }`
  - `export function arenaFormError(form: ArenaForm): string | null` — só o formato (nome, ordem, símbolo, cor, nível máximo, marcas repetidas e `count`); devolve a mensagem pt-BR ou nulo.
  - `export function leagueFormError(form: LeagueForm): string | null` — nome, `requiredBadges >= 1`, `members` com 5 ids diferentes.
  - `export function trimmedName(name: string): string`
  - `export function lossMessage(loss: { arenaWinners: number; leagueWins: number; leagueRuns: number }): string | null` — nulo quando tudo é 0.

- [ ] **Step 1: Write the failing tests**

```ts
describe('arenaFormError', () => {
  const ok: ArenaForm = { name: '  Arena da Brasa ', position: 1, badgeSlug: 'fire', badgeColor: '#E8553A', levelCap: null, marks: [{ groundEffectId: 1, count: 4 }], bossNpcId: 7 };
  it('aceita a Arena válida', () => expect(arenaFormError(ok)).toBeNull());
  it('recusa o nome vazio ou com mais de 40', () => {
    expect(arenaFormError({ ...ok, name: '   ' })).toBe('O nome da Arena tem de ter de 1 a 40 letras.');
    expect(arenaFormError({ ...ok, name: 'a'.repeat(41) })).toBe('O nome da Arena tem de ter de 1 a 40 letras.');
  });
  it('recusa a ordem menor que 1', () => expect(arenaFormError({ ...ok, position: 0 })).toBe('A ordem na ilha começa em 1.'));
  it('recusa o símbolo fora do formato', () => expect(arenaFormError({ ...ok, badgeSlug: 'Fogo!' })).toBe('Símbolo inválido.'));
  it('recusa a cor fora de #RRGGBB', () => expect(arenaFormError({ ...ok, badgeColor: 'red' })).toBe('A cor tem de ser #RRGGBB.'));
  it('recusa o nível máximo fora de 1 a 100', () => expect(arenaFormError({ ...ok, levelCap: 101 })).toBe('O nível máximo vai de 1 a 100.'));
  it('recusa a marca repetida e o count fora de 1 a 12', () => {
    expect(arenaFormError({ ...ok, marks: [{ groundEffectId: 1, count: 2 }, { groundEffectId: 1, count: 3 }] })).toBe('Cada marca entra uma vez só.');
    expect(arenaFormError({ ...ok, marks: [{ groundEffectId: 1, count: 13 }] })).toBe('Cada marca vai de 1 a 12 casas.');
  });
});
describe('leagueFormError', () => {
  const ok: LeagueForm = { name: 'Liga de Auralis', requiredBadges: 12, members: [1, 2, 3, 4, 5] };
  it('aceita a Liga válida', () => expect(leagueFormError(ok)).toBeNull());
  it('pede 5 membros diferentes', () => {
    expect(leagueFormError({ ...ok, members: [1, 2, 3, 4] })).toBe('A Liga tem 4 Guardiões e o Campeão: escolha 5 NPCs diferentes.');
    expect(leagueFormError({ ...ok, members: [1, 2, 3, 4, 4] })).toBe('A Liga tem 4 Guardiões e o Campeão: escolha 5 NPCs diferentes.');
  });
  it('pede pelo menos 1 insígnia', () => expect(leagueFormError({ ...ok, requiredBadges: 0 })).toBe('A Liga pede pelo menos 1 insígnia.'));
});
describe('lossMessage', () => {
  it('nada a perder', () => expect(lossMessage({ arenaWinners: 0, leagueWins: 0, leagueRuns: 0 })).toBeNull());
  it('as insígnias', () => {
    expect(lossMessage({ arenaWinners: 1, leagueWins: 0, leagueRuns: 0 })).toBe('Isso apaga a insígnia de 1 jogador.');
    expect(lossMessage({ arenaWinners: 3, leagueWins: 0, leagueRuns: 0 })).toBe('Isso apaga a insígnia de 3 jogadores.');
  });
  it('o Hall da Fama e as tentativas', () => expect(lossMessage({ arenaWinners: 0, leagueWins: 2, leagueRuns: 1 })).toBe('Isso apaga 2 vitórias do Hall da Fama e 1 tentativa.'));
});
```

- [ ] **Step 2:** `npx vitest run src/domain/arenas/venue.spec.ts` (na pasta `server`) — FAIL (módulo não existe).
- [ ] **Step 3:** Implementar `venue.ts` com as assinaturas acima; o nome conta depois do `trimmedName`; os textos exatos são os dos testes. Com Arena e Liga a perder juntas, junte as duas frases com um espaço.
- [ ] **Step 4:** O mesmo comando — PASS.

### Task 2: as rotas da Arena e da Liga

**Files:**
- Create: `server/src/editor/venues-editor.dto.ts`, `server/src/editor/venues-editor.service.ts`, `server/src/editor/venues-editor.controller.ts`
- Modify: `server/src/editor/editor.module.ts` (controller e provider), `server/vitest.config.e2e.ts` (`CATALOG_WRITERS`), `.specs/arena-editor/01-venue-api.md` (a mensagem do interior)
- Test: `server/test/venues-editor.e2e-spec.ts`

**Interfaces:**
- Consumes: Task 1 (`arenaFormError`, `leagueFormError`, `lossMessage`, `trimmedName`).
- Produces (o corpo é o contrato da Task 4):
  - `GET /v1/editor/islands/:islandId/venues/:interiorId` → `VenueDto` = `{ kind: 'none'|'arena'|'league', arena: ArenaVenueDto|null, league: LeagueVenueDto|null, other_league: {name: string}|null, positions: {position: number, name: string}[], orphans: {id: number, name: string, winners: number}[], npcs: VenueNpcDto[] }`
    - `ArenaVenueDto = { id, name, position, badge_slug, badge_color, level_cap: number|null, marks: {ground_effect_id, count}[], boss_npc_id, winners }`
    - `LeagueVenueDto = { id, name, required_badges, members: number[] /* npc_id, posição 1..5 */, winners, runs }`
    - `VenueNpcDto = { npc_id, name, tamer: {island_id, island_name, creatures: number}|null }`
  - `PUT` mesmo caminho, corpo `VenueBodyDto = { kind, arena?: {name, position, badge_slug, badge_color, level_cap, marks, boss_npc_id}, league?: {name, required_badges, members}, move_arena_id?: number, confirm_loss?: boolean }` → `VenueDto`.
  - Erros exportados do service: `ROOM_NOT_ON_ISLAND = 'Salve a ilha com um prédio nesta sala antes.'`, `BOSS_NOT_IN_ROOM = 'O Mestre tem de estar nesta sala.'`, `needsTeam(name) = 'Faça ${name} Domador antes, com a equipe.'`, `positionTaken(position, name) = 'A ilha já tem a Arena ${position}: ${name}.'`, `alreadyBoss(name, arena) = '${name} já é Mestre da Arena ${arena}.'`, `oneLeague(name) = 'Já existe a Liga ${name}: só pode haver uma.'`.

Notas de desenho (decididas):
- "A sala está na ilha" = algum `island_props.interior_id` igual a ela num `island_maps` da ilha com `kind` `draft` ou `published`. As `orphans` são as `arenas` da ilha cuja sala não passa nesse teste.
- O "Domador com equipe" é uma linha em `tamers` com pelo menos 1 `tamer_creatures`. O Mestre também precisa ser `tamers.island_id = :islandId`; os 5 da Liga, de qualquer ilha.
- Um membro da Liga não pode ser `boss_tamer_id` de nenhuma Arena, e o Mestre não pode estar em `league_members` (mensagem `alreadyBoss`, com a Arena; para o caso do Mestre que é da Liga, use `'${name} já é da Liga ${liga}.'`).
- O PUT inteiro roda numa `prisma.$transaction(async (tx) => …)`: conferências, depois apagar o que sai, depois gravar. As marcas e os membros são trocados (`deleteMany` + `createMany`).
- O que se perde: `winners` da Arena que sai (inclui a troca para Liga ou `none`) e `winners`/`runs` da Liga que sai; com `lossMessage` não nulo e sem `confirm_loss`, 409 com essa mensagem, antes de gravar.
- Uma marca cujo `ground_effect_id` não existe em `ground_effects` → 400 `'Marca não encontrada.'`.
- `move_arena_id`: tem de estar nas `orphans` da ilha (senão 409 `'Essa Arena não está sem prédio.'`); a sala de destino não pode ter Arena da ilha nem ser da Liga; o `update` troca o `interior_id` e o resto, guardando o `id`.

- [ ] **Step 1: Write the failing e2e** `test/venues-editor.e2e-spec.ts`, montado como `test/league.e2e-spec.ts` (o editor com `MAP_EDITOR_USER_IDS`, NPCs `zz_test_venue_*`, salas pelo `/v1/editor/interiors`, ilha publicada com a peça `big_house` abrindo as salas, `archipelagoOrder` a partir de 970_000, limpeza no `afterAll`). Casos (`it`), cada um com as asserções:
  1. `GET` de uma sala sem nada → `kind: 'none'`, `arena` e `league` nulos, `npcs` com os 2 NPCs postos e `tamer: null`.
  2. `PUT` Arena com o Mestre sem equipe → 409 `needsTeam('<nome>')`; depois de `PUT /v1/editor/tamers/:npc` com 1 Ecobeast, o `PUT` Arena com `marks: [{ground_effect_id: 1, count: 4}]` → 200, `kind: 'arena'`, `arena.marks` igual; editar `badge_slug: 'water'` e `position: 2` → 200 e o banco igual.
  3. Segunda Arena na ilha com `position: 2` → 409 `positionTaken(2, '<nome>')`, e a primeira continua igual.
  4. Com uma `player_arenas` na Arena, `PUT kind: 'league'` sem `confirm_loss` → 409 `'Isso apaga a insígnia de 1 jogador.'`; com `confirm_loss: true` e os 5 membros Domadores com equipe → 200, `kind: 'league'`, `league.members` na ordem, a Arena sumiu.
  5. Uma segunda sala marcada Liga → 409 `oneLeague('<nome>')`.
  6. `PUT kind: 'none'` na Liga sem tentativas nem vitórias → 200, `kind: 'none'`.
  7. Sala que nenhuma peça da ilha abre → 409 `ROOM_NOT_ON_ISLAND`.
  8. Mover: Arena na sala A com uma insígnia; o rascunho salvo troca a peça para a sala B (PUT do rascunho pelo editor, como no `islands-editor.e2e-spec.ts`); `GET` B traz `orphans: [{id, name, winners: 1}]`; `PUT` B com `move_arena_id` → 200, o mesmo `arena.id`, `winners: 1`.
  9. Duas ilhas abrindo a mesma sala: a Arena da ilha 1 não aparece no `GET` da ilha 2.
- [ ] **Step 2:** `npx vitest run -c vitest.config.e2e.ts test/venues-editor.e2e-spec.ts` — FAIL (404 nas rotas).
- [ ] **Step 3:** DTOs com `class-validator` (mensagens em pt-BR, como em `tamers-editor.dto.ts`), o service com `read(islandId, interiorId): Promise<VenueDto>` e `save(islandId, interiorId, body): Promise<VenueDto>`, o controller `@ApiTags('Editor de Arenas e Liga')` com `ParseIntPipe` → `ISLAND_NOT_FOUND`/`EDITOR_INTERIOR_NOT_FOUND`, e o registro no `EditorModule`; o arquivo do e2e entra no `CATALOG_WRITERS`.
- [ ] **Step 4:** O mesmo comando — PASS; `npx tsc --noEmit` limpo.

### Task 3: a janela Domador aceita o Mestre e os 5 da Liga

**Files:**
- Modify: `server/src/editor/tamers-editor.service.ts`, `server/src/editor/tamers-editor.dto.ts`
- Test: `server/test/tamers-editor.e2e-spec.ts`

**Interfaces:**
- Produces: `TamerDto.league_name: string | null`; mensagens `arenaBoss(npc, arena) = '${npc} é Mestre da Arena ${arena}: tire pela janela Arena / Liga.'` e `leagueMember(npc, league) = '${npc} é da Liga ${league}: tire pela janela Arena / Liga.'` (troque a `arenaBoss` de hoje, que manda para o Supabase).

- [ ] **Step 1: Write the failing e2e** (no arquivo de hoje, um `it` novo): um Mestre de Arena criado por `prisma.arena.create` → `PUT /v1/editor/tamers/:npc` com outra equipe → 200 e a equipe nova no banco; `DELETE` → 409 `arenaBoss`; um membro de `league_members` (Liga de id negativo) → `GET` traz `league_name`, `DELETE` → 409 `leagueMember` e a Liga continua com 5.
- [ ] **Step 2:** `npx vitest run -c vitest.config.e2e.ts test/tamers-editor.e2e-spec.ts` — FAIL.
- [ ] **Step 3:** `checkEditable` deixa de barrar o Mestre (só a outra ilha); `remove` barra Mestre e membro; `TAMER_SELECT` ganha `leagueOf: { select: { league: { select: { name: true } } } }` e o `league_name`; ajuste os e2e de hoje que esperavam o 409 do Mestre no `PUT`.
- [ ] **Step 4:** O mesmo comando — PASS.

### Task 4: a janela Arena / Liga no F2

**Files:**
- Create: `client/tools/map_editor/venue_window.gd`
- Modify: `client/tools/map_editor/editor_api.gd`, `client/tools/map_editor/object_panel.gd`, `client/tools/map_editor/map_editor.gd` (ligar o `message`), `client/tools/map_editor/tamer_window.gd`
- Test: cena temporária `client/zz_tmp_check/` (apagar no fim)

**Interfaces:**
- Consumes: Task 2 (o `VenueDto` e o `VenueBodyDto`), Task 3 (`league_name`).
- Produces:
  - `EditorApi.venue(island_id: int, interior_id: int) -> ApiResponse` e `EditorApi.save_venue(island_id: int, interior_id: int, body: Dictionary) -> ApiResponse` (`VENUES` em `ISLANDS_PATH/%d/venues/%d`).
  - `class_name VenueWindow extends Window`, `signal saved(text: String)`, `func setup(island: int, interior: int, venue: Dictionary) -> void`, e as funções puras para a cena de teste: `func request_body() -> Dictionary`, `func form_errors() -> Array[String]`, `func league_choices(slot: int) -> Array[int]` (os `npc_id` que a lista daquele lugar oferece, sem os escolhidos nos outros 4), `func mark_choices(row: int) -> Array[int]` (as `ground_effects` livres para aquela linha).
  - `ObjectPanel.signal message(text: String, error: bool)` e o botão `_venue_button` ("Arena / Liga") ao lado do `_interior_select`.

- [ ] **Step 1: Write the failing headless check** (`zz_tmp_check/check.gd` + `.tscn`, como na conferência da arenas-league): com um `VenueDto` de exemplo (2 NPCs Domadores, `kind: 'arena'`, uma marca), `VenueWindow.setup` → `request_body()` igual ao corpo esperado (`{"kind": "arena", "arena": {...}, "confirm_loss": false}`); `mark_choices(0)` não contém outra marca já usada; trocando para Liga com 5 NPCs, escolher o NPC 3 no lugar 1 tira o 3 de `league_choices(2)`; com o Mestre fora de `npcs`, `form_errors()` traz `"O Mestre tem de estar nesta sala."`; o `ObjectPanel` com `_draft.id == 0` deixa o `_venue_button` desligado com o tooltip `"Salve a ilha antes"`, e sem sala, `"Escolha uma sala"`. Rode `godot --editor --quit` antes (class_name novo).
- [ ] **Step 2:** `"C:/Godot/Godot_v4.7.2-stable_win64_console.exe" --headless --path client res://zz_tmp_check/check.tscn --quit-after 600` — FAIL (`VenueWindow` não existe).
- [ ] **Step 3:** Implementar a janela pelo RF-02 a RF-05 da spec 02: os três botões de escolha (`ButtonGroup`), o formulário da Arena (nome, `EditorNumberField` da ordem, a grade de `BadgeIcon` dos 15 `assets/ui/badges/*.png` pintados pelo `ColorPickerButton`, a chave e o número do nível máximo, as linhas de marca com `OptionButton` + número + remover, e o Mestre), o da Liga (nome, insígnias, 5 `OptionButton`), os botões "Mover a Arena <nome> para esta sala" das `orphans`, a lista dos NPCs com o selo e o botão Domador (abre `TamerWindow` com `EditorApi.read_tamer`, e o `saved` dela pede o GET de novo), o Salvar (com o `ConfirmationDialog` do 409 do que se perde, mandando de novo com `confirm_loss: true`) e o Cancelar. No `ObjectPanel`, o botão abre a janela depois do GET; o `saved` emite `message` ("Arena salva", "Liga salva" ou "Prédio sem Arena"). Na `TamerWindow`, o Mestre (`arena_name`) e o membro (`league_name`) deixam de ser só leitura: a nota "Mestre da Arena <nome>" ou "Da Liga <nome>", e a chave "Este NPC é um Domador" desligada com o tooltip "tire pela janela Arena / Liga".
- [ ] **Step 4:** O mesmo comando — `fails=0`; depois `godot --headless -d --path client --quit-after 240` sem erro de script novo; apagar `client/zz_tmp_check`.

### Task 5: documentação e a suíte inteira

**Files:**
- Modify: `CLAUDE.md` (um parágrafo "Depois, a `arena-editor` (concluída; falta o dono conferir no F2) …" antes de "O resto está em"), `client/CLAUDE.md` (o `VenueWindow` no item do editor de ilhas), `server/CLAUDE.md` (o `src/editor/` com `/v1/editor/islands/:id/venues/:interiorId`), `.specs/roadmap.md` e `.specs/README.md` (a linha da iniciativa), `.specs/arena-editor/*` (status concluída e as caixas marcadas), `.specs/npc-fixed-teams/README.md` (a linha "Fora do escopo" dos Domadores das salas aponta para a arena-editor).

- [ ] **Step 1:** Atualizar os documentos.
- [ ] **Step 2:** Na pasta `server`: `npm run lint && npm run typecheck && npm test && npm run test:e2e` — tudo verde.
