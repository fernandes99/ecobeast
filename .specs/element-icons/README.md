# element-icons

Cada um dos 15 Elementos ganha um ícone redondo em pixel art, da arte do dono, no lugar das 3 pinturas de antes (Fogo, Água e Flora).

## Contexto

Em 2026-11-29, o dono mandou duas imagens com os ícones e pediu: "Quero que salve eles padronizados quadrados e sem perder a qualidade. E veja onde podemos utilizar esses ícones."

Antes, só o Fogo, a Água e a Flora tinham `assets/ui/elements/<slug>/icon.png`, pinturas lisas de 86×88 que o `ElementBadge` mostrava com `show_icon` (hoje ligado só no cartão do inicial, `starter_card.tscn`). Os outros 12 Elementos não tinham ícone.

## O padrão (proposto por Claude)

| Regra | Valor | Motivo |
| --- | --- | --- |
| Tela | 40×40 px, PNG com fundo transparente, o círculo centrado com 38 a 40 px | É a grade de pixels da arte: em 30 px o olho do Psíquico e os brilhos da Luz e do Arcano se perdem, e acima de 40 a fileira pequena (círculos de ~120 px, webp) não tem detalhe a mais, só borrão |
| Estilo | Pixel art, cada pixel com uma cor só, sem meio-tom de borda | A imagem da IA vem com os pixels borrados pela compressão; a redução por área devolve a grade limpa |
| Na tela | Em múltiplos inteiros de 40 (40, 80, 120) com o filtro mais próximo; abaixo de 40, a versão pequena de 32×32 do dono, em 32 px ([03](03-small-icons.md)) | Escala quebrada deixa pixels de tamanhos diferentes |
| Desde a [04](04-hd-icons.md) | 96×96 a partir da arte grande, com o filtro "Linear com mipmaps" em qualquer tamanho | A pixel art pequena ficava quadriculada e com o desenho minúsculo; vale no lugar das três linhas acima |

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| Os ícones de Luz, Instinto, Arcano e Inseto saem da imagem grande, e os outros 11 da fileira | Claude | A grande tem ~445 px por ícone, quatro vezes a fileira; a fileira repete o Inseto no fim |
| Os novos substituem os `icon.png` de Fogo, Água e Flora | Claude | São os ícones oficiais dos Elementos agora; as pinturas não combinavam com os outros 12 |
| As imagens do dono ficam em `client/assets/ui/elements/source/`, com `.gdignore` | Claude | O `make_icons.py` refaz os ícones a partir delas, e o Godot não importa os originais |

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-icons](01-icons.md) | Os 15 ícones em 40×40 e o `make_icons.py` | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-use](02-use.md) | Os ícones na pílula de Elemento, nas Técnicas da luta, no filtro do Santuário, no "Muito eficaz!" e no F1 | concluída (aprovada pelo dono em 2026-12-05) |
| 3 | [03-small-icons](03-small-icons.md) | A versão pequena de 32×32 do dono, na pílula e no F1 | concluída (aprovada pelo dono em 2026-12-05) |
| 4 | [04-hd-icons](04-hd-icons.md) | Os ícones em alta (96×96, filtro suave), com o anel na cor escura do Elemento, e a pílula com a borda nessa cor e o ícone maior que ela | concluída (aprovada pelo dono em 2026-12-05) |
