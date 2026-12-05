# 15. A segunda versão da HUD da Home no Figma

- **Status:** em andamento (prévia para o dono)
- **Depende de:** [13-figma-hud](13-figma-hud.md), [14-tab-pages](14-tab-pages.md)

## Contexto

Em 2026-12-05, o dono refez o frame `HUB-HUD` no Figma (nó `145:738`, a captura em `art-source/figma-hud/hub-hud-v2.png`). Ele mudou 5 coisas:

1. **O topo** ganhou um fundo. Os textos deixam de precisar de contorno e de cor própria para o céu de cada parte do dia.
2. **A paleta** ficou bem menor. O dourado deixou de ter degradê.
3. **A parte do dia** é um ícone do atlas, embaixo do topo à esquerda.
4. **A equipe** ficou num arco acima da barra.
5. **O Explorar e a Batalha** são dois discos sem nome, por cima do filete da barra. O Explorar tem o mapa do atlas no lugar da bússola.

O frame continua com 720 × 1560, com as medidas valendo 1:1. O topo fica preso em cima e a barra embaixo.

## A paleta

São 5 cores, no `UiPalette`:

| Cor | Nome | Uso |
| --- | --- | --- |
| `#FFBA31` | `HUD_GOLD` | Os aros, os selos, a pílula das moedas e o "+". É uma cor só, sem degradê |
| `#542710` | `HUD_BROWN` | Os contornos, os filetes, o miolo do avatar e dos discos, o preenchimento da barra de XP, o texto do XP e a vaga vazia da equipe (a 15%) |
| `#382F2A` | `HUD_DARK` | O nome, o miolo do selo e o fundo do número das moedas |
| `#FFF7F0` | `HUD_CREAM` | O fundo do topo e da barra, e os números claros (o nível e as moedas) |
| `#F3E7D7` | `HUD_BAR_PANEL` | O painel das abas e o trilho da barra de XP |

Saem do `UiPalette`:

- as 4 paradas do dourado;
- o marrom `#621A00`;
- `HUD_AVATAR_FILL`, `HUD_PLUS`, `HUD_SLOT`, `HUD_BAR_LINE`, `HUD_BAR_LINE_MID` e `HUD_TAB_ON`.

As abas do Hub (`HudPage`, hub-start/14) passam a usar as mesmas 5 cores. O `HudShape` deixa de ter o dourado de corte seco.

## Requisitos

- **RF-01 (o topo):**
  - A faixa creme vai do alto da tela (com a área segura) até 133 px, com o filete marrom de 4 px embaixo (o dono diminuiu o topo no Figma em 2026-12-05; antes, a faixa descia até 199 px).
  - A engrenagem fica a 23 px do alto e a pílula das moedas centrada com ela; as duas e o avatar ficam a 48 px das bordas.
  - O avatar tem 118 px, a 38 px do alto, e passa 19 px do filete para baixo, tocável inteiro: o aro dourado com o contorno marrom e o miolo marrom de 104 px, com o busto do Domador recortado dentro.
  - O nome fica a 142 px do avatar, e a barra de XP a 91 px do alto, terminando a 24 px da engrenagem.
  - O selo do nível tem 35 px: dourado com contorno, o miolo escuro e o número creme.
  - O nome fica escuro, sem contorno.
  - A barra de XP tem o trilho `#F3E7D7` e o preenchimento marrom, com o "atual / próximo" marrom embaixo.
  - A pílula das moedas fica dourada lisa, com o contorno marrom e o "+" dourado num disco marrom.
- **RF-02 (a parte do dia):**
  - O `DayPhaseIcon` passa a mostrar um ícone do atlas recortado pelo `cut_icons.py`, no lugar do desenho por código:
    - a Manhã é o sol com a nuvem (`phase_morning`);
    - a Tarde é o sol (`phase_afternoon`);
    - o Final de tarde é o pôr do sol (`phase_dusk`);
    - a Noite é a lua (`phase_night`).
  - O ícone fica 10 px abaixo do topo e 24 px da borda esquerda, com 64 × 47.
- **RF-03 (a coluna da direita):** O pergaminho de Missões e o baú ficam 24 px abaixo do topo, alinhados à engrenagem, como antes.
- **RF-04 (a equipe em arco):**
  - São 6 discos de 96 px, a 106 px um do outro.
  - Os dois do meio ficam mais altos, os das pontas 48 px abaixo deles e os outros dois 21 px abaixo.
  - O mais baixo fica 36 px acima do filete da barra.
  - A vaga vazia é marrom a 15%.
- **RF-05 (o Explorar e a Batalha):**
  - São dois discos de 118 px, centralizados, a 23 px um do outro, com o meio no meio do filete da barra.
  - Cada disco é dourado, com o contorno marrom de 4 px e o miolo marrom de 108 px.
  - O Explorar tem o mapa do atlas (`map`), e a Batalha tem as espadas. Os dois ficam sem nome.
  - Eles só aparecem na Home, como antes.
- **RF-06 (a barra de abas):**
  - A barra tem 263 px, com o filete marrom de 8 px em cima e o fundo creme.
  - O painel `#F3E7D7`, de cantos 24, fica 87 px abaixo do filete e 24 px das bordas, com 144 px de altura.
  - Os ícones têm 96 px.
  - A aba aberta ganha o fundo creme e o ícone um pouco maior.
- **RF-07 (o fundo da Home):** O céu e a ilha continuam. Saem a sombra escura embaixo da equipe e a vinheta das bordas, que não combinam com o topo e a barra claros.

## Critérios de aceite

- [ ] O dono vê a prévia da Home ao lado do Figma e aprova.
- [ ] O dono confere no celular.
