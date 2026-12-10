# 01. O saldo de Pérolas e a compra em Pérolas

- **Status:** concluída
- **Depende de:** [README](README.md), [architecture.md](architecture.md), [inventory-shop/02](../inventory-shop/02-shop.md)

## Contexto

Antes de qualquer tela, o servidor precisa guardar as Pérolas, registrar cada mudança, saber o preço de cada item em Pérolas e vender por ele. Esta fase faz tudo isso, mais a rota de teste que as fases 2 e 3 usam para ter Pérolas sem pagar.

## Escopo

- `server/prisma/schema.prisma` e a migration `pearls`: `players.pearls`, a tabela `pearl_ledger` com o enum `pearl_reason`, `items.pearl_price` e o contador `pearls_spent`.
- `server/prisma/seed-data/items.json` e `counters.json`, com os mesmos valores da migration.
- `server/src/pearls/pearls.ts`: o `changePearls`.
- `server/src/inventory/` (a compra com `currency`) e `server/src/player/` (o `pearls` no `PlayerDto` e a rota `debug/pearls`).
- `server/src/catalog/catalog-tables.ts` (o `pearl_price` no catálogo).
- `client/core/data/catalog_schema.gd`, o `Item` e o `Player` do jogo, o `buy_item` do `GameService`, do `ApiGameService` e da `Session` e o `debug_add_pearls` que o F5 da fase 2 usa (só os dados, sem tela).
- `.specs/glossary.md` (a Pérola).

## Fora do escopo

- A pílula, o ícone e o F5 ([02](02-pearl-hud.md)).
- A Loja ([03](03-pearl-shop.md)).
- O Google Play ([04](04-google-play.md)).

## Requisitos

- **RF-01:** `players.pearls`, `pearl_ledger`, `pearl_reason` e `items.pearl_price`, com os `CHECK`, os índices e as FKs da [arquitetura](architecture.md). A migration é escrita à mão e aplicada com `migrate deploy`.
- **RF-02:** a migration põe os `pearl_price` do [conteúdo inicial](architecture.md#conteúdo-inicial) e a linha `pearls_spent` em `counters`.
- **RF-03:** o `changePearls` roda dentro da transação de quem chama, nunca deixa o saldo negativo e sempre grava a linha do histórico com o `balance_after` certo.
- **RF-04:** o `PlayerDto` traz `pearls`, e o `GET /v1/me` também.
- **RF-05:** o `GET /v1/catalog` traz `pearl_price` em cada item (nulo quando não há).
- **RF-06:** `POST /v1/me/shop/buy` aceita `currency` (`"coins"` ou `"pearls"`, sem ela `"coins"`); outro valor dá 400. A compra em moedas não muda em nada.
- **RF-07:** a compra em Pérolas desconta `pearl_price × quantity`, põe o item na Mochila, avisa as missões, soma o `pearls_spent` e grava a linha `spend` com o `item_id` e a `quantity`, tudo numa transação.
- **RF-08:** item sem `pearl_price` dá 409 "Esse item não se compra com Pérolas."; saldo curto dá 409 "Pérolas insuficientes."; o `required_badges` vale como nas moedas. Nos três casos, nada muda.
- **RF-09:** `POST /v1/me/debug/pearls` com `amount` de 1 a 100.000 soma as Pérolas, grava a linha `debug` e devolve o `player`. Sem `ENABLE_TEST_BATTLE`, a rota dá 404.
- **RF-10:** no jogo, o `Player` lê `pearls`, o `Item` lê `pearl_price`, e `Session.buy_item(item_id, quantity, currency)` manda a moeda. As telas de hoje continuam chamando sem a moeda.

## Critérios de aceite

- [x] Um Domador novo tem 0 Pérolas.
- [x] Com 30 Pérolas, comprar 2 Tônicos Fortes (5 cada) deixa 20, põe 2 Tônicos na Mochila e grava uma linha `spend` de −10 com `balance_after` 20.
- [x] Com 4 Pérolas, comprar 1 Tônico Forte dá "Pérolas insuficientes." e não muda o saldo, a Mochila nem o histórico.
- [x] Comprar a Esfera de Vínculo com `"pearls"` dá "Esse item não se compra com Pérolas.".
- [x] Comprar com `"coins"`, ou sem `currency`, continua igual a hoje.
- [x] Duas compras ao mesmo tempo com saldo para uma só: uma passa e a outra dá "Pérolas insuficientes.".
- [x] `debug/pearls` com 100 soma 100 e grava a linha `debug`. Com `ENABLE_TEST_BATTLE` desligada, dá 404 pelo mesmo `requireTestRoutes` das outras rotas de teste; os e2e rodam com ela ligada, como os das moedas.
- [x] Os e2e da compra em Pérolas, da rota de teste, do catálogo e dos contadores passam, e a suíte e2e inteira também.

## O que mudou na implementação

- O `PearlsService` virou a função `changePearls`, como a `giveItem` da Mochila: ela só precisa da transação, sem nada que o Nest injete.
- A migration tem a mesma data da `new_items_battle`, feita ao mesmo tempo por outra sessão. As duas não mexem nas mesmas colunas, e a ordem entre elas não importa.
