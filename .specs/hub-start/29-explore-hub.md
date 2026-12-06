# 29. O Explorar como um hub de destinos

- **Status:** concluída (aprovada pelo dono em 2026-12-06); falta o dono trazer as ilustrações
- **Depende de:** [23-blue-footer](23-blue-footer.md) (o rodapé) e [28-quest-screen](28-quest-screen.md) (o fundo e o título das telas azuis)
- **Substitui:** a tela de escolha escura da [auralis/03](../auralis/03-archipelago-screen.md) (`explore_menu`)
- **Prévia:** [mockups/explore-hub.png](mockups/explore-hub.png) (com recortes do fundo da Home no lugar das ilustrações)

## Contexto

Em 2026-12-06, o dono pediu: "agora vamos melhorar a tela de explorar. [...] a ideia é ser um HUB de lugares onde o player pode ir, eu quero 1 banner em linha de cada, e vamos ter illustração representando do arquipelogo de auralis e a exploração randomica (que inclusive gostaria de outro nome). A liga pode remover das opções, ela ficará dentro de um dos mapas do arquipelogo de auralis."

A tela abria três cartões escuros só com texto: "Explorar randomicamente", "Arquipélago Auralis" e "Liga". As referências são as telas de escolha de modo dos jogos de celular, como a Floresta Sombria do AFK Arena e os menus de Batalha do Summoners War e do Epic Seven: uma pilha de banners pintados, cada um com a sua cena e o nome por cima.

Depois da prévia, o dono pediu a seta no padrão dos botões do rodapé, encostada no canto de baixo à direita, e aprovou ("Pode aplicar").

Para as ilustrações, Claude propôs pintá-las no estilo do fundo da Home, por um prompt para outra IA, ou gerá-las no PixelLab, e o dono escolheu as pintadas ("Pintadas, com prompt").

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| Um banner ilustrado por destino, um embaixo do outro | "eu quero 1 banner em linha de cada" |
| O mapa sorteado ganha outro nome | "que inclusive gostaria de outro nome" |
| A Liga sai do menu; fica na sala do prédio dela | "A liga pode remover das opções" |
| As ilustrações são pintadas, no estilo do fundo da Home, geradas pelo dono com o prompt de Claude | "Pintadas, com prompt" |
| A tela fica como a prévia | "Pode aplicar" |
| A seta é o botão do rodapé, no canto de baixo à direita | "coloque no mesmo padrão dos botões que tem no footer e deixe eles encostado no lado inferior direito" |

## Escolhas de Claude (_a revisar_)

- **O nome do mapa sorteado é Ilhas Errantes,** porque o mapa nasce na névoa e é outro a cada vez.
- **As etiquetas** HISTÓRIA (o Auralis) e LIVRE (as Ilhas Errantes).
- **As pílulas** só com o que já existe: no Auralis, as ilhas abertas sobre todas (`GET /v1/me/archipelago`) e as insígnias sobre as 12 da Liga (`GET /v1/me/badges`); nas Ilhas Errantes, a parte do dia de agora (`WorldClock`). O tempo fica de fora, porque depende do bioma do mapa, que só se sabe ao entrar.
- **O Desistir da Liga vai para a placa da porta,** já que a tela `league` some com a opção.
- **Até o dono trazer as ilustrações,** os banners usam recortes do fundo da Home (`assets/backgrounds/explore/`).

## Requisitos

