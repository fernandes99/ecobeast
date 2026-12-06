# Guia: as peças da HUD nova no PixelLab

O alvo é a Home do esboço: madeira, ouro e botões de jogo em pixel art, no lugar das caixas lisas e dos ícones SVG de hoje. Este guia diz o que gerar no site do PixelLab, em que tamanho e com que texto. Depois que as peças estiverem nesta pasta, o código troca os `StyleBoxFlat` por `StyleBoxTexture` (9-slice) e os SVG pelos PNGs.

## A escala

A tela do jogo tem 720 px de largura. Toda peça é desenhada em **1x** e mostrada a **3x** (1 pixel da arte = 3 px da tela), a mesma régua em toda a HUD. Por isso os tamanhos abaixo são pequenos: uma placa de 64×32 vira 192×96 na tela.

**Exporte sempre em 1x**, sem aumentar, em PNG com fundo transparente.

## Os ajustes que valem para todas

- **Target Palette:** suba o `paleta_hud.png` desta pasta. Ele tem os tons de madeira, ouro, creme, verde, laranja, azul, vermelho e metal do guia de estilo da cidade, então a HUD fica na mesma família das casas.
- **No background / Remove background:** ligado.
- **Seed:** gere de 2 a 4 versões e fique com a melhor. Anote a seed da escolhida: com ela, um texto parecido dá peças irmãs.
- **Texto:** em inglês, terminando com `pixel art, game UI, clean 1px dark outline, flat front view, no text`. O `no text` importa: o texto da HUD é do jogo, nunca da arte.
- **Primeiro a placa de madeira (A1).** Depois de escolhê-la, use-a como **Init image** ou como estilo no **Create S-M image (style)** (até 80×80) para as outras peças de madeira saírem iguais.

## O 9-slice, sem perfeição

Painéis e botões esticam pelo 9-slice: os 4 cantos ficam fixos e o meio estica. Para isso funcionar:
- a borda tem que ter a mesma espessura em toda a volta;
- o meio tem que ser liso ou um padrão que repete (veio de madeira na horizontal serve).

A IA quase nunca acerta isso. **Não precisa sair perfeito**: traga a melhor e eu acerto por script (espelho a metade boa, deixo a borda igual e marco as margens).

## A lista

Ferramenta: **Create UI elements** para painéis, botões e barras; **Create M-XL image (pixflux)** para os ícones e o fundo. O nome do arquivo é o que você salva aqui em `art-source/hud/`.

### A. Painéis e placas (9-slice)

| # | Arquivo | Tamanho | Onde vai | Texto (descrição) |
|---|---|---|---|---|
| A1 | `wood_plate.png` | 64×32 | nome e nível, parte do dia, abas | `wooden sign plank panel, warm brown wood with lighter beveled rim and darker inner edge, small corner nails, even border thickness, rectangular` |
| A2 | `dark_slot.png` | 48×16 | o fundo das moedas e da barra de XP | `dark recessed wooden slot, inset panel, deep brown, thin light bottom highlight, even border, rectangular` |
| A3 | `gold_frame.png` | 40×40 | a moldura do avatar | `square golden picture frame, thick gold border with highlights and darker gold shadow, empty transparent center` |
| A4 | `cream_plate.png` | 64×32 | a etiqueta do Ecobeast em cima dele | `parchment cream label panel with thin wooden border, soft beige center, even border, small speech tail at bottom center` |

### B. Botões (9-slice)

| # | Arquivo | Tamanho | Onde vai | Texto |
|---|---|---|---|---|
| B1 | `button_green.png` | 96×32 | Explorar | `big chunky game button, bright leaf green face with light green top bevel and dark green bottom lip, thin dark outline, rounded corners, rectangular, empty` |
| B2 | `button_wood.png` | 96×32 | Batalha | o mesmo texto do B1, trocando por `warm orange-brown wooden face` |
| B3 | `button_square.png` | 32×32 | engrenagem e Missões | `square wooden game button, beveled frame, darker bottom lip, empty center` |
| B4 | `vines.png` | 32×16 | enfeite nos cantos do Explorar | `small cluster of green leaves and vine, decorative corner ornament` |

O Explorar e a Batalha do esboço têm folhas e madeira grudadas na borda. Isso estraga o 9-slice, então as folhas vêm à parte (B4) e entram por cima, nos cantos.

### C. Barra de abas

| # | Arquivo | Tamanho | Texto |
|---|---|---|---|
| C1 | `tab.png` | 48×40 | `wooden tab button, brown wood frame with bevel, rounded top corners, empty` |
| C2 | `tab_active.png` | 56×48 | `highlighted tab button, cream parchment center with golden wooden frame, rounded top corners, small golden diamond studs on the sides, empty` |
| C3 | `tab_bar.png` | 48×24 | `long wooden plank bar, dark brown wood beam, horizontal grain, even top and bottom border` |

### D. Barras e selos

