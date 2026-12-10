# 04. Comprar Pérolas pelo Google Play

- **Status:** planejada (espera a Play Console do dono)
- **Depende de:** [01](01-pearl-balance.md), [02](02-pearl-hud.md), [release-flow](../release-flow/README.md)

## Contexto

Até aqui, as Pérolas só vêm da rota de teste. Esta fase liga o pagamento de verdade no Android: o jogador escolhe um pacote, paga pelo Google Play e o servidor confere a compra com o Google antes de dar as Pérolas.

## O que o dono precisa ter antes

Nada disso entra no repositório:

1. A conta de desenvolvedor no Google Play Console, que tem uma taxa única.
2. O perfil de pagamentos (a conta de comerciante) ligado a ela.
3. O app enviado pelo menos ao teste interno, com o próprio dono como testador.
4. Os produtos de compra única, um por pacote, criados na Play Console. O id de cada um é o `product_id` da tabela `pearl_packs`.
5. Uma conta de serviço do Google Cloud com acesso à Google Play Android Developer API, convidada na Play Console. A chave dela vai numa variável de ambiente do Render, nunca no repositório.

## Escopo

- O plugin oficial de pagamentos do Google Play para o Godot 4, na exportação Android.
- O catálogo `pearl_packs`.
- `server/src/pearls/`: a rota da compra e a checagem dos reembolsos.
- No jogo, a tela dos pacotes, que o "+" da pílula das Pérolas abre.

## Fora do escopo

- O iPhone.
- Pacotes com itens, assinaturas e passe.

## Requisitos

**Os pacotes**

- **RF-01:** a tabela `pearl_packs` no catálogo, com `id`, `product_id` (único), `pearls` (`CHECK ≥ 1`), `bonus_pearls` (`CHECK ≥ 0`) e `sort_order`. O preço não fica no banco: ele vem do Google, já na moeda do país do jogador.

**A compra**

- **RF-02:** o jogo pede os pacotes ao Google pelo plugin e mostra cada um com o preço que o Google devolve.
- **RF-03:** depois do pagamento, o jogo manda `product_id` e `purchase_token` para `POST /v1/me/pearls/purchase`.
- **RF-04:** o servidor consulta a compra na API do Google. Ele só dá as Pérolas se a compra estiver paga, for daquele produto e ainda não tiver sido consumida. Então soma `pearls + bonus_pearls` com uma linha `purchase` que guarda o `orderId` em `store_order_id`, e marca a compra como consumida no Google.
- **RF-05:** a mesma compra mandada duas vezes dá as Pérolas uma vez só, pelo `store_order_id` único entre as linhas `purchase`: o servidor olha o histórico antes de consultar o Google, e a segunda resposta devolve o `player` sem erro.
- **RF-06:** se o jogo fechar entre pagar e avisar o servidor, ao abrir de novo ele pede ao Google as compras ainda não consumidas e manda cada uma ao servidor.

**Os reembolsos**

- **RF-07:** uma vez por dia, o servidor lê as compras canceladas ou reembolsadas pela Voided Purchases API do Google. Para cada uma que ainda não tem linha `refund`, ele tira as Pérolas, até o saldo chegar a 0, e grava a linha `refund` com o mesmo `store_order_id`. Se o saldo não bastar, a linha registra o valor inteiro, e o saldo fica em 0.

## Critérios de aceite

- [ ] No teste interno, comprar o menor pacote soma as Pérolas e grava a linha `purchase`.
- [ ] Mandar o mesmo `purchase_token` duas vezes não soma de novo.
- [ ] Um token falso ou de outro produto dá 400 e não soma nada.
- [ ] Fechar o jogo logo depois de pagar e abrir de novo entrega as Pérolas.
- [ ] Reembolsar a compra na Play Console tira as Pérolas na checagem do dia seguinte.
- [ ] Nenhuma chave do Google no repositório.

## Em aberto

- Os pacotes e os valores em reais (do dono).