- **RF-01 (o topo):** o fundo em degradê das telas azuis, o título "Explorar" e, embaixo, "Para onde vamos hoje?".
- **RF-02 (o banner):** um `DestinationBanner` por destino, da largura da tela, com a altura dividida entre os dois (de 360 a 560 px): a ilustração cobrindo o banner, com os cantos redondos, o aro azul e o degrau embaixo das telas azuis; um degradê escuro do meio para baixo; a etiqueta em cima à esquerda; embaixo, o nome grande com sombra, a descrição e as pílulas, com o botão do rodapé (`HudFooter.style_button`, a seta para a direita) encostado no canto de baixo à direita, alinhado às pílulas. Tocar no banner ou no botão abre o destino.
- **RF-03 (os destinos):**
  - Arquipélago Auralis: "A jornada principal. Abra as ilhas uma a uma, ajude os moradores e conquiste as insígnias." Abre a tela `archipelago`.
  - Ilhas Errantes: "Uma ilha nova surge da névoa a cada viagem, cheia de Ecobeasts selvagens." Abre o mapa sorteado (`ExploreEntry.open_random`).
- **RF-04 (as pílulas):** "Ilhas N/M" com o mapa da HUD e "Insígnias N/12" com o ícone das Arenas em dourado, depois de carregar; "<parte do dia>" com o ícone da HUD, quando o relógio sincroniza. Sem resposta do servidor, a pílula não aparece.
- **RF-05 (a Liga):** a opção sai do menu, e a tela `league` sai do jogo. O Desistir da tentativa, que só existia nela, vai para a placa da porta da Liga (`ArenaGatePanel`), ao lado do Voltar e do Entrar, quando há tentativa aberta.
- **RF-06 (o rodapé):** o `HudFooter` só com o Voltar.

## Prompts das ilustrações

O dono gera as duas numa IA de imagem, anexando o `client/assets/backgrounds/hub.png` como referência de estilo, e salva em `client/assets/backgrounds/explore/archipelago.png` e `wild.png`, em 3:2 (1536×1024 ou maior). O banner corta pelas bordas em telas mais estreitas, e o terço de baixo fica sob o texto.

**Arquipélago Auralis:**

> Painted fantasy mobile-game key art in the exact style of the attached reference: soft cel-shaded digital painting, clean shapes, vibrant saturated blues and greens, bright warm daylight, fluffy white clouds. A wide aerial three-quarter view of an archipelago of six islands scattered across a sunlit turquoise sea, each island a different biome: a green forest island with a small village of red-roofed houses, a snowy mountain island, a smoking volcano island, a sandy beach island with palm trees, a rocky cliff island with a waterfall, and in the far distance the largest island crowned by a tall white stone tower with blue spires. Small sailboats and sea lanes connect the islands. Landscape 3:2 composition, the islands fill the upper two thirds and the center; the bottom third is calm open sea with no important details. No text, no logos, no people, no creatures.

**Ilhas Errantes:**

> Painted fantasy mobile-game key art in the exact style of the attached reference: soft cel-shaded digital painting, clean shapes, the same brush and lighting. A single mysterious wild island rising out of a sea of thick drifting mist, untouched nature with giant ancient trees, mossy rock arches and a winding dirt trail climbing to a hilltop, shafts of golden sunlight breaking through the fog, faint silhouettes of other islands fading in and out of the mist in the distance. Cooler palette of teal, misty blue and soft lavender, with warm light on the island. A sense of the unknown and of adventure. Landscape 3:2 composition, the island in the upper two thirds and the center; the bottom third is soft mist with no important details. No text, no logos, no people, no creatures.

## Critérios de aceite

- [x] A tela fica como a prévia (conferido na captura).
- [x] O jogo abre sem erro de script.
- [x] O dono confere no jogo ("ta tudo conferido, pode dar o OK").
- [ ] O dono troca os recortes pelas ilustrações.

## Arquivos

- `client/screens/explore_menu/explore_menu_screen.gd` e `.tscn` (refeitas por código).
- `client/screens/explore_menu/destination_banner.gd` (novo).
- `client/assets/backgrounds/explore/archipelago.png` e `wild.png` (os recortes, até as ilustrações).
- `client/screens/exploration/arena_gate_panel.gd`: o Desistir da Liga.
- `client/screens/league/` (sai), `client/core/autoload/router.gd` e `music.gd`.
