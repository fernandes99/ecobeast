# 02 — A placa de desempenho

Uma placa pequena em Explorar, só na build de depuração, que mostra quanto cada quadro custa e liga e desliga cada camada do mapa, para o dono medir no celular o que pesa.

## Abrir e fechar

- Três dedos na tela ao mesmo tempo abrem e fecham (o celular não tem as teclas F). No PC, o F7.
- Só com `OS.is_debug_build()`: o APK de teste do dono é de depuração; a build de lançamento não tem a placa.

## O que mostra

Atualizado 2 vezes por segundo, na fonte pequena:

- O FPS (`Performance.TIME_FPS`).
- O tempo do quadro na CPU (`Performance.TIME_PROCESS`, em ms).
- O tempo do desenho na placa de vídeo, pelo `RenderingServer.viewport_set_measure_render_time` e o `viewport_get_measured_render_time_gpu` da janela (e da tela do teste da fase 4, quando ligado), em ms.
- As chamadas de desenho e os objetos do quadro (`RenderingServer.get_rendering_info`).
- O modo de desenho do Godot (`rendering/renderer/rendering_method`) e o tamanho da janela em pixels reais.

## As chaves

Cada chave começa no estado de hoje e volta a ele ao fechar a tela:

| Chave | O que faz |
| --- | --- |
| Névoa | Esconde a `FogLayer` |
| Luz | Esconde a `DayLightLayer` |
| Noite | Prende a luz na meia-noite (`DayLightLayer.fixed_hour`), para medir as luzes, a lava e os vagalumes sem esperar a noite do relógio |
| Tempo | Esconde a `WeatherLayer` e o relâmpago |
| Decorações | Esconde as faixas de decoração do `HexMapView` (árvores, peças e atores ficam; só as faixas somem) |
| Animações | Para o vento, a água e a fumaça (`HexMapView.animated`) |
| Minimapa | Esconde o minimapa |
| Arte | O teste da fase 4: Normal, 2 pixels por pixel da arte ou 1 pixel por pixel da arte |

## Onde

- `screens/exploration/perf_overlay.gd` (`PerfOverlay`, um `PanelContainer` montado por código), no `SafeArea` de Explorar, embaixo da fileira de cima, à esquerda.
- A `ExplorationScreen` cria a placa na build de depuração, lê os três dedos no `_input` e liga as chaves pelos sinais dela.

## Conferir

- No PC, o F7 abre a placa, os números mudam e cada chave some com a camada dela.
- No celular, três dedos abrem a placa; o dono mede o FPS com cada chave e conta o que pesou.
