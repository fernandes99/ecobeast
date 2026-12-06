# 18. A HUD azul da Home

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [15-figma-hud-v2](15-figma-hud-v2.md)

## Contexto

Em 2026-12-05, o dono refez o frame `HUB-HUD` no Figma numa paleta de azul escuro (nó `166:126` do arquivo Ecobeast-Brainstorm, a captura em `art-source/figma-hud/hub-hud-v3.png`). Ele pediu: "Vamos seguir agora com essa paleta de azul escuro".

O frame tem 720 × 1560, com as medidas valendo 1:1, o topo preso em cima e a barra embaixo. As mudanças em relação à fase 15:

1. **Sem faixa no topo:** um degradê escuro desce do alto e some no meio da ilha. O avatar, o nome e a barra ficam sobre ele.
2. **A paleta** passa do dourado, marrom e creme para o azul escuro.
3. **A barra de abas** perde o filete e o creme. Ela é só o painel azul translúcido sobre um degradê embaixo.
4. **A equipe** fica em 2 linhas de 3, embaixo à esquerda.
5. **O Explorar e a Batalha** ficam embaixo à direita, ao lado da equipe, acima do painel.
6. **A ilha** fica desfocada em cima e embaixo, nítida no meio.
7. **Saem** o ícone da parte do dia e o "+" das moedas.

As abas continuam as mesmas (Loja, Refúgio, Home, Ecobeasts e Mochila). O dono pediu "As abas continuam as mesmas, tente buscar o melhor ícone" no atlas: os ícones de hoje (a loja, o coração, a casa, as pessoas e a mochila) já são os melhores do atlas para cada aba, e ficam. Os do protótipo (calendário, troféu, mapa com pino e presente) não falam de nenhuma das abas.

## A paleta

As cores novas ficam no `UiPalette`, ao lado das da fase 15, que a Loja e o Refúgio (`HudPage`) ainda usam até serem refeitos:

| Cor | Nome | Uso |
| --- | --- | --- |
| `#000F24` | `HUD_NAVY_DEEP` | O contorno e o miolo dos discos de ação, o topo do degradê e o fundo da barra fora da Home |
| `#00214C` | `HUD_NAVY` | O contorno e o miolo do avatar e do selo, e o fundo do degradê de baixo |
| `#004FBE` | `HUD_BLUE` | O aro do avatar e do selo, e a aba aberta |
| `#022A60` | `HUD_BLUE_DISC` | O aro dos discos de ação, a vaga vazia da equipe (a 40%) e o painel das abas (a 58%) |
| `#1B7AFF` | `HUD_BLUE_BRIGHT` | A barra de XP, o texto do XP e a borda da pílula das moedas |
| `#E2EEFF` | `HUD_ICE` | O nome e o número do nível |
| `#599EFF` | `HUD_GEAR` | A engrenagem |
| `#000A12` a 90% | `HUD_COIN_FILL` | O miolo da pílula das moedas |

## Requisitos

- **RF-01 (o fundo da Home):**
  - O céu, as nuvens e a ilha continuam.
  - A ilha fica desfocada em cima e embaixo (o desfoque de 9,5 px do Figma), sumindo até a 47% da altura da tela e voltando inteiro no pé.
  - Um degradê `#000F24` desce do alto: a 95% até 100 px, sumindo em 412 px.
  - Outro sobe do pé: hoje `#000F24`, de 0 a 95% em 330 px, pela [27-tab-bar-gradient](27-tab-bar-gradient.md).
  - A ilha ganha um pé de 8 linhas largas embaixo (de r = 4 a 11), que passa do pé da tela, para o céu não aparecer embaixo. A câmera continua centrando a ilha de antes (as 7 primeiras linhas) e só desce pelo pé seguindo o Domador, sem a ponta subir da borda de baixo da tela. O Domador anda só até a linha 5, a última acima da equipe.
