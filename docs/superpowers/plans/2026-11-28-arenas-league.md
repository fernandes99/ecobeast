# Arenas league Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Insígnias com símbolo e Estojo, a regra da casa e a avaliação na porta das Arenas, os marcos, e a Liga (maratona de 5 lutas sem cura) no prédio de uma ilha e no Hub, com o Hall da Fama.

**Architecture:**
- **Regras puras:** em `server/src/domain/arenas/`, com testes de unidade.
- **Serviço:** um `ArenasService` novo em `server/src/islands/` faz a placa (gate), o Estojo, os marcos e a Liga.
- **Rotas de hoje:** a luta da ilha, o fim da luta, a cura, o Santuário e a Loja ganham as checagens.
- **No jogo:**
  - a placa da porta (`ArenaGatePanel`) em Explorar;
  - a aba Insígnias e o título no Perfil;
  - a tela `league`, aberta pelo botão Liga da Home;
  - a sala da Liga com a Mochila e a placa de progresso.

**Tech Stack:** NestJS 12, Prisma 7 (SQL à mão + `migrate deploy` só com o "Aplicar" do dono), Vitest e supertest; Godot 4.7 GDScript.

**Spec:** `.specs/arenas-league/README.md` e `architecture.md` (o desenho aprovado). Cada fase ganha o `NN-assunto.md` antes de começar, a partir destas tarefas.

## Global Constraints

- Textos e mensagens em pt-BR, exatamente os do `architecture.md`.
- Nada de nomes ou termos do Pokémon. Os termos são Insígnia, Guardiões da Liga e Campeão.
- Respostas em `snake_case`; rotas documentadas no OpenAPI; imports `.js`; regras em `src/domain/` sem Nest nem Prisma.
- Migrations com o SQL à mão, com os `CHECK` comentados no `schema.prisma`. Só rodar `npx prisma migrate deploy` quando o dono disser "Aplicar".
- Os e2e que gravam no catálogo entram em `CATALOG_WRITERS` e desfazem o que criam.
- Poucos comentários. GDScript tipado. Nenhuma cor fixa no cliente (`UiPalette`), menos as cores que vêm do servidor (`badge_color` e a cor da faixa).
- O checkout é dividido com outras sessões: stage só os arquivos destas tarefas.
- O plano dá os nomes; os mapas do código estão na seção "Pontos de toque".

## Review Focus

- Uma revanche contra o Mestre já vencido não dá insígnia nem marco de novo. O `victory` devolve `'rematch'` antes.
- Os marcos pulados (de 2 para 7 insígnias de uma vez) pagam o 3 e o 6, cada um uma vez só.
- A tentativa da Liga: curar, trazer, guardar ou começar outra luta a apaga, mas entrar num mapa e mudar a ordem da equipe não.
- Um Ecobeast desmaiado acima do nível máximo também barra, e a avaliação sem ninguém de pé é `very_hard`.
- Uma vitória contra o Campeão na 2ª vez grava outra linha no Hall da Fama, mas não paga o `league_champion`.

## Pontos de toque (do mapa do código)

- **Começo da luta da ilha:**
  - `BoardBattleService.startIslandTamer` (`server/src/board-battle/board-battle.service.ts:215`) e `begin` (:350, `BeginOptions` :95, `startBoardBattle` :367, `rollBoard` :379);
  - `IslandTamersService.find` (`server/src/islands/island-tamers.service.ts:59`, a Arena trancada :88-92) e `victory` (:132, `'rematch'` :150, `player_arenas` :155).
- **Tabuleiro:**
  - `startBoardBattle` (`server/src/domain/board/board-engine.ts:122`, `BoardOptions` :109, `marks: []` :160);
  - `GroundMark` (`types.ts:21`), `ageMarks` (`marks.ts:117`), `protectedKeys` (`board.ts:90`).
