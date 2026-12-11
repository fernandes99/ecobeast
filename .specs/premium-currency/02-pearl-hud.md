# 02. A Pérola no topo da Home e no F5

- **Status:** concluída
- **Depende de:** [01](01-pearl-balance.md), [hub-start/15](../hub-start/15-figma-hud-v2.md)

## Contexto

O jogador precisa ver as Pérolas que tem, sempre ao lado das moedas e sem confundi-las com elas. O dono decide cada peça da HUD vendo uma prévia antes, então esta fase começa pelas prévias e só mexe na Home depois do "aplica".

## Escopo

- O ícone `res://assets/ui/hud_icons/pearl.png`.
- A pílula das Pérolas: a mesma `HubCoinPill` das moedas (`client/screens/hub/hub_coin_pill.gd`), que passa a receber o ícone.
- `client/screens/hub/hub_screen.gd`, que põe a pílula no topo.
- `client/screens/hub/hub_debug_panel.gd`: as Pérolas na página Moedas do F5.

## Fora do escopo

- A Loja ([03](03-pearl-shop.md)).
- O "+" abrir os pacotes ([04](04-google-play.md)).

## Requisitos

- **RF-01:** antes de mexer na Home, Claude renderiza numa cena temporária (`client/zz_tmp_check`, apagada no fim) e manda ao dono:
  - de 2 a 4 ícones de Pérola, feitos no Godot ou no PixelLab, no tamanho do `coin.png`;
  - depois do ícone escolhido, a pílula das Pérolas ao lado da pílula das moedas, no topo da Home inteira.
- **RF-02:** a pílula mostra o saldo como a das moedas (o número encolhe a fonte para caber) e muda com o `Session.player_changed`.
- **RF-03:** tocar na pílula abre a Loja; a [fase 3](03-pearl-shop.md) faz ela abrir já no filtro Pérolas. Até a fase 4, o "+" faz o mesmo.
- **RF-04:** as duas pílulas são iguais, com o fundo azul-marinho translúcido de hoje, e se distinguem pelo ícone. Ficam lado a lado, as moedas primeiro, as duas com 120 de largura e o número em 22 (antes, a das moedas tinha 138 e 24), para o nome do Domador não ser cortado.
- **RF-05:** a página Moedas do F5 ganha o saldo de Pérolas e os botões +10, +100 e +1.000, que chamam a rota de teste.

## Critérios de aceite

- [x] O dono escolheu o ícone e aprovou a pílula pelas prévias, antes da mudança na Home.
- [x] A Home mostra as duas pílulas sem cortar o perfil nem a engrenagem, na tela de 720 de largura (a prévia A, aprovada; a pílula desenhada pelo jogo bate com ela, e 99.999 ainda cabe).
- [ ] O +100 do F5 muda o número da pílula na hora (ligado pelo `Session.player_changed`; falta o dono conferir no jogo).
- [ ] Tocar na pílula abre a Loja (falta o dono conferir no jogo).

## O que mudou na implementação

- **O ícone é do dono.** As 4 opções desenhadas por script foram recusadas, e o dono mandou uma folha dele em pixel art com contorno preto: o diamante, a pérola, o raio, o presente e as espadas cruzadas. Os 5 foram recortados e salvos em 200x200 em `client/assets/ui/hud_icons/` (`gem`, `pearl`, `energy`, `gift` e `swords_pixel`, para não trocar o `swords.png` que já está em uso). A Pérola é a `pearl.png`.
- **A arrumação:** o dono escolheu as duas pílulas lado a lado (a prévia A). A outra opção era a das Pérolas embaixo da das moedas, com a barra de XP mais curta.
- **O F5:** as Pérolas entraram na página Moedas, e não numa página nova, porque o `_add_coins` já tem o tratamento de erro e o bloqueio dos botões.
