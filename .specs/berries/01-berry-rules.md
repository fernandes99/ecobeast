# 01. As Frutas no servidor

- **Status:** concluída; o dono conferiu no jogo
- **Depende de:** [capture](../capture/README.md) (a chance de captura), [board-battle/02](../board-battle/02-board-engine.md) (o motor do tabuleiro) e [inventory-shop](../inventory-shop/README.md) (os itens, a Loja e a Mochila)

## Contexto

Ver o [README](README.md).

## Requisitos

**Catálogo**

- **RF-01:** A coluna `items.capture_boost` (`captureBoost Float?`), com `CHECK > 0`. Ela é o multiplicador da fruta na chance de captura. Os itens que não são fruta ficam com nulo.
- **RF-02:** A categoria 4, `berry`, "Frutas", com `sort_order` 4.
- **RF-03:** As 2 frutas, na categoria 4:

| id | slug | Nome | Descrição | Preço | `sort_order` | `capture_boost` |
| --- | --- | --- | --- | --- | --- | --- |
| 17 | `wild_berry` | Amora Silvestre | Lançada num Ecobeast selvagem, deixa a captura um pouco mais fácil até o fim da luta. | 50 | 17 | 1,1 |
| 18 | `sweet_berry` | Pitanga Doce | Mais doce que a Amora: lançada num Ecobeast selvagem, deixa a captura mais fácil até o fim da luta. | 120 | 18 | 1,2 |

- **RF-04:** O `GET /v1/catalog` traz `capture_boost` em cada item. A tabela genérica do catálogo já faz isso sem código novo.

**Luta**

- **RF-05:** A ação `{ type: 'berry', item_id, target }` só vale em `choose_action`. `target` é o hexágono do selvagem.
- **RF-06:** Recusas, sem gastar a vez nem a fruta, nesta ordem:

| Situação | Recusa |
| --- | --- |
| A luta é contra um Domador (inclui o competitivo) | "Frutas só funcionam em Ecobeasts selvagens." |
| O item não está na `bag`, ou não existe | "Você não tem esse item." (`NO_ITEM`) |
| O item não tem `capture_boost` | "Esse item não pode ser usado agora." (`CANNOT_USE`) |
| Não há selvagem em pé no hexágono | A recusa da Semente (`NO_ENEMY_THERE`) |
| O selvagem tem `capture_rate` 0 | "Esse Ecobeast não pode ser capturado." (`NOT_CAPTURABLE`) |
| O selvagem já tem uma marca de `capture_boost` igual ou maior | "Esse Ecobeast já comeu uma fruta igual ou melhor." |

- **RF-07:** As ações `item` e `capture` continuam recusando a fruta: a `item` porque ela não cura, e a `capture` porque ela não tem `capture_bonus`.
- **RF-08:** Sem recusa, a fruta sai da `bag` (`quantity − 1`, `used + 1`), o selvagem guarda a fruta em `berryItemId` (no `Combatant`), e sai o evento `berry_eaten`: `{ type, side: 'player', position, item_id, target }`, com `position` sendo quem lançou e `target` a posição do selvagem. Depois a vez termina, como depois de um item.
- **RF-09:** Lançar a fruta não usa o corpo: vale mesmo com quem lança Atordoado, Preso ou dormindo, como o item e a Semente. Se quem lança também andou na vez, o andar vem antes.
- **RF-10:** A marca vale até o fim da luta. Uma fruta mais forte troca a marca.
- **RF-11:** `captureChance` ganha `berryBoost` (padrão 1), mais um multiplicador antes do teto de 1. A Semente usa o `capture_boost` da fruta em `berryItemId`, ou 1 sem marca.
- **RF-12:** O estado mandado ao cliente traz, em cada Ecobeast visível do inimigo, `berry_item_id` (nulo sem marca).
- **RF-13:** O fim da luta grava a fruta gasta como grava todo item (`saveTeam`). Vitória, derrota, fuga e captura gravam, e a luta abandonada não grava nada.
- **RF-14:** Os contadores "Sementes usadas" e "Na primeira Semente" não contam a fruta.

## Critérios de aceite