- **Fim da luta:**
  - `BattleRecordsService.finish` (`server/src/battle/battle-records.service.ts:271`), `BattleFinish` (:94), `progressTeam` (:306, `progressCreature` :330), `saveTeam` (transação :417-493), `tamerAward` (:509);
  - `tamerXpFromBattle` (`server/src/domain/progression/tamer-level.ts:27`);
  - `BoardBattleService.finish` (:329, derrota :341) e `toResponse` (:64, `NOT_FINISHED` :55);
  - o DTO `server/src/board-battle/board-battle.dto.ts:519`;
  - `BattleTamer.source` (`server/src/battle/battle.store.ts:12`).
- **Atributos e eficácia:** `calculateStats` (`server/src/domain/rules/stat-calculator.ts:3`), `creatureStats` (`server/src/player/player.mapper.ts:65`), `typeMultiplier` (`server/src/domain/battle/damage.ts:35`, a chave `"atacante:defensor"`).
- **Cura, equipe, Loja e jogador:** `PlayerService.heal` (`server/src/player/player.service.ts:229`), `TeamService.bring` e `store` (`server/src/team/team.service.ts:81` e `:116`), `InventoryService.buy` (`server/src/inventory/inventory.service.ts:33`) e o `PlayerDto`.
- **Cliente:**
  - `ExplorationScreen._finish_prop` (`client/screens/exploration/exploration_screen.gd:831`) e `_finish_talk` (:1113);
  - `InteriorScreen._finish_talk` (`client/screens/interior/interior_screen.gd:233`) e os nós dela (:40-50);
  - `ARENA_WON_TEXT` (`client/screens/board_battle/board_battle_screen.gd:11`, o fim :615-635);
  - `BoardTurn` (`client/domain/models/board_turn.gd`);
  - os `TABS` do Perfil (`client/screens/profile/profile_screen.gd:11`, `_build_tabs` :71, `_fill_pages`);
  - o `ExploreButton` da Home (`client/screens/hub/hub_screen.tscn` e `hub_screen.gd:359`);
  - o `Session` (`client/core/autoload/session.gd`: `heal_team` :151, `bring_to_team` :206, `start_board_island_tamer` :431) e o `ApiGameService`;
  - `catalog_schema.gd` (`items` :476, `tamer_xp_sources` :501);
  - a Loja (`client/screens/shop/shop_screen.gd:50`).

---

## Fase 01: insígnias e Estojo

### Task 1: os dados das insígnias e o Estojo no servidor

**Files:** migration `20270301000000_arena_badges`, `server/prisma/schema.prisma`, `server/src/domain/arenas/badges.ts` + spec, `server/src/islands/arenas.service.ts`, `arenas.controller.ts`, `arenas.dto.ts`, `server/test/arena-badges.e2e-spec.ts`.

**Produces:**
- `arenas.badge_slug` (texto, padrão `'arena'`) e `arenas.badge_color` (`#RRGGBB`, padrão `'#7A6FF0'`), com CHECKs;
- `GET /v1/me/badges`, que nesta fase traz `{badges, arenas, secret_slots: 3}`;
- o `PlayerDto.badges`.

