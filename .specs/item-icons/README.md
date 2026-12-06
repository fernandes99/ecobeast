# item-icons

O padrão dos ícones dos itens: pixel art de 32×32, toda no mesmo estilo. Os 16 de hoje foram gerados no PixelLab direto em 32×32 ([04](04-pixellab.md)), e as 3 Esferas viraram Sementes, geradas do mesmo jeito ([capture 03](../capture/03-seed-roots.md)); antes, os Tônicos e o Bálsamo Puro vinham do pacote gratuito **Free Paint Pixel Art Icon Pack** da craftpix.net, e as 3 Esferas da pixel art do dono feita a partir do Gemini.

## Contexto

Em 2026-11-20, o dono pediu: "Quero modificar os ícones dos itens, eu quero trazer um padrão para eles de tamanho, qual você me sugere? Atualize o tonico leve e forte pelo icon1 e icon13 desse pacote [...] E o balsemo puro é o icon5".

Os 6 ícones de antes (`client/assets/items/<slug>.png`) eram pinturas de 256×256, cada uma ocupando a tela de um jeito (o Tônico Forte com 136 px de largura, o Bálsamo com 236), reduzidas pelo `ItemIcon` com filtro linear. Os do pacote são pixel art de 32×32.

## O padrão (proposto por Claude)

| Regra | Valor | Motivo |
| --- | --- | --- |
| Tela | 32×32 px, PNG com fundo transparente | O tamanho do pacote; dá detalhe para um frasco ou uma esfera sem virar ilustração |
| Estilo | Pixel art vista de frente e um pouco de cima, com a luz de cima à esquerda: 3 tons por material e um brilho de 1 a 3 px; sem suavização, pixel semitransparente, pontilhado nem degradê; sem sombra no chão, aura, fundo ou texto ([04](04-pixellab.md)) | Itens de fontes diferentes pareciam de jogos diferentes |
| Contorno | 1 px, fechado, `#1E1428` em todos (o `tidy.py` acerta a borda) | O mesmo contorno amarra o conjunto |
| Cores | Até 16 por ícone, vivas sem ser neon, sem azul-marinho dominante | O fundo dos cartões é azul-marinho |
| Ocupação | O objeto centrado, com o maior lado entre 18 (a Pérola) e 30 px; as 3 Sementes com a mesma silhueta, e os 3 remédios frascos da mesma família | Itens parecidos pesam igual na lista |
| Pixel | Todos com o pixel do mesmo tamanho: gerados direto em 32×32, nunca uma imagem grande reduzida nem um ícone menor dobrado | Lado a lado, um pixel maior parece outro estilo |
| Geração | No PixelLab, `create_1_direction_object` em 32×32 com até 8 ícones atuais como referência de estilo e `max_colors` 16; depois, o `client/assets/items/tidy.py` ([04](04-pixellab.md)) | É o que desenha na grade de verdade; as IAs de imagem comuns desenham em 1024 px e só imitam pixel art |
| Na tela | 128 px, o padrão do `ItemIcon` (64 nas listas, 160 no detalhe), com o filtro mais próximo (`TEXTURE_FILTER_NEAREST`); o `PixelArtRect` põe cada pixel da arte num número inteiro de pixels reais ([03](03-same-pixel.md)) | Pixel art em escala quebrada fica com pixels de tamanhos diferentes |

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| Tônico Leve = `Icon1`, Tônico Forte = `Icon13`, Bálsamo Puro = `Icon5` | Dono | Pedido |
| Os ícones do pacote entram sem edição | Claude | Já estão no padrão: 32×32, de 27 a 30 px de altura |
| O `ItemIcon` usa o filtro mais próximo nos ícones de até 64 px e o linear nos maiores | Claude | Um ícone grande que entrar fora do padrão não fica serrilhado |
| As Esferas são as de 32×32 do dono, só centradas, menores que os frascos | Dono | "esses aqui já tem um tamanho mais ideal" ([02](02-spheres.md)) |
| A tela de captura mostra a Esfera em 128 px (era 150), e a marca de capturado do Bestiário em 32 px (era 26) com o filtro mais próximo | Claude | Múltiplos inteiros de 32 |

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-tonics-balm](01-tonics-balm.md) | O padrão no `ItemIcon` e os ícones novos dos Tônicos e do Bálsamo Puro | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-spheres](02-spheres.md) | As 3 Esferas em pixel art de 32×32 | concluída (aprovada pelo dono em 2026-12-05) |
| 3 | [03-same-pixel](03-same-pixel.md) | Os itens de missão pelo Scale2x, as Esferas sem semitransparência e o `ItemIcon` em 128 | concluída (os ícones foram trocados na 04) |
| 4 | [04-pixellab](04-pixellab.md) | O padrão de estilo e os 16 ícones gerados no PixelLab em 32×32 | concluída (falta o dono conferir no jogo) |
| 5 | [05-quest-mark](05-quest-mark.md) | A chave no canto do cartão da Mochila dos itens de missão | concluída (falta o dono conferir no jogo) |
