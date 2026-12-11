# Arquitetura

O desenho que as quatro fases compartilham. O saldo de Pérolas só muda no servidor, sempre numa transação que também grava uma linha no histórico.

## O saldo

`players.pearls` (`Int`, padrão 0, `CHECK ≥ 0`), ao lado de `players.coins`. O `PlayerDto` ganha `pearls`, e o `Player` do jogo também (`client/domain/models/player.gd`).

## O histórico: `pearl_ledger`

Estado do jogador, não catálogo. Uma linha para cada vez que o saldo muda:

| Coluna | Tipo | Regra |
| --- | --- | --- |
| `id` | bigint | Chave |
| `player_id` | uuid | FK para `players`, `onDelete: Cascade` |
| `amount` | int | `CHECK ≠ 0`; positivo entra, negativo sai |
| `balance_after` | int | O saldo depois da linha |
| `reason` | enum `pearl_reason` | `purchase` (compra no Google), `spend` (gasto no jogo), `refund` (reembolso do Google), `grant` (dado pelo dono, à mão), `debug` (rota de teste), `energy` (a recarga de energia, [energy/03](../energy/03-energy-refill.md), sem `item_id` nem `quantity`) |
| `item_id` | int? | FK para `items`, `onDelete: Restrict`; só no `spend` da Loja |
| `quantity` | int? | `CHECK ≥ 1`; junto com o `item_id` |
| `store_order_id` | string? | O número do pedido do Google, no `purchase` e no `refund`; único junto com o `reason` (uma compra tem no máximo uma linha `purchase` e uma `refund`) |
| `created_at` | timestamptz | Padrão agora |

Índice em (`player_id`, `created_at`). Não há rota para ler o histórico: ele serve ao suporte e aos reembolsos, consultado pelo painel do Supabase.

O `grant` e o `debug` são separados de propósito: o `debug` só existe com `ENABLE_TEST_BATTLE`, e o `grant` é o dono dando Pérolas a alguém na produção, por exemplo depois de uma reclamação.

## Mexer no saldo

Uma função só, `changePearls(tx, playerId, amount, entry)` em `server/src/pearls/pearls.ts`, usada por todas as rotas, dentro da transação de quem chama. Ela devolve o saldo novo:

1. Faz um `updateMany` com `increment`; com `amount` negativo, condicionado a `pearls ≥ -amount`. Se nada mudar, lança `NOT_ENOUGH_PEARLS` ("Pérolas insuficientes.").
2. Lê o saldo novo, que a linha travada pelo `update` garante, e grava a linha em `pearl_ledger` com ele no `balance_after`.

O reembolso da [fase 4](04-google-play.md) é a exceção: ele tira só o que houver, sem deixar o saldo negativo.

## O preço: `items.pearl_price`

`Int?`, `CHECK ≥ 1`, ao lado de `items.price`. Um item pode ter só `price`, só `pearl_price`, os dois ou nenhum. A coluna entra no `GET /v1/catalog` e no espelho `client/core/data/catalog_schema.gd`.

A regra de que **todo item vendido em Pérolas também se ganha jogando** não é um `CHECK`, porque um item pode vir de missão ou da exploração sem ter `price`. Ela é uma regra de conteúdo, conferida por quem põe o `pearl_price`.

## Comprar na Loja

`POST /v1/me/shop/buy` ganha `currency`: `"coins"` (padrão, a compra de hoje) ou `"pearls"`.

- Com `"pearls"`, o item sem `pearl_price` dá 409 "Esse item não se compra com Pérolas.".
- O `required_badges` vale nas duas moedas: pagar não pula a progressão das Arenas.
- O resto é igual à compra de hoje: põe o item na Mochila, avisa as missões e conta o gasto, com o contador novo `pearls_spent` (id 19 em `counters`, "Pérolas gastas", `subject` `none`) no lugar do `coins_spent`.
- O histórico ganha uma linha `spend` com o `item_id` e a `quantity`.

## A rota de teste

`POST /v1/me/debug/pearls` com `amount` de 1 a 100.000. Como a `debug/coins`, só existe com `ENABLE_TEST_BATTLE` e devolve o `player`. O histórico ganha uma linha `debug`.

## Conteúdo inicial

Tudo _a revisar_ pelo dono. A conta de partida é 1 Pérola ≈ 60 moedas, com os itens de mais valor saindo um pouco mais barato em Pérolas. Os itens baratos (Esferas comuns, Tônico Leve e Frutas) ficam só em moedas.

| `id` | Item | `price` | `pearl_price` |
| --- | --- | --- | --- |
| 3 | Semente Suprema | 600 | 10 |
| 5 | Tônico Forte | 300 | 5 |
| 6 | Bálsamo Puro | 150 | 3 |
| 19 | Fita do Aprendiz | 1.500 | 25 |
| 20 | Seiva Restauradora | 2.000 | 30 |
| 21 | Pingente do Afeto | 1.500 | 25 |

Todos já se compram com moedas, então cumprem a regra de também se ganhar jogando.

## No jogo

- `Session.player_changed` já avisa as telas quando o `player` muda; as Pérolas vêm junto.
- `Session.buy_item(item_id, quantity, currency)` ganha o terceiro argumento, com `&"coins"` de padrão, e o `GameService.buy_item` também.
- O ícone fica em `res://assets/ui/hud_icons/pearl.png`, ao lado do `coin.png`.

## O glossário

`.specs/glossary.md` ganha **Pérola**: a moeda paga, só conseguida com dinheiro de verdade.