- [ ] Test `badgeCase(arenas, islands, won)`: a ordem do Arquipélago e a `position`; a ilha não aberta com `name` e `island_name` nulos; `won`.
- [ ] Implement `badgeCase` in `domain/arenas/badges.ts`.
- [ ] Write the e2e: duas ilhas, a 2ª fechada, uma Arena ganha. Assert `badges`, a ordem, os nulos da fechada e o `PlayerDto.badges`.
- [ ] Implement the migration, the service (`badgesOf(userId)`, `badgeCount(userId)`) and the route, and add `badges` to the `/v1/me` mapper.
- [ ] Run the unit test, the e2e (only after the owner's "Aplicar"), lint and typecheck.

### Task 2: os símbolos, a aba Insígnias e "Insígnia conquistada"

**Files:** `client/assets/ui/badges/make_badges.py` and its 14 PNGs, `client/screens/profile/profile_screen.gd`, new `client/ui/components/badge_icon.gd`, `Session.load_badges()` and `ApiGameService.load_badges()`, `board_battle_screen.gd`. Docs: `CLAUDE.md`, `client/CLAUDE.md`, `.specs/auralis/05-arenas.md`, `.specs/glossary.md`.

- [ ] `make_badges.py` writes `assets/ui/badges/<slug>.png`, 32×32, one per Element slug plus `arena`. The symbol is 24 to 30 px tall, in pixel art with an outline, following the item-icons standard.
- [ ] `BadgeIcon` (Control): `set_badge(slug, color, won)`. It draws the colored circle and the symbol at an integer scale with the nearest filter; not won, it is a silhouette (`silhouette.gdshader`); with an empty slug, it shows "???".
- [ ] The Perfil gets the "Insígnias" tab (after "Geral"): the bar "N de 12 para a Liga", the grid of `BadgeIcon`s with the name and the island, and the 3 secret slots.
- [ ] `ARENA_WON_TEXT := "Insígnia conquistada: %s!"`, and the glossary line Insígnia.
- [ ] Headless check: a temporary scene builds the tab with fake data. The editor boot shows no script errors.

## Fase 02: regra da casa, nível máximo e placa

### Task 3: as regras puras da porta

**Files:** `server/src/domain/arenas/difficulty.ts`, `level-cap.ts`, `arena-marks.ts` + specs.

**Produces:**
- `arenaDifficulty(player: RatedCreature[], master: RatedCreature[], efficacy: Map<string, number>, bands: Band[]): Band`, where `RatedCreature = {stats: StatBlock, elementIds: number[], fainted: boolean}`;
- `levelCapBlockers(team: {id: string, speciesId: number, level: number}[], cap: number | null)`;
- `arenaMarkCells(board: Board, slots: {player: number, enemy: number}, marks: {groundEffectId: number, count: number}[], random: Random): GroundMark[]` with `ARENA_MARK_TURNS = 99`.

- [ ] Tests for `arenaDifficulty`:
  - equal teams → `even`;
  - double the strength → `easy`;
  - an Element advantage moves the band;
  - nobody standing → `very_hard`;
  - only the N strongest count.
- [ ] Tests for `levelCapBlockers`: the cap is nullable, a fainted Ecobeast also blocks, and the cap itself does not block.
- [ ] Tests for `arenaMarkCells`: no mark on a protected cell, never two marks on the same cell, and a small board takes only what fits.
- [ ] Implement, using `typeMultiplier` per pair (the best of the attacker's Elements). For the marks, copy the protection rule from `protectedKeys`, exporting it from `board.ts`.

### Task 4: a placa e a luta da Arena no servidor

**Files:** migration `20270302000000_arena_rules` (`arenas.level_cap`, `arena_marks`, `difficulty_bands` with the 5 rows), `schema.prisma`, `arenas.service.ts` (`gate(userId, interiorId)`), `island-tamers.service.ts`, `board-battle.service.ts` (`BeginOptions.marks`), `board-engine.ts` (`BoardOptions.marks`), `battle-records.service.ts` (`progressTeam` with `levelCap`), `server/test/arena-gate.e2e-spec.ts`.

- [ ] Write the e2e:
  - `GET /v1/me/interiors/:id/gate`: an Arena, a League (it returns `kind: 'league'` only after Task 7, so test it there), and a plain room → `kind: null`;
  - a blocker → `blockers` filled, and the fight gives 409 with the text from `architecture.md`;
  - the Master's fight starts with the marks (`battle.marks` has N);
  - an XP win in a room with a cap does not pass the cap.
- [ ] Implement:
  - `find` returns the room's Arena, with `level_cap` and marks;
  - `startIslandTamer` blocks on `levelCapBlockers` and passes `marks: arenaMarkCells(...)` to `begin`;
  - `progressTeam` receives `levelCap` (from the stored battle: `BattleTamer.islandTamer` gets `levelCap`) and stops at the cap with the XP at the start of that level.
- [ ] Run the e2e (after "Aplicar"), the unit tests, lint and typecheck.

### Task 5: a placa da porta no jogo

**Files:** new `client/screens/exploration/arena_gate_panel.gd`, `exploration_screen.gd` (`_finish_prop`), `Session.load_gate(interior_id)` and `ApiGameService`.

- [ ] `ArenaGatePanel`: `show_gate(gate: Dictionary)` and the signal `entered`. It shows:
  - the `BadgeIcon` and the name;
  - the rule lines: "Luta N×N", the marks with the names from `GameData.get_ground_effect`, "Nível máximo: N";
  - the rating in the band's color;
  - the blockers ("Ruvo (nível 32) passa do máximo");
  - Entrar and Voltar.
  
  Entrar is disabled when `locked` or there are blockers. The panel uses the dark style of the `ExplorePlates` (`panel_style`).
- [ ] `_finish_prop`: with `interior_id`, `await Session.load_gate`. When `kind` is not null, it opens the panel and enters on `entered`. When it is null, it enters as today. The `ARENA_LOCKED_TEXT` check moves into the panel.
- [ ] Headless check: the panel with a fake Arena and blockers keeps Entrar disabled.

## Fase 03: marcos e Loja

### Task 6: os marcos

**Files:** migration `20270303000000_badge_milestones` (`badge_milestones` with 3, 6 and 9, `player_badge_milestones`, `items.required_badges`), `domain/arenas/milestones.ts` + spec, `island-tamers.service.ts` (`victory`), `battle-records.service.ts`, `board-battle.dto.ts`, `inventory.service.ts`, `arenas.service.ts` (`badgesOf` gets `milestones`), client `catalog_schema.gd` (`items.required_badges`), `shop_screen.gd`, `board_turn.gd`, `board_battle_screen.gd`, profile tab, e2e `server/test/badge-milestones.e2e-spec.ts`.

- [ ] Test `milestonesReached(before, after, milestones)`: from 2 to 3, from 2 to 7 (gives 3 and 6), and from 3 to 3 (none).
- [ ] Write the e2e:
  - winning the 3rd Arena pays the coins and the item of the 3rd milestone, and the response brings `milestones`;
  - a rematch does not pay;
  - buying an item with `required_badges` above the count gives 409 "Esse item pede N insígnias.".
- [ ] Implement:
  - `victory` counts the Domador's insígnias before, adds the writes for the coins, the item and `player_badge_milestones` to the same transaction, and returns `milestones`;
  - `BattleFinish`, `NOT_FINISHED`, `toResponse` and the DTO get `milestones`;
  - `buy` checks `required_badges`;
  - the shop hides by `Session.player.badges`;
  - the battle end shows "N insígnias: +X moedas" (and the item);
  - the Insígnias tab lists the milestones.

## Fase 04: a Liga no prédio

### Task 7: a tentativa da Liga no servidor

**Files:** migration `20270304000000_league` (`leagues`, `league_members`, `player_league_runs`, `player_league_wins`, the `tamer_xp_sources` row `league_champion` with 3000), `schema.prisma`, `domain/arenas/league.ts` + spec, `arenas.service.ts` (`leagueOf`, `fightLeague`, `abandonLeague`, `endRun`), `arenas.controller.ts` (`POST /v1/me/league/fight` and `abandon`), `board-battle.service.ts` (`startLeague`, the `'league'` source on defeat), `battle.store.ts` (`source: 'league'`, `league: {leagueId, position}`), `battle-records.service.ts`, `tamer-level.ts` (`league_champion`), `player.service.ts` (heal), `team.service.ts` (bring and store), the other `start*` (wild, map tamer, island tamer, challenge), the DTOs with `league_run_ended`, the gate with `kind: 'league'`, `island-tamers.service.ts` (a League member → 409 "Desafie a Liga pela placa."), client `catalog_schema.gd` (the `tamer_xp_sources` row needs no change), e2e `server/test/league.e2e-spec.ts`.

**Produces:**
- `leagueStep(run: {nextPosition: number} | null, result: 'victory' | 'defeat'): {nextPosition: number | null, champion: boolean}`;
- `ArenasService.endRun(tx | prisma, userId): Promise<boolean>`, called by the routes that end the run.

- [ ] Test `leagueStep`: a victory at 1 → 2, a victory at 5 → champion with `nextPosition` null, and a defeat → null.
- [ ] Write the e2e:
  - a league with 5 Domadores of 1 creature each (`god` to win);
  - with 11 insígnias → 409;
  - with 12, fight 1 creates the run and the win moves it to 2;
  - `heal` deletes the run and answers `league_run_ended: true`; `team/order` does not delete it; `POST /v1/me/exploration` does not delete it;
  - the 5 in sequence → `league.champion` true, one `player_league_wins` row with the team, the `league_champion` paid;
  - a 2nd round → another row, and `league_champion` not paid;
  - a defeat deletes the run;
  - `abandon` deletes it.
  
  Make the insígnias with `player_arenas` rows on test Arenas.
- [ ] Implement:
  - `fightLeague` validates the count and the 5, creates the run if there is none, and starts the member at `next_position` through `begin` with `tamer: {source: 'league', name, islandTamer: {id, islandId}, league}`;
  - the battle end applies `leagueStep`;
  - the XP follows `victory` (first win and rematch through `player_tamer_wins`, no insígnia);
  - the run-ending routes call `endRun`.
- [ ] Run lint, typecheck, the unit tests and this e2e (after "Aplicar").

### Task 8: a sala da Liga no jogo

**Files:** `interior_screen.gd` and `.tscn`, `exploration_screen.gd` (the gate also for `league`), `Session` (`league_run`, `fight_league()`, `abandon_league()`, and reading `league_run_ended` in the heal, bring, store and battle responses), `board_battle_screen.gd` (params `{"league": true}` → `Session.fight_league()`; the `league` texts at the end), `board_turn.gd`, a confirmation helper `LeagueGuard.confirm(parent) -> bool`, called by the Refúgio, the machine, the Santuário (bring and store) and the battle starts.

- [ ] In the League room (the gate said `kind: 'league'`):
  - the "Luta N de 5" plate and the Mochila button (`Router.push(&"bag")`);
  - the NPC of `members[next_position]` fights after the talk, through the League route;
  - the others only talk.
- [ ] `LeagueGuard`: with `Session.league_run`, it asks "Isso encerra a sua tentativa na Liga. Continuar?". It is used in the 4 places.
- [ ] The battle end:
  - "Guardião N de 4 vencido";
  - "Você é Campeão da Liga!";
  - a defeat goes to the Hub as today.
- [ ] Headless check: the room in League mode shows the plate and the Mochila; `LeagueGuard` without a run returns true right away.

## Fase 05: a Liga no Hub

### Task 9: a tela `league` e o botão Liga

**Files:** new `client/screens/league/league_screen.gd` and `.tscn` (registered in `Router.SCREENS`), `hub_screen.tscn` and `.gd` (Liga button), and `badgesOf` returning `league`.

- [ ] `badgesOf` gets `league: {open, required_badges, members:[{position, name, npc_id}], run, rating, champion, wins}`. Extend the badges e2e.
- [ ] The `league` screen has:
  - the insígnia bar;
  - the 5 portraits (NPC `TamerSprite`/`NpcSprite`), with the current one highlighted;
  - the rating;
  - Mochila;
  - Desafiar, which opens `board_battle` with `{"league": true}` through `BattleIntro.cover`;
  - Desistir, when there is a run.
  
  Locked, it shows "Faltam N insígnias".
- [ ] The Liga button in the Home, below or beside Explorar, with `GameButtonStyle`.
- [ ] Headless check: the screen compiles and fills from fake data.

## Fase 06: Hall da Fama

### Task 10: o título e as equipes campeãs no Perfil

**Files:** `profile_screen.gd`, and `badgesOf` (`league.wins: [{won_at, team:[{species_id, level}]}]`, the most recent first).

- [ ] Below the name, "Campeão da Liga" when `league.champion` is true.
- [ ] In the Insígnias tab, the "Hall da Fama" section: each win with the date and the faces (`CreatureFace`) with the level.
- [ ] Headless check with fake data.

---

Ao fim de cada fase: a spec `NN-assunto.md` com o status, `CLAUDE.md`, `client/CLAUDE.md` e `server/CLAUDE.md` atualizados, e a revisão. O commit e o push só quando o dono pedir.