- [x] Unidade (`capture.spec.ts`): `berryBoost` 1,2 multiplica a chance por 1,2, e o teto continua 1.
- [x] Unidade (`berry.spec.ts`): a fruta gasta a vez, sai da `bag`, marca o selvagem e emite `berry_eaten`.
- [x] Unidade: a Semente lançada depois da fruta usa a chance com o multiplicador. Um sorteio entre a chance sem fruta e a com fruta captura só com ela.
- [x] Unidade: as 6 recusas da tabela, sem gastar a fruta.
- [x] Unidade: uma fruta mais forte troca a marca, e uma igual é recusada.
- [x] Unidade: as ações `item` e `capture` recusam a fruta.
- [x] Unidade: quem lança dormindo ainda lança.
- [x] E2e (`board-battle.e2e-spec.ts`): numa luta de Explorar, lançar a fruta grava o gasto no fim da luta, e o estado traz `berry_item_id`.
- [x] O `GET /v1/catalog` traz a categoria 4 e as frutas 17 e 18 com `capture_boost`.
- [x] Lint, typecheck, `npm test` e os e2e tocados passam. A suíte e2e inteira roda uma vez no fim.

## Desenho técnico

- `prisma/schema.prisma`: `captureBoost Float? @map("capture_boost")` em `Item`, com `/// CHECK > 0 (migration berries)`.
- A migration `20270317000000_berries` (SQL à mão + `migrate deploy`): a coluna, o `CHECK`, a categoria 4 e as 2 frutas, com os `setval`. O `seed-data` fica como está, como no Rastro Tóxico: ele guarda a carga inicial.
- `src/domain/battle/capture.ts`: `berryBoost?: number` em `CaptureInput`, e a recusa `WILD_ONLY_BERRY`.
- `src/domain/battle/types.ts`: `captureBoost: number | null` em `BattleItem`, `berryItemId?: number` em `Combatant` e o evento `berry_eaten`.
- `src/domain/board/types.ts`: a ação `berry` em `BoardAction`.
- `src/domain/board/board-engine.ts`: `berryRefusal`, `throwBerry` e o multiplicador em `tryCapture`.
- `src/battle/battle-catalog.ts`: `captureBoost` na leitura dos itens.
- `src/battle/battle.mapper.ts` e `battle.dto.ts`: `berry_item_id` em `EnemyCreatureDto`.
- `src/board-battle/board-battle.dto.ts` e `board-battle.mapper.ts`: `berry` em `ACTION_TYPES`, o `item_id` e o `target` exigidos, e o `toBoardAction`.
- `GDD.md`: a categoria Frutas na tabela de itens, e o `bonusFruta` na fórmula da captura.
- `.specs/capture/architecture.md`: o multiplicador da fruta na fórmula.
- `.specs/board-battle/architecture.md`: a ação `berry` e o evento `berry_eaten`.

## Verificação

- `npm run lint`, `npm run typecheck` e `npm test` em `server/`.
- `npx vitest run -c vitest.config.e2e.ts test/board-battle.e2e-spec.ts` e o e2e do catálogo; a suíte inteira no fim.

## Tarefas

- [x] Testes da chance e da ação, vendo falhar.
- [x] O motor, os tipos e o DTO.
- [x] A migration, o catálogo da luta e o e2e.
- [x] O GDD e as arquiteturas citadas.

## Decisões da implementação

- **`captureBoost` é opcional em `BattleItem`** (`captureBoost?: number | null`): os testes e as lutas que montam itens à mão continuam sem a coluna, e a falta vale como "não é fruta".
- **O `seed-data/items.json` ganhou `"capture_boost": null` em cada linha**, sem as frutas: o `bundle.e2e-spec.ts` confere que as colunas do catálogo vêm na ordem do JSON, como já aconteceu com o `required_badges`. As frutas entram só pela migration, como o Rastro Tóxico.
- **`berry_item_id` também vai, nulo, nos Ecobeasts do jogador:** o DTO do jogador reaproveita o do inimigo (`toVisibleCreature`).
- **A recusa de hexágono vazio vem antes da de `capture_rate`**, como na Semente.
- **Conferência:** os 10 testes de `berry.spec.ts` e os 2 novos de `capture.spec.ts` foram escritos antes do código e falharam; depois, passaram. O e2e da fruta (lançar, ver `berry_item_id`, capturar e conferir a fruta gasta no banco) passou com os 31 do `board-battle.e2e-spec.ts`, e os e2e do catálogo, da Loja, dos itens, do banco e dos contadores também. Lint e typecheck sem avisos. Na suíte inteira, a unidade (1474 testes) só falhou no "a Colina fica de 5% a 15%" do gerador de mapas, e os e2e (853) só no "o Bestiário continua com a espécie capturada" do `team.e2e-spec.ts`; os dois passaram sozinhos em seguida, sem relação com as frutas.
