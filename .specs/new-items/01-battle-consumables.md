# 01. Os consumíveis da luta no servidor

- **Status:** feita; falta o dono conferir no jogo
- **Depende de:** [held-items](../held-items/README.md), [berries](../berries/README.md)

## Contexto

Hoje a luta aceita os Tônicos, o Bálsamo, as Esferas e as Frutas, e a Mochila cura fora dela. Esta fase cria as 4 categorias novas, as colunas dos consumíveis e os 7 itens ([architecture](architecture.md)), com as regras na luta e pela Mochila, e a rota de debug que dá itens.

## Escopo

- A migration: as categorias 6 a 9, as colunas `heal_percent`, `revive_percent`, `restores_pp`, `battle_stat_id`, `battle_stat_percent`, `battle_stat_max`, `sure_flee` e `calm_turns`, e os itens 22 a 28, sem `price`. Os espelhos do catálogo.
- As regras em `domain/items/use-item.ts` e `domain/items/battle-items.ts` (novo), com testes de unidade.
- A ação `item` da luta (`board-engine.ts`) e o `POST /v1/me/items/use`.
- `POST /v1/me/debug/items` (`item_id`, `quantity`), só com a `ENABLE_TEST_BATTLE` ligada, como a luta de teste.

## Fora do escopo

- A tela (fase 02), a origem e o preço.

## Requisitos

- **RF-01 (Tônico Total):** cura `heal_percent` do HP máximo e tira o status, na luta e fora dela. Com o HP cheio e sem status, "Não teria efeito.".
- **RF-02 (Sopro de Volta):** só num Ecobeast caído; ele volta com `revive_percent` do HP máximo (no mínimo 1). Fora da luta, pela Mochila. Na luta, num Ecobeast caído da equipe, que volta como reserva, fora do tabuleiro, e entra pela troca como os outros. Num Ecobeast de pé: "Ele ainda está de pé.".
- **RF-03 (Néctar das Técnicas):** enche o PP da Técnica em `skill_slot`. Com o PP cheio, "Não teria efeito.".
- **RF-04 (Pós):** na luta, em quem está no tabuleiro do lado do jogador; soma `battle_stat_percent` ao multiplicador de `battle_stat_id` desse Ecobeast até o fim da luta (o Pó de Fúria multiplica o Ataque por 1,05, 1,10 e 1,15). Depois de `battle_stat_max` do mesmo item no mesmo Ecobeast, "Não dá para usar mais nesta luta.". O multiplicador não muda os estágios de atributo das Técnicas e soma com eles.
- **RF-05 (Fumaça de Fuga):** só na luta contra selvagens; a fuga acontece sempre, até preso. Contra Domador: "Não dá para fugir agora.".
- **RF-06 (Apito Manso):** só contra selvagens, num selvagem no tabuleiro (`target`); ele perde as próximas `calm_turns` vezes dele (só espera, sem andar nem usar Técnica). Contra Domador: "Esse item não pode ser usado agora.".
- **RF-07 (o uso gasta a vez):** como os itens de hoje, usar qualquer um deles na luta gasta a vez do Ecobeast que usou.
- **RF-08 (os eventos):** `item_used` ganha os campos de cada efeito (`revived`, `pp_restored`, `stat_boost`, `fled`, `calmed`), e a vez perdida do Apito gera um evento `calmed_wait`.
- **RF-09 (debug):** `POST /v1/me/debug/items` soma itens à Mochila; para quem não está na lista, 403, como o `debug/coins`.

## Critérios de aceite

- [ ] Os testes de unidade cobrem cada item, as recusas e o teto dos Pós.
- [ ] Um e2e usa o Tônico Total e o Sopro de Volta pela Mochila, e o Néctar e um Pó na luta de teste, lendo os valores do catálogo.
- [ ] A fuga com a Fumaça dá certo num selvagem preso e é recusada contra um Domador.
- [ ] `GET /v1/catalog` traz as categorias, as colunas e os 7 itens; o jogo abre sem erro de validação do catálogo.
- [ ] Lint, tipos, unidade e e2e passam.

## Como ficou

- A migration `new_items_battle` cria as colunas `heal_percent`, `revive_percent`, `restores_pp`, `battle_stat_id`, `battle_stat_percent`, `battle_stat_max`, `sure_flee` e `calm_turns`, as categorias 6 a 9 e os itens 22 a 28, todos sem `price`.
- As regras moram em `domain/items/use-item.ts` e `battle-items.ts`; a luta recusa pelo `itemRefusal` do `board-engine.ts`, e o Apito pula a vez do inimigo pelo `calm_turns` do `Combatant`.
- A rota de debug ficou `POST /v1/me/debug/items` atrás da `ENABLE_TEST_BATTLE` (404 sem ela), como a luta de teste, e não da `MAP_EDITOR_USER_IDS`.
