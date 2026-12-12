# 05 — A resolução da arte como padrão

O mapa de Explorar passa a ser desenhado com 1 pixel por pixel da arte em todo jogo, não só pela chave da placa. O jogo também fica limitado a 60 FPS.

## Por quê

Em 2026-12-12, o dono disse que o FPS continua baixo no Moto G84 (Snapdragon 695, tela de 1080 × 2400 a 120 Hz), inclusive em Liora, e que não vai conseguir medir pela placa. Sem a medida, a escolha foi pelo que mais reduz o trabalho da placa de vídeo: o terreno, a névoa, o tempo e a luz fazem a conta em cada pixel desenhado, e na resolução da arte são, no zoom 2 do celular, cerca de 9 vezes menos pixels. O dono escolheu o modo 1 sabendo da troca no andar.

## Como

- `ExplorationScreen.DEFAULT_ART_TEXELS` (1): o `_ready` põe o `ArtResolution` na tela e o liga, em qualquer build. A placa (só na de depuração) começa no modo do padrão e troca para 2 e para o normal.
- O `ArtResolution` desliga o desenho do `SubViewport` (`UPDATE_DISABLED`) enquanto o `MapArea` não está visível, como quando a luta, a Mochila ou a Loja ficam por cima, e o religa ao voltar (`_follow_visibility`). Sem isso, o mapa escondido continuaria sendo desenhado a cada quadro.
- `application/run/max_fps=60` no `project.godot`: na tela de 120 Hz, o jogo não tenta passar de 60, o que esquenta menos o celular e evita que ele baixe a própria velocidade.

## O que muda no visual

- O que fica parado não muda: terreno, árvores, casas, água, névoa, luz e tempo.
- O Domador, os Ecobeasts e os NPCs andam de pixel da arte em pixel da arte (no zoom 2 de um celular de 1080 px, passos de 3 pixels reais) e podem ficar até 1 pixel da arte ao lado de onde estariam.
- A câmera rola liso. Durante a pinça e nos movimentos de câmera das cenas, o mapa é desenhado como antes e volta à resolução da arte quando o zoom assenta.
- Os nomes dos prédios, o escurecer das cenas e a interface ficam fora e seguem nítidos.

## Conferir

- O jogo roda sem erro de script.
- No PC, em Liora: a foto com e sem a resolução da arte é igual; tocar num hexágono 3 linhas abaixo leva o Domador até ele; com a Mochila por cima, o `SubViewport` fica desligado, e na volta é desenhado de novo.
- No celular (o dono): o FPS em Liora e num mapa sorteado e se o andar em passos de pixel da arte agrada. Se não agradar, o modo 2 é trocar `DEFAULT_ART_TEXELS` para 2.
