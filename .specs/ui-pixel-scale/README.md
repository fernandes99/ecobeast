# ui-pixel-scale

As imagens da interface deixam de sair borradas ou serrilhadas: as ilustrações reduzidas ganham mipmaps, e a pixel art da interface é mostrada com cada pixel da arte num número inteiro de pixels da tela.

## Contexto

Em 2026-12-03, o dono trouxe um texto sobre imagens "borradas ou pixeladas" no Godot e perguntou se as importações estavam certas; depois, pediu a correção ("Faça").

Claude conferiu o `client/`:

- **Importação:** os 1.215 PNGs são Lossless e com Fix Alpha Border. Mas o `front.png` (512 px), o `face.png` (128 px) e os ícones de Técnica (256 px) são mostrados **reduzidos**, com o filtro "Linear com mipmaps", e 47 dos 53 fronts, os 53 rostos e os 110 ícones de Técnica foram importados **sem mipmaps**. Sem eles, o Godot reduz só com o linear, que pula pixels: a imagem fica serrilhada e treme ao mexer. O botão de Técnica da luta ainda usa o filtro mais próximo num ícone de 256 px mostrado a 112.
- **Escala da tela:** o jogo é desenhado em 720×1280 (`stretch/mode="canvas_items"`). Num celular de 1080 px de largura, a escala é 1,5, e um ícone de 32×32 mostrado a 96 px ocupa 144 px reais, 4,5 por pixel da arte: com o filtro mais próximo, uns pixels saem com 4 e outros com 5. O mapa e as salas já arredondam o zoom para pixels reais inteiros (`HexMapView._level_scale`, `InteriorScreen`); a interface não.

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| O padrão do projeto continua Linear, e cada nó de pixel art pede o filtro mais próximo | Claude | Mudar o padrão serrilharia o texto e as ilustrações; os nós de pixel art já pedem o deles |
| As ilustrações reduzidas (front, rosto e ícone de Técnica) são importadas com mipmaps | Claude | É o que o filtro "Linear com mipmaps" deles precisa; custa um terço a mais de memória só nelas |
| Os 41 PNGs de pixel art com mipmaps ligados ficam como estão | Claude | O filtro mais próximo não usa mipmaps; só gastam memória, e mexer neles não muda a tela |
| A pixel art da interface vai para o múltiplo inteiro de pixels **reais** mais perto do tamanho desenhado, e o tamanho do nó segue o desenho | Claude | É a regra do mapa; o ícone muda um pouco conforme o aparelho (96 vira 107 num celular de 1,5), mas nenhum pixel fica maior que outro |
| As janelas de desenvolvimento (F1, F2, F6) ficam de fora | Claude | Rodam no computador, na escala da janela de quem edita |

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-mipmaps](01-mipmaps.md) | Os mipmaps nos fronts, nos rostos e nos ícones de Técnica, o `mipmaps.py` e o filtro do botão de Técnica | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-pixel-snap](02-pixel-snap.md) | O `PixelSnap` e o `PixelArtRect`, nos ícones de item, de Elemento, de insígnia, de bioma e da parte do dia e no Domador das telas | concluída (aprovada pelo dono em 2026-12-05) |
