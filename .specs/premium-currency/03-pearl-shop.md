# 03. A Loja em Pérolas

- **Status:** planejada
- **Depende de:** [01](01-pearl-balance.md), [02](02-pearl-hud.md), [hub-start/22](../hub-start/22-shop-screen.md)

## Contexto

Com o saldo e a pílula prontos, a Loja passa a vender em Pérolas os itens que têm `pearl_price`, ao lado do preço em moedas.

## Escopo

- `client/screens/shop/shop_screen.gd`: o saldo de Pérolas no topo, o filtro Pérolas e os preços nos cartões.
- `client/screens/shop/shop_item_panel.gd`: o detalhe com a escolha da moeda.

## Fora do escopo

- Comprar Pérolas ([04](04-google-play.md)).
- Mudar os preços: eles vêm do catálogo.

## Requisitos

- **RF-01:** o topo da Loja mostra a pílula das Pérolas ao lado da das moedas, no mesmo `zoom` da Loja.
- **RF-02:** o filtro ganha a pílula "Pérolas", depois das categorias, que mostra só os itens com `pearl_price`. Ela aparece mesmo com o jogador sem Pérolas, e a Loja aberta pela pílula das Pérolas da Home começa nela.
- **RF-03:** o cartão de um item mostra o preço em moedas, o preço em Pérolas ou os dois, um em cada linha, cada um com o seu ícone.
- **RF-04:** no detalhe de um item com os dois preços, duas pílulas escolhem a moeda. A escolha começa em moedas, ou em Pérolas se a Loja foi aberta pelo filtro Pérolas. O total e o Comprar seguem a moeda escolhida.
- **RF-05:** o Comprar fica desativado quando a moeda escolhida não basta, como hoje com as moedas.
- **RF-06:** a compra chama `Session.buy_item` com a moeda escolhida; o "Item comprado!" e a atualização das pílulas são os de hoje.
- **RF-07:** se o servidor recusar ("Pérolas insuficientes." ou "Esse item não se compra com Pérolas."), a mensagem dele aparece como as outras recusas da Loja.

## Critérios de aceite

- [ ] O filtro Pérolas mostra os 6 itens do conteúdo inicial e nenhum outro.
- [ ] A Esfera Suprema mostra 600 moedas e 10 Pérolas.
- [ ] Com 20 Pérolas, comprar 2 Esferas Supremas em Pérolas deixa 0, e as moedas não mudam.
- [ ] Com 5 Pérolas, o Comprar em Pérolas da Esfera Suprema fica desativado e o em moedas não.
- [ ] Prévia da Loja nova mandada ao dono antes de aplicar.
