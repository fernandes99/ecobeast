# 13. A HUD da Home do protótipo do Figma

- **Status:** concluída (falta o dono conferir no celular)
- **Depende de:** [12-hud-icons](12-hud-icons.md)

## Contexto

Em 2026-12-04, o dono montou no Figma o protótipo da HUD da Home (arquivo *Ecobeast Brainstorm*, frame `HUB-HUD`, nó `141:225`) e pediu para chegar perto dele. A captura e os vetores do frame estão em `art-source/figma-hud/`.

O frame tem 720 × 1560. A largura é a mesma do jogo (720), então as medidas valem 1:1. O que sobra na altura é o celular mais comprido; o topo se prende em cima e a barra de abas embaixo.

O protótipo tem:

- **O topo (`Header`):**
  - o avatar redondo de 118 px, com o aro dourado e o miolo marrom;
  - o selo do nível de 35 px no canto de baixo à direita do avatar;
  - o nome em 32 px, marrom quase preto e sem contorno;
  - a barra de XP fina (458 × 12), com o "124 / 260" embaixo dela;
  - a pílula dourada das moedas, com a moeda, o número num fundo escuro e o "+";
  - a engrenagem de 48 px.
- **A coluna da direita:** o pergaminho (Missões) e o baú, ícones de 96 px soltos, sem fundo.
- **A equipe:** 6 círculos de 96 px, marrons a 40%, logo acima da barra.
- **A barra de baixo:** o fundo creme, o filete marrom em cima e um painel de cantos redondos com 5 ícones de 96 px sem nome.

Os ícones vêm do atlas *Fantasy RPG UI Icon Atlas*, a mesma folha de `art-source/hud-icons/sheet.webp`, só que em 1536 × 1024 (`art-source/figma-hud/2914d.png`).

As respostas do dono, em 2026-12-04:

- **A barra de baixo:** fica com as 5 abas de hoje (Loja, Refúgio, Home, Ecobeasts e Mochila), só com o visual do protótipo.
- **Explorar e Batalha:** ficam e ganham o estilo novo. Talvez sejam 2 ícones centralizados; o lugar fica a critério de Claude.
- **O baú:** abre uma tela nova de Recompensas, por enquanto provisória.
- **A fonte:** continua a Nunito. A Figtree do protótipo não entra.

## As cores do protótipo

| Uso | Cor |
| --- | --- |
| Degradê dourado (aro do avatar, selo, pílula, "+") | `#FFB92D` → `#FFC95C` até a metade e, com corte seco, `#FEB116` → `#EB9D00` |
| Contorno marrom (aros, pílula, barra de XP) | `#621A00` |
| Miolo do avatar | `#542710` |
| Miolo escuro (selo, número das moedas, "+") | `#3A332D` |
| Nome | `#2C1811` |
| Fundo da barra de XP | `#621A00` a 15% |
| Vaga da equipe | `#542710` a 40% |
| Barra de baixo | `#FFF7F0`, com o painel `#F3E7D7` (raio 24) e o filete `#451A00` |

## O topo aplicado (componente 1)

O dono aprovou a versão B da prévia (`art-source/figma-hud/preview_top_vs_figma.png`): de dia, tudo como no Figma; no céu escuro, o texto e a barra em creme com o contorno marrom.

- **RF-01 (as formas):** O `HudShape` (`client/ui/components/hud_shape.gd` e `hud_shape.gdshader`, novos) desenha as formas lisas da HUD no shader, pela distância até a borda, com o contorno por dentro. O dourado tem o corte seco no meio (`UiPalette.HUD_GOLD`). São três formas:
  - o disco;
  - a pílula das moedas (o disco à esquerda e a cápsula);
  - o retângulo de lados cortados por círculos (o fundo do número das moedas).
- **RF-02 (o perfil):** O `HubProfile` (refeito) tem:
  - o avatar redondo de 122 px, com o aro dourado e o miolo `#542710`, e dentro o busto do Domador (o `TamerSprite` 4 vezes, em pixels inteiros pelo `PixelSnap`), recortado no círculo e com o aro dourado desenhado por cima dele. O recorte usa uma textura de círculo, porque o `clip_children` do Godot ignora o alfa do shader do `HudShape`;
  - o selo do nível de 39 px no canto de baixo à direita, com o número branco em Nunito Black (22, ou 18 com dois algarismos);
  - o nome em Nunito Black 32, que para antes das moedas (`reserve_right`);
  - a barra de XP de 12 px, até 24 px antes da borda do topo, com o "atual / próximo" (ou "Máx.") embaixo dela.

  Tocar abre o Perfil.
- **RF-03 (o texto creme):** O nome, o XP e a barra ficam sempre em creme `#FFF7F0`, com o contorno marrom. Na prévia aprovada, isso valia só no céu escuro. Ao montar a coluna, a Home de verdade mostrou que o fundo do topo é a ilha verde, e não o céu do protótipo, e o nome marrom sumia de dia. O dono aprovou deixar o creme sempre.
- **RF-04 (as moedas):** O `HubCoins` (`client/screens/hub/hub_coins.gd`, novo) mostra a pílula do Figma: a moeda no disco marrom, o número branco centralizado no fundo escuro (em Nunito Black 16, que desce até 11 para um número longo caber antes do "+") e o "+" dourado no disco escuro. O "+" ainda não faz nada, e tocar em qualquer parte da pílula abre a aba Loja.
- **RF-05 (a engrenagem):** A engrenagem tem 48 px, na cor cheia, sem o apagado da fase 12. Fica 13 px à direita das moedas, e as duas ficam por cima do canto de cima à direita do perfil.
- **RF-06 (o topo):** O topo tem 40 px de folga dos lados e 16 px em cima, além da área segura. O pergaminho de Missões desce para baixo do topo, para não cobrir a ponta da barra de XP.
- **RF-07 (os ícones):** O `cut_icons.py` passa a ler `art-source/hud-icons/atlas.png`, a folha em 1536 × 1024 do Figma, e recorta de novo os 5 ícones da fase 12, maiores.

