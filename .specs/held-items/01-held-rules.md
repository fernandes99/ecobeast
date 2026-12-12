# 01. Os itens equipáveis no servidor

- **Status:** concluída; o dono conferiu no jogo
- **Depende de:** [inventory-shop](../inventory-shop/README.md) (os itens, a Loja e a Mochila), [team-and-storage](../team-and-storage/README.md) (as rotas da equipe), [progression](../progression/README.md) (o XP da luta) e [board-battle/02](../board-battle/02-board-engine.md) (o motor do tabuleiro)

## Contexto

Ver o [README](README.md).

## Requisitos

**Catálogo**

- **RF-01:** As colunas `items.xp_boost` (`xpBoost Float?`, `CHECK > 0`) e `items.end_turn_heal` (`endTurnHeal Int?`, `CHECK > 0`). `xp_boost` multiplica o XP de quem segura; `end_turn_heal` é o divisor do HP máximo curado no fim da vez (16 cura 1/16). Os itens sem o efeito ficam com nulo.
- **RF-02:** A categoria 5, `held`, "Equipáveis", com `sort_order` 5.
- **RF-03:** Os 2 itens, na categoria 5:

| id | slug | Nome | Descrição | Preço | `sort_order` | `xp_boost` | `end_turn_heal` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 19 | `apprentice_ribbon` | Fita do Aprendiz | Equipada num Ecobeast, faz ele ganhar 5% a mais de XP nas lutas. | 1500 | 19 | 1,05 | nulo |
| 20 | `restoring_sap` | Seiva Restauradora | Equipada num Ecobeast, recupera 1/16 do HP dele no fim de cada vez na luta. | 2000 | 20 | nulo | 16 |

- **RF-04:** Um item é equipável quando tem `xp_boost` ou `end_turn_heal`.
- **RF-05:** `creature_instances.held_item_id` vira uma FK para `items` (`onDelete: Restrict`), e o `CHECK (held_item_id IS NULL)` da migration `init` sai.

**Equipar**

- **RF-06:** `POST /v1/me/items/hold`, com `{ creature_uid, item_id }`, onde `item_id` nulo tira o item. Vale para um Ecobeast da equipe ou do Santuário. Responde o `PlayerResponseDto`, com o `held_item_id` e a Mochila (`inventory`) atualizados.
- **RF-07:** Equipar tira 1 do item da Mochila. Se o Ecobeast já segurava outro, o antigo volta para a Mochila na mesma transação. Tirar devolve o item. Equipar o mesmo item que ele já segura, ou tirar de quem não segura nada, não muda nada e responde o jogador.
- **RF-08:** Recusas, sem mudar nada:

| Situação | Recusa |
| --- | --- |
| O Ecobeast não existe ou é de outro Domador | `CREATURE_NOT_FOUND` (404) |
| O item não existe | "Esse item não existe." (`INVALID_ITEM`, 400) |
| O item não é equipável | "Esse item não pode ser equipado." (`NOT_HOLDABLE`, 409) |
| O item não está na Mochila | "Você não tem esse item." (`NO_ITEM`, 409) |

- **RF-09:** A rota descarta a luta aberta, sem gravar nada dela, como as outras rotas da equipe. Sem isso, o fim da luta regravaria a Mochila de antes.
- **RF-10:** Soltar um Ecobeast (`POST /v1/me/team/release`) devolve o item dele para a Mochila, na mesma transação.
- **RF-11:** O item fica com o Ecobeast ao ir para o Santuário, ao voltar e ao evoluir.

**Luta**

- **RF-12:** O `Combatant` ganha `heldItemId?: number`, lido por `toCombatant`. Os Ecobeasts do jogador e o time do outro Domador no competitivo lutam com o item. O Domador sombra, os Domadores NPC e os selvagens não têm item.
- **RF-13:** XP: no `awardXp`, a parte de cada um que recebe é multiplicada pelo `xp_boost` do item dele e arredondada para baixo. O evento `xp_gained` traz a conta com o bônus. Sem item, a parte não muda.
- **RF-14:** Cura: no `endVez`, logo depois de `applyInvigoratedHeal`, quem age e está de pé, com um item de `end_turn_heal`, recupera `max(1, floor(hp máximo / end_turn_heal))`, até o HP máximo. Sai o evento `held_heal`: `{ type, side, position, item_id, amount, hp }`. Com o HP cheio, não sai nada.
- **RF-15:** O estado mandado ao cliente traz `held_item_id` (nulo sem item) em cada Ecobeast visível, dos dois lados.
- **RF-16:** O item segurado não é gasto: ele não sai da `bag` da luta e não aparece na Mochila da luta.

## Critérios de aceite

- [x] Unidade (`experience.spec.ts`): com a Fita, a parte de XP é multiplicada por 1,05 e arredondada para baixo; sem item, não muda; dois que dividem o XP, só um com a Fita, recebem partes diferentes.
- [x] Unidade (`held-heal.spec.ts`): a Seiva cura 1/16 no fim da vez de quem segura, no mínimo 1, sem passar do máximo, depois do dano de veneno; não cura com o HP cheio, nem quem caiu, nem no fim da vez de outro Ecobeast.
- [x] Unidade: um selvagem e um Ecobeast de Domador NPC não têm item.
- [x] E2e (`held-item.e2e-spec.ts`): equipar (a Mochila perde 1), trocar pela Seiva (a Fita volta), tirar (a Seiva volta), equipar no Santuário, as 4 recusas, e soltar um Ecobeast com item devolve o item.
- [x] E2e: numa luta de Explorar, o estado traz `held_item_id`, e o XP do fim da luta conta a Fita.
- [x] O `GET /v1/catalog` traz a categoria 5 e os itens 19 e 20 com as colunas novas.
- [x] Lint, typecheck, `npm test` e os e2e tocados passam. A suíte e2e inteira roda uma vez no fim.

