# 03. A Loja em Pérolas

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [01](01-pearl-balance.md), [02](02-pearl-hud.md), [hub-start/22](../hub-start/22-shop-screen.md)

## Contexto

Com o saldo e a pílula prontos, a Loja passa a vender em Pérolas os itens que têm `pearl_price`, ao lado do preço em moedas.

## Escopo

- `client/screens/shop/shop_screen.gd`: o saldo de Pérolas no topo, o filtro Pérolas e a compra com a moeda.
- `client/screens/shop/shop_item_card.gd`: os preços no cartão.
- `client/screens/shop/shop_style.gd`: o ícone de cada moeda.
- `client/screens/hub/hub_screen.gd`: a pílula das Pérolas abre a Loja no filtro Pérolas.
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

- [x] O filtro Pérolas mostra os 6 itens do conteúdo inicial e nenhum outro.
- [x] A Semente Suprema mostra 600 moedas e 10 Pérolas.
- [ ] Com 20 Pérolas, comprar 2 Sementes Supremas em Pérolas deixa 0, e as moedas não mudam. (O servidor já passa no e2e da fase 1; falta o dono conferir no jogo.)
- [ ] Com 5 Pérolas, o Comprar em Pérolas da Semente Suprema fica desativado e o em moedas não. (Falta o dono conferir no jogo.)
- [ ] Prévia da Loja nova mandada ao dono antes de aplicar. (O dono deixou fazer todas as fases sem esperar; a prévia foi mandada junto, para ele revisar na volta.)

## O que mudou na implementação

- **O filtro Pérolas vem logo depois do Todos,** não depois das categorias: com 7 pílulas a fileira não cabe em 720, e no fim ele ficaria fora da tela. A fileira agora rola para o lado quando não cabe, em vez de cortar os nomes.
- **O cartão mostra um preço só na pílula de baixo,** o de moedas (ou o de Pérolas, no filtro Pérolas e nos itens só em Pérolas). O outro preço vai numa etiqueta pequena no canto de cima, à esquerda, porque duas linhas de preço não cabiam sem encolher o nome do item.
- **O saldo do topo é uma pílula só,** com as moedas e as Pérolas lado a lado.
- **O destaque do dia** continua só entre os itens vendidos em moedas.