## Os outros componentes (2 a 5)

A coluna da direita teve a prévia aprovada. Depois, o dono pediu: "faça tudo, depois eu vejo como ficou". A equipe, o Explorar e a Batalha e a barra de abas entraram sem prévia, e a Home renderizada fica em `art-source/figma-hud/applied_home.png`.

- **RF-08 (a coluna da direita):** O pergaminho de Missões e o baú são ícones soltos de 96 px, com 12 px entre eles, abaixo do topo e alinhados à direita com a engrenagem. O "!" vermelho fica no canto do pergaminho quando alguma missão está pronta. O baú abre a tela provisória `placeholder` com o título "Recompensas".
- **RF-09 (a equipe):** As 6 vagas da `PartyBubble` têm 96 px, com 10 px entre elas.
  - O Ecobeast aparece no `CreatureFace`, com o selo dourado do nível no canto de baixo à direita (o mesmo do perfil, menor).
  - A vaga vazia é o disco marrom a 40% do protótipo.
  - A legenda "Nv. N" embaixo da bolinha sai.
  - O destaque continua: o escolhido maior, com a sombra, e os outros apagados.
- **RF-10 (Explorar e Batalha):** São dois botões redondos (`HubActionButton`, `client/screens/hub/hub_action_button.gd`, novo), lado a lado e centralizados acima da equipe, com 56 px entre eles.
  - Cada um tem o aro dourado de 124 px, o miolo na cor da ação (o verde do Explorar e o vermelho da Batalha), o ícone pintado e o nome embaixo, em creme com o contorno marrom.
  - Apertado, o botão encolhe um pouco; sem equipe, fica cinza e não responde.
  - O Explorar continua com o pulo leve a cada 3 s.
- **RF-11 (a barra de abas):** A barra tem 136 px, além da área segura:
  - o filete marrom de 10 px em cima, com a linha mais clara no meio;
  - o fundo creme e o painel `#F3E7D7` de cantos redondos;
  - as 5 abas de hoje com os ícones do atlas, sem nome: a barraca (Loja), o coração (Refúgio), a casa (Home), as pessoas (Ecobeasts) e a mochila.

  A aba aberta tem um fundo mais escuro de cantos redondos e o ícone maior, e nenhuma aba sobe mais acima da barra. As telas das abas deixam de reservar a folga da aba levantada (`bottom_override` 0).

## Componentes, na ordem da prévia

Cada componente só entra no `hub_screen` depois do "aplica" do dono, com a prévia renderizada no Godot e mandada no chat (`client/zz_tmp_check`, apagada no fim).

1. **O topo:** o avatar redondo com o busto do Domador, o selo do nível, o nome, a barra de XP fina com o número embaixo, a pílula dourada das moedas e a engrenagem. O `HubProfile` e as moedas da fase 11 dão lugar a ele.
2. **A coluna da direita:**
   - o pergaminho de Missões, que abre a lista de missões e ganha o "!" quando alguma está pronta;
   - o baú, que abre a tela nova Recompensas, provisória.
3. **A equipe:** as 6 vagas redondas de 96 px, com o rosto (`CreatureFace`) e o nível, e as vagas vazias em marrom a 40%.
4. **Explorar e Batalha:** os dois botões com o visual dourado do protótipo, lado a lado e centralizados acima da equipe.
5. **A barra de abas:** o fundo creme, o filete marrom e o painel `#F3E7D7`, com as 5 abas de hoje. Os ícones vêm do atlas e não têm nome; a aba aberta se destaca.

## Os ícones

Os ícones da Home são recortados de novo do atlas em alta (`art-source/hud-icons/atlas.png`) pelo `cut_icons.py`, que passa a ler essa folha. Entram os que faltavam: o baú (`chest.png`) e os ícones das abas (`tab_shop`, `tab_refuge`, `tab_home`, `tab_team` e `tab_bag`). Eles seguem a regra da fase 12, mostrados reduzidos com "Linear com mipmaps".

## Fora do escopo

- O que o "+" das moedas faz.
- O conteúdo da tela Recompensas.
- A fonte Figtree.

## Critérios de aceite

- [x] O topo aprovado na prévia e aplicado.
- [x] A coluna da direita aprovada e aplicada, com a tela Recompensas provisória.
- [x] A equipe aplicada (sem prévia, a pedido do dono).
- [x] O Explorar e a Batalha aplicados (sem prévia, a pedido do dono).
- [x] A barra de abas aplicada (sem prévia, a pedido do dono).
- [x] Na chegada (sem nome ou sem inicial), a interface continua escondida: as peças novas ficam dentro dos nós que a chegada esconde (`_hub_ui`). Isso foi conferido pelo código, sem rodar a chegada.
- [x] O jogo abre a Home sem erro de script.
- [ ] O dono confere no celular.
