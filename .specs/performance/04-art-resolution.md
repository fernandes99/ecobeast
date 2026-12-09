# 04 — O teste da resolução da arte

Uma chave da placa da fase 2 desenha o mapa numa tela própria, com 1 (ou 2) pixels por pixel da arte, e amplia o resultado sem suavizar. É um teste: o padrão segue como hoje até o dono decidir.

## Por quê

O terreno e as três camadas de cima (névoa, luz e tempo) fazem a conta em cada pixel real. A arte já é toda em pixels inteiros da arte, e os shaders já arredondam para o pixel da arte: desenhar uma vez por pixel da arte dá a mesma imagem com bem menos contas. No zoom 2 de um celular de 1080 px de largura, são 9 vezes menos pixels; no zoom 4, 36.

## Como

- `screens/exploration/art_resolution.gd` (`ArtResolution`): um `SubViewport` (uma "tela dentro da tela" do Godot, que desenha num tamanho próprio) e um `TextureRect` que mostra o que ele desenhou, com o filtro sem suavizar, no lugar das camadas do mapa dentro do `MapArea`.
- Ligado, ele leva para dentro do `SubViewport`, na mesma ordem, os filhos do `MapArea` que vêm antes do `BuildingNames`: o `MapView` (com o Domador e os atores), a `Fog`, o `Weather`, o relâmpago e a `DayLight`. Os nomes dos prédios, o escurecer das cenas e toda a interface ficam fora, na resolução normal.
- O `SubViewport` tem o tamanho do `MapArea` dividido pelo tamanho de um pixel dele (1 pixel da arte, ou meio no modo 2), mais uma margem de um pixel. Um `Node2D` dentro dele (`_shift`) escala os pixels lógicos para os dele, e as camadas de cima ganham a posição e o tamanho que tinham no `MapArea`. Assim, as contas da tela de Explorar seguem em pixels lógicos, sem mudar.
- A câmera anda em pixels reais, como hoje: o mapa é desenhado preso à grade do pixel da arte, e o `TextureRect` é deslocado pelo resto, para o rolar seguir suave.
- Durante a pinça e nos passos de câmera das cenas, o zoom é fracionário: o teste volta a desenhar com 1 pixel por pixel real, como hoje, e volta à resolução da arte quando o zoom assenta.
- O `SubViewport` prende os desenhos ao pixel dele (`snap_2d_transforms_to_pixel`): um ator parado a meio pixel da grade perdia ou repetia colunas da arte, o que deixava o rosto do Domador torto.
- O `HexMapView` mede a escala pela janela do jogo (`get_window()`), não pela tela onde está, para não mudar de escala dentro do `SubViewport`.
- O foco do zoom pixelado da luta (`BattleIntro.cover`) é calculado pela posição do Domador no `MapArea`, o que vale com e sem o teste.
- Desligado (o padrão), nada muda.

## O que o dono deve comparar

- A arte parada (terreno, árvores, água, névoa, luz e tempo): deve ficar igual.
- O Domador e os Ecobeasts andando: no modo 1, eles se movem de pixel da arte em pixel da arte; hoje, de pixel real em pixel real. No zoom 2 de um celular de 1080 px, cada passo vira 3 pixels reais. O modo 2 fica no meio.
- A pinça: durante o gesto, o mapa fica como hoje.
- O FPS e o tempo da placa de vídeo, na placa, em Normal, 2 e 1, de dia e com a Noite ligada.

## O que se viu no PC

Em 2026-12-09, Liora e um mapa sorteado foram fotografados nos zooms 2, 3 e 4, em cada modo, pela janela do jogo:

- O terreno, as casas, as árvores, a ponte, a névoa e a luz do fim da tarde ficam iguais. As diferenças na comparação pixel a pixel são só o que se mexe entre as fotos (a água, o vento, o portal, os NPCs e a hora).
- O Domador fica igual, mas pode estar até um pixel da arte ao lado de onde estaria.
- O FPS do PC não diz nada: a placa de vídeo dele sobra. A medida que vale é a do celular.

## Conferir

- O jogo roda sem erro de script.
- No PC, com a chave em 1 e em 2, o mapa fica no mesmo lugar, o toque no mapa anda para o hexágono certo, a névoa, a luz da noite e o tempo ficam presos ao mapa, e os nomes dos prédios ficam nítidos.
