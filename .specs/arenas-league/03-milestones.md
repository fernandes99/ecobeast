# 03. Marcos e Loja por insígnias

- **Status:** concluída (aprovada pelo dono em 2026-12-05; falta o dono decidir quais itens pedem insígnias)
- **Depende de:** [02-arena-gate](02-arena-gate.md), [tamer-level](../tamer-level/)

## Contexto

Ver o [README](README.md) e a [arquitetura](architecture.md). Esta fase dá recompensas pelo caminho das insígnias e deixa a Loja exigir insígnias para vender um item.

## Requisitos

- **RF-01:** a migration `badge_milestones` cria:
  - `badge_milestones` (`badges` único e maior que 0, `coins`, `item_id` e `item_quantity` juntos ou nulos), com 3 marcos para começar:
    - 3 insígnias: 500 moedas e 3 Esferas Reforçadas;
    - 6 insígnias: 1.000 moedas e 2 Esferas Supremas;
    - 9 insígnias: 2.000 moedas e 4 Esferas Supremas;
  - `player_badge_milestones`, os marcos já pagos;
  - `items.required_badges`, nulo em todos os itens para começar.
- **RF-02:** a regra pura `milestonesReached(before, after, milestones)`.
- **RF-03:** a primeira vitória contra um Mestre paga os marcos ainda não pagos até a nova contagem, na mesma transação: as moedas, o item (que também conta para as missões de "Encontre X item") e a linha em `player_badge_milestones`. A resposta da luta traz `milestones`, e uma revanche não paga nada.
- **RF-04:** `POST /v1/me/shop/buy` recusa com 409 "Esse item pede N insígnias." quando o Domador tem menos que o pedido. A tela da Loja esconde esses itens, pelo `badges` do jogador.
- **RF-05:** `GET /v1/me/badges` traz `milestones`, cada um com `granted`. O Estojo os lista, com o pago marcado.
- **RF-06:** o fim da luta mostra cada marco: "3 insígnias: +500 moedas e 3 Esfera Reforçada".

## Critérios de aceite

- [x] O teste de unidade do `milestonesReached`.
- [x] O e2e no `arenas.e2e-spec.ts` (depois do "Aplicar"): a 3ª insígnia paga o marco, a revanche não paga, e a Loja recusa o item que pede insígnias.
- [x] Uma cena sem janela confere o texto do marco, a lista no Estojo e que as telas compilam.
- [ ] O dono confere no jogo e decide quais itens pedem insígnias, pelo painel.

## Notas da implementação

- Um marco criado depois, com menos insígnias que as que o Domador já tem, é pago na próxima insígnia.
- A coluna nova no catálogo dos itens faz o jogo mostrar "Erro nos dados do jogo" até a migration ser aplicada.
