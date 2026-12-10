# 02. A Pérola no topo da Home e no F5

- **Status:** planejada
- **Depende de:** [01](01-pearl-balance.md), [hub-start/15](../hub-start/15-figma-hud-v2.md)

## Contexto

O jogador precisa ver as Pérolas que tem, sempre ao lado das moedas e sem confundi-las com elas. O dono decide cada peça da HUD vendo uma prévia antes, então esta fase começa pelas prévias e só mexe na Home depois do "aplica".

## Escopo

- O ícone `res://assets/ui/hud_icons/pearl.png`.
- A pílula das Pérolas: uma variação da `HubCoins` (`client/screens/hub/hub_coins.gd`), com as cores da Pérola no lugar do dourado.
- `client/screens/hub/hub_screen.gd`, que põe a pílula no topo.
- `client/screens/hub/hub_debug_panel.gd`: a página Pérolas no F5.

## Fora do escopo

- A Loja ([03](03-pearl-shop.md)).
- O "+" abrir os pacotes ([04](04-google-play.md)).

## Requisitos

- **RF-01:** antes de mexer na Home, Claude renderiza numa cena temporária (`client/zz_tmp_check`, apagada no fim) e manda ao dono:
  - de 2 a 4 ícones de Pérola, feitos no Godot ou no PixelLab, no tamanho do `coin.png`;
  - depois do ícone escolhido, a pílula das Pérolas ao lado da pílula das moedas, no topo da Home inteira.
- **RF-02:** a pílula mostra o saldo como a das moedas (o número encolhe a fonte para caber) e muda com o `Session.player_changed`.
- **RF-03:** tocar na pílula abre a Loja; a [fase 3](03-pearl-shop.md) faz ela abrir já no filtro Pérolas. Até a fase 4, o "+" faz o mesmo.
- **RF-04:** a cor da pílula é clara e perolada, longe do dourado das moedas e do azul da HUD. O tom exato sai da prévia aprovada.
- **RF-05:** o F5 ganha a página Pérolas, com o saldo e os botões +10, +100 e +1.000, que chamam a rota de teste.

## Critérios de aceite

- [ ] O dono escolheu o ícone e aprovou a pílula pelas prévias, antes da mudança na Home.
- [ ] A Home mostra as duas pílulas sem cortar o perfil nem a engrenagem, na tela de 720 de largura.
- [ ] O +100 do F5 muda o número da pílula na hora.
- [ ] Tocar na pílula abre a Loja.
