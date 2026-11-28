# Npc fixed teams Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** O dono marca um NPC do mapa como Domador e monta a equipe pelo F2, gravando na hora em `tamers` e `tamer_creatures`.

**Architecture:** Uma regra pura valida a equipe; um controller novo do editor (`/v1/editor/tamers` e `/v1/editor/islands/:id/tamers`) lê e grava pelo Prisma numa transação; no Godot, uma `Window` (`TamerWindow`) aberta pelo painel do NPC chama o `EditorApi`.

**Tech Stack:** NestJS 12, Prisma 7, Vitest, supertest; Godot 4.7 GDScript.

**Spec:** `.specs/npc-fixed-teams/01-editor-tamers.md` (e o README da iniciativa)

## Global Constraints

- Mensagens e textos em pt-BR, exatamente os do RF-01, RF-04, RF-05, RF-07, RF-09 e RF-10 da spec.
- Respostas em `snake_case`; rotas documentadas no OpenAPI; imports `.js`.
- Rotas com `@UseGuards(AuthGuard, EditorGuard)`.
- O e2e grava no catálogo: entra em `CATALOG_WRITERS` e desfaz o que cria.
- Poucos comentários no código.
- A tabela não muda: nenhuma migration.

## Review Focus

- Trocar a equipe de um Domador com vitórias mantém o `tamers.id` (as vitórias ficam).
- O `DELETE` de um Mestre de Arena é recusado (a Arena não pode sumir em cascata).
- Um NPC Domador de outra ilha não é movido pelo `PUT`.
- A janela num NPC sem Domador e com "Este NPC é um Domador" desligado não chama nada ao salvar.
- Uma ilha nova, ainda sem id, deixa o botão desligado.

---

### Task 1: A regra pura da equipe

**Files:** Create `server/src/domain/tamers/tamer-team.ts` and `tamer-team.spec.ts`.

**Produces:** `tamerTeamError(input: {size: number; creatures: {speciesId: number; level: number}[]}, speciesIds: ReadonlySet<number>): string | null`, the constants `MAX_TAMER_CREATURES = 6`, `MAX_TAMER_LEVEL = 100`, and the exported message constants.

- [ ] Write the tests, one per message of RF-01 in that order of precedence, plus a valid 3×3 with 3 creatures → `null`.
- [ ] Run `npx vitest run src/domain/tamers/tamer-team.spec.ts`: FAIL.
- [ ] Implement.
- [ ] Run again: PASS.

### Task 2: As rotas do editor

**Files:** Create `server/src/editor/tamers-editor.{controller,service,dto}.ts` and `server/test/tamers-editor.e2e-spec.ts`. Modify `editor.module.ts` and `vitest.config.e2e.ts`.

**Consumes:** Task 1.

**Produces:**
- `GET /v1/editor/islands/:id/tamers` → `{tamers: [{npc_id, tamer_id}]}`;
- `GET|PUT|DELETE /v1/editor/tamers/:npcId`, with the body and the errors of RF-03 to RF-05.

The `PUT` runs in `prisma.$transaction`: `tamer.upsert` by `npcId`, `tamerCreature.deleteMany`, then `createMany` with `position` = index + 1.

- [ ] Write the e2e. It needs:
  - two islands created through `/v1/editor/islands`;
  - a NPC of its own;
  - an Arena row pointing to a Domador of its own, with an interior created through `/v1/editor/interiors` and deleted in `afterAll`;
  - a `player_tamer_wins` row made with a test player.
  
  Cover:
  - creating;
  - the island list;
  - swapping the team (same id, win kept);
  - another island → 409;
  - Arena boss `PUT` and `DELETE` → 409;
  - a bad team → 400;
  - a missing island → 400;
  - a missing NPC → 404;
  - `DELETE` (the win rows gone; a second `DELETE` → 404);
  - a token outside `MAP_EDITOR_USER_IDS` → 404.
- [ ] Run `npx vitest run -c vitest.config.e2e.ts test/tamers-editor.e2e-spec.ts`: FAIL.
- [ ] Implement.
- [ ] Run it, plus `npm run lint` and `npm run typecheck`: PASS.

### Task 3: A janela Domador no F2

**Files:** Create `client/tools/map_editor/tamer_window.gd`. Modify `editor_api.gd`, `npc_panel.gd` and `npc_list_row.gd`.

**Consumes:** Task 2's routes.

**Produces:**
- `EditorApi.island_tamers(island_id)`, `read_tamer(npc_id)`, `save_tamer(npc_id, body)` and `delete_tamer(npc_id)`;
- `TamerWindow` with `setup(npc_id: int, island_id: int, tamer: Variant)`, `body() -> Dictionary` and the signal `saved(text: String)`.

The window is built in code like the other panels. `body()` returns `{island_id, size, counts_for_unlock, creatures:[{species_id, level}]}` in row order.

- [ ] A temporary headless scene in a folder of my own:
  - builds a `TamerWindow` with a fake tamer;
  - moves a row down, changes a level and the size;
  - asserts the `body()`;
  - asserts that a `NpcListRow` marked as Domador shows "· Domador".
  
  It is deleted afterwards.
- [ ] Implement, open the editor scene headless with no script errors, and delete the scene.