## Desenho técnico

- `prisma/schema.prisma`: `xpBoost Float? @map("xp_boost")` e `endTurnHeal Int? @map("end_turn_heal")` em `Item`, com os comentários `/// CHECK > 0 (migration held_items)`; a relação `heldItem Item?` em `CreatureInstance`, e o comentário antigo do `heldItemId` sai.
- A migration `<data>_held_items` (SQL à mão + `migrate deploy`): as 2 colunas e os `CHECK`, o `DROP CONSTRAINT creature_instances_held_item_id_check`, a FK, a categoria 5 e os 2 itens, com o `setval`. O `seed-data/items.json` ganha `"xp_boost": null, "end_turn_heal": null` em cada linha, na ordem das colunas, como nas Frutas, por causa do `bundle.e2e-spec.ts`.
- `src/domain/items/held-item.ts`: a regra pura de equipar (`holdChange`: o que sai e o que volta para a Mochila), o `isHoldable` e a recusa `NOT_HOLDABLE`.
- `src/inventory/`: a rota `items/hold` (ao lado da `items/use`), o `HoldItemBodyDto` e o `hold` do serviço, com o descarte da luta aberta; o `giveItem`, que devolve 1 item à Mochila.
- `src/team/team.service.ts`: o `release` devolve o item pelo `giveItem`.
- `src/domain/battle/types.ts`: `heldItemId?: number` em `Combatant`, `xpBoost?` e `endTurnHeal?` em `BattleItem`, e o evento `held_heal`.
- `src/battle/battle-catalog.ts`: as 2 colunas na leitura dos itens.
- `src/battle/battle.mapper.ts`: `heldItemId` em `toCombatant` e `held_item_id` em `toVisibleCreature`; `battle.dto.ts`: o campo.
- `src/domain/battle/experience.ts`: o multiplicador no `awardXp`.
- `src/domain/battle/status.ts` (ao lado de `applyInvigoratedHeal`): `applyHeldHeal`, chamada pelo `endVez` do `board-engine.ts`.
- `GDD.md`: a categoria Equipáveis na tabela de itens, e o item equipado no XP e na luta.
- `.specs/inventory-shop/architecture.md`, `.specs/board-battle/architecture.md` e `.specs/progression/` (onde estiver a conta do XP): as colunas, o evento e o bônus.

## Verificação

- `npm run lint`, `npm run typecheck` e `npm test` em `server/`.
- `npx vitest run -c vitest.config.e2e.ts test/held-item.e2e-spec.ts`, o e2e da luta no tabuleiro, o da equipe, o dos itens e o do catálogo; a suíte inteira no fim.

## Tarefas

- [x] Testes do XP, da cura e da regra de equipar, vendo falhar.
- [x] A migration, o catálogo da luta e os tipos.
- [x] A rota de equipar, o soltar e o e2e.
- [x] O XP e a cura no motor.
- [x] O GDD e as arquiteturas citadas.

## Decisões da implementação

- **A rota mora na Mochila, `POST /v1/me/items/hold`**, ao lado da `items/use`, e não em `/v1/me/held-item`: o `InventoryService` já tem a leitura do item e o gasto da Mochila. O corpo usa `creature_uid`, como a `items/use`.
- **As recusas seguem as da `items/use`:** o item inexistente é 400 (`INVALID_ITEM`), e sem o item ou item que não se equipa é 409, como "Não teria efeito.".
- **`xpBoost` e `endTurnHeal` são opcionais em `BattleItem`**, como o `captureBoost` das Frutas: os testes e as lutas que montam itens à mão continuam sem eles.
- **O `heldItemId` só entra no `Combatant` quando há item**, para os testes que comparam o combatente inteiro não mudarem.
- **O `seed-data/items.json` ganhou `"xp_boost": null, "end_turn_heal": null` em cada linha**, sem os 2 itens novos, como nas Frutas.
- **O espelho do catálogo do cliente (`catalog_schema.gd`) ganhou as 2 colunas nesta fase:** o `CatalogValidator` recusa coluna desconhecida, e a migration já estava no banco compartilhado.
- **Conferência:** os testes de `held-item.spec.ts`, `held-heal.spec.ts` e os 4 novos de `experience.spec.ts` foram escritos antes do código e falharam; depois, passaram. O `held-item.e2e-spec.ts` passou nos 7 casos, com a luta em que o XP conta a Fita. Lint e typecheck sem avisos; na unidade (1491 testes), só falhou o "a Colina fica de 5% a 15%" do gerador de mapas, a instabilidade de sempre. Nos e2e do catálogo, do banco, da Loja, dos itens, da equipe, da luta, do competitivo, do jogador e do seed, só falhou uma vez o "as Técnicas vêm com o PP cheio e o Traço não é oculto" do `player.e2e-spec.ts`, que passou sozinho em seguida, sem relação com os itens.