| # | Arquivo | Tamanho | Texto |
|---|---|---|---|
| D1 | `bar_fill_blue.png` | 16×8 | `glossy blue progress bar fill segment, light top stripe, horizontal` |
| D2 | `bar_fill_green.png` | 16×8 | o mesmo, `green` |
| D3 | `level_pill.png` | 32×16 | `small dark rounded pill badge, dark brown with thin light rim, empty` |
| D4 | `notify_dot.png` | 16×16 | `round red notification badge, white rim, glossy highlight, empty` |

### E. Ícones (pixflux, 24×24 ou 16×16)

| # | Arquivo | Tamanho | Texto |
|---|---|---|---|
| E1 | `coin.png` | 16×16 | `gold coin icon, front view, embossed rim, shine` |
| E2 | `gear.png` | 16×16 | `silver metal gear cog icon, settings` |
| E3 | `quests.png` | 24×24 | `rolled parchment scroll icon with red wax seal` |
| E4 | `explore.png` | 24×24 | `compass icon, blue round case, red and white needle, gold rim` |
| E5 | `battle.png` | 24×24 | `two crossed steel swords icon, gold hilts` |
| E6 | `tab_shop.png` | 24×24 | `small market stall icon, red and white striped awning, wooden counter` |
| E7 | `tab_refuge.png` | 24×24 | `small cozy healing house icon, red roof, white sign with green cross on the front` |
| E8 | `tab_home.png` | 24×24 | `small cottage house icon, red roof, wooden door, front view` |
| E9 | `tab_bag.png` | 24×24 | `brown leather backpack icon, buckle straps` |

**Não gerar:**
- **O ícone da aba Ecobeasts:** use a Semente de Vínculo que já existe (`client/assets/items/bond_sphere.png`), ou o rosto do inicial. O fantasminha roxo do esboço lembra uma criatura conhecida.
- **O sol da parte do dia:** já existe em `client/assets/ui/day_phases/`.
- **Os rostos da equipe com o anel:** já existem (`CreatureFace`).
- **A árvore, a placa e a cerca da cena:** já existem como peças do mapa.
- **O Domador e o Ecobeast:** já existem.

### F. O fundo (opcional, depois)

As ilhas flutuantes ao longe dão a profundidade do esboço. Seriam uma camada atrás da ilha da Home, que anda mais devagar que ela.

| # | Arquivo | Tamanho | Texto |
|---|---|---|---|
| F1 | `far_islands.png` | 240×160 | `distant floating sky islands with grass tops and small waterfalls, soft blue haze, background layer, low detail` |

## Cuidado com o Pokémon

O esboço tem duas coisas que não podem entrar: o Refúgio com a bola vermelha e branca no telhado e o Domador de boné vermelho. O Refúgio do jogo usa a cruz na placa (E7). O avatar é sempre o Domador do jogador, com a aparência dele.

## A ordem

1. A1 e, com ela de estilo, A2, B3, C1, C2 e C3: toda a madeira.
2. A3 e D3: o ouro e os selos.
3. B1, B2 e B4: os botões grandes.
4. D1, D2 e D4: as barras.
5. E1 a E9: os ícones.
6. F1, se quiser.

Pode me trazer em lotes: com o lote 1 pronto já dá para trocar o topo e a barra de abas e ver no jogo.

## O que já saiu (2026-12-02)

As peças A a E estão nesta pasta, com os nomes da lista; a `prancha.png` mostra todas juntas, a 4x. Foram 24 gerações (pixflux para painéis e botões, com a `paleta_hud.png`; pixen para os ícones). As saídas cruas ficam em `raw/`, e a `wood_plate.png` é a `raw/wood_plate_b.png`.

Quatro peças não vieram do PixelLab direto:
- `button_green.png`: o `button_wood` recolorido para o verde da paleta, porque o verde gerado veio com uma carinha desenhada.
- `bar_fill_green.png`: o `bar_fill_blue` recolorido.
- `dark_slot.png` e `level_pill.png`: desenhadas por script, porque as geradas vieram com a borda irregular e redonda.

O D2 não foi gerado (saiu da recoloração). O F1, o fundo, ficou para depois. Falta o acerto do 9-slice, que se faz junto com a troca no jogo.

## As pranchas da ferramenta de UI (2026-12-02)

Refeitas pelo `create_ui_asset` do MCP, com o esboço da Home reduzido a 512×768 como referência de estilo, 32 cores no máximo e 10 gerações cada: `ui_tool/hud_topo.png`, `ui_tool/hud_botoes.png` e `ui_tool/hud_abas.png` (256×256, peças sem rótulo). Saíram mais limpas e iguais entre si que as peças soltas acima, e são as que valem para a troca; das peças soltas ficam os ícones. A `pranchas_ui.png` mostra as três a 3x. A bolinha de aviso saiu marrom e vai ser recolorida.

## A fonte

Boa parte da cara do esboço é a fonte de pixel grossa com contorno escuro. Ela não sai do PixelLab: é uma fonte TTF. Vale escolher uma junto com a troca, como passo à parte.