- **RF-02 (o topo):**
  - O avatar tem 118 px, a 48 px da esquerda e 38 px do alto (mais a área segura): o aro `HUD_BLUE` com o contorno `HUD_NAVY` de 2 px e o miolo `HUD_NAVY` de 104 px, com o busto do Domador recortado dentro.
  - O selo do nível tem 35 px, no canto de baixo à direita do avatar: `HUD_BLUE` com o contorno, o miolo `HUD_NAVY` e o número `HUD_ICE`.
  - O nome `HUD_ICE` fica a 142 px do avatar e a 23 px abaixo do alto dele.
  - A barra de XP tem 8 px, a 65 px abaixo do alto do avatar, até 48 px da borda direita: o trilho branco a 10% e o preenchimento `HUD_BLUE_BRIGHT`, com o "atual / próximo" na mesma cor embaixo.
  - A pílula das moedas tem 144 × 46, a 25 px do alto: a borda `HUD_BLUE_BRIGHT` de 2 px, o miolo `HUD_COIN_FILL`, a moeda de 32 px na esquerda e o número branco. Sem o "+". Tocar abre a aba Loja.
  - A engrenagem `HUD_GEAR` tem 32 px, a 48 px da direita e centrada com a pílula, a 16 px dela. Ela vem do vetor do Figma (`assets/ui/hud_icons/gear_blue.svg`).
- **RF-03 (a coluna da direita):** O pergaminho de Missões e o baú, de 96 px, ficam embaixo da engrenagem, com a borda direita na dela, a 161 px e a 269 px do alto.
- **RF-04 (a equipe):**
  - São 6 discos de 96 px em 2 linhas de 3, a 106 px um do outro na linha e 109 px entre as linhas, a 48 px da esquerda.
  - A linha de baixo termina 32 px acima do painel das abas.
  - A vaga vazia é `HUD_BLUE_DISC` a 40%.
  - O selo do nível de cada Ecobeast segue o do avatar: `HUD_BLUE`, o miolo `HUD_NAVY` e o número `HUD_ICE`.
- **RF-05 (o Explorar e a Batalha):**
  - São dois discos de 118 px a 23 px um do outro, com a borda direita a 48 px da direita da tela e o meio alinhado com a linha de baixo da equipe.
  - Cada disco tem o contorno `HUD_NAVY_DEEP` de 4 px, o aro `HUD_BLUE_DISC` e o miolo `HUD_NAVY_DEEP` de 108 px. O Explorar tem o mapa e a Batalha as espadas, sem nome.
  - Eles só aparecem na Home, como antes.
- **RF-06 (a barra de abas):** o painel e o fundo da aba aberta saíram na [27-tab-bar-gradient](27-tab-bar-gradient.md). (o painel e o fundo da aba aberta saíram na [27-tab-bar-gradient](27-tab-bar-gradient.md))
  - O painel tem 144 px de altura, cantos de 24, a 24 px das bordas e do pé (mais a área segura), na cor `HUD_BLUE_DISC` a 58%. Sem filete.
  - Os ícones têm 96 px e ficam sem nome. A aba aberta ganha o fundo `HUD_BLUE` a 45% e o ícone um pouco maior.
  - Na Home, a ilha passa por trás da barra. Nas outras abas, a página termina acima do painel, e o fundo da barra é `HUD_NAVY_DEEP`.
- **RF-08 (a etiqueta do Ecobeast):**
  - A etiqueta em cima do Ecobeast em destaque só aparece quando o dono toca nele. Tocar de novo nele, tocar noutro ponto da ilha ou trocar de aba a esconde.
  - Tocar na etiqueta abre a tela do Ecobeast (`creature_details`).
  - O cartão tem 300 × 78, cantos de 18, na cor `HUD_NAVY_DEEP` a 92%, com a borda `HUD_BLUE_BRIGHT` de 2 px e um bico embaixo apontando para o Ecobeast.
  - Dentro ficam os ícones dos Elementos, o nome `HUD_ICE`, a pílula `HUD_BLUE` do nível e a barra de HP fina com o número, e a seta `HUD_BLUE_BRIGHT` na direita, que diz que dá para abrir.
  - Ela entra com um pulinho, crescendo do bico.
- **RF-07 (o que sai):** O ícone da parte do dia some da Home (o `DayPhaseIcon` continua no código, sem uso) e o "+" das moedas sai.

## Fora do escopo

- A Loja, o Refúgio, a tela Ecobeasts e a Mochila na paleta azul: cada uma vem depois, com prévia.
- A fonte do Figma (Figtree e Geist Mono): a HUD continua com a Nunito do jogo.

## Critérios de aceite

- [x] O dono vê a prévia da Home ao lado do Figma e aprova.
- [ ] O dono confere no celular.
