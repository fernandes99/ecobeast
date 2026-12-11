# 03. A recarga com Pérolas

- **Status:** concluída (conferida pelo dono no jogo em 2026-12-11)
- **Depende de:** [02](02-energy-hud.md), [premium-currency/01](../premium-currency/01-pearl-balance.md)

## Contexto

O dono escolheu a recarga direta: o "+" da pílula de energia troca Pérolas por energia num toque, sem item na Mochila. Esta fase faz a rota e liga o "+" e o aviso "Sem energia" a ela.

## Escopo

- `server/src/energy/`: a rota `POST /v1/me/energy/refill`.
- A migration `energy_refill`: o valor `energy` no enum `pearl_reason`.
- `.specs/premium-currency/architecture.md`: o `reason` `energy` na tabela do histórico.
- No jogo: o `refill_energy` no `GameService`, no `ApiGameService` e na `Session`; o painel de recarga (`EnergyRefillPanel`); o "+" da `HubEnergy`; e o botão Recarregar do `NoEnergyDialog`.

## Fora do escopo

- Comprar Pérolas com dinheiro ([premium-currency/04](../premium-currency/04-google-play.md)). Até lá, as Pérolas vêm do F5.
- O anúncio recompensado (`monetization`).

## Requisitos

- **RF-01:** `POST /v1/me/energy/refill`, sem corpo, segue a [arquitetura](architecture.md#a-recarga-com-pérolas): desconta `refill_pearl_price` pelo `changePearls` com `reason` `energy`, soma `refill_energy` até `energy_cap`, soma o `energy_bought` e devolve o `player`, tudo numa transação.
- **RF-02:** com Pérolas a menos, responde `409` "Pérolas insuficientes.". Quando a recarga passaria de `energy_cap`, responde `409` "A energia já está no máximo.". Nos dois casos, nada muda.
- **RF-03:** a recarga não mexe no `energy_at` além do que o `currentEnergy` devolveu. Se o saldo chegar a `max_energy` ou passar, o relógio para.
- **RF-04:** o "+" da pílula abre o painel de recarga, com "+10 de energia" e o preço em Pérolas lidos do catálogo, o saldo de Pérolas e o botão Recarregar. Com Pérolas a menos, o botão fica apagado e o painel diz quantas faltam.
- **RF-05:** o aviso "Sem energia" ganha o botão "Recarregar: +10 por ◌ 20", com os números do catálogo, que faz a mesma recarga e fecha o aviso.
- **RF-06:** depois da recarga, a pílula de energia e a de Pérolas mudam na hora, e o Explorar e o Desafiar voltam a acender.
- **RF-07:** o painel e o botão seguem a prévia aprovada pelo dono antes de entrar no jogo.

## Critérios de aceite

- [x] O dono aprovou o painel de recarga pela prévia.
- [x] Com 0 de energia e 30 Pérolas, recarregar deixa 10 de energia e 10 Pérolas, e grava a linha `energy` de −20 no histórico.
- [x] Com 95 de energia, recarregar dá "A energia já está no máximo.".
- [x] Com 10 Pérolas, o botão fica apagado e o painel diz "Faltam 10 Pérolas".
- [x] Duas recargas ao mesmo tempo com Pérolas para uma só: uma passa e a outra dá "Pérolas insuficientes.".
- [x] Os e2e da recarga passam, e a suíte e2e inteira também.
