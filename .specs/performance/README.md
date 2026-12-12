# performance

O mapa de Explorar e o de Liora mais leves no celular, sem perder a qualidade da arte, e o pedido do mapa sorteado sem estourar o tempo de espera do jogo.

## Contexto

Em 2026-12-09, o dono disse que o mapa de Explorar e o de Liora ficam com o FPS baixo no celular, e que o mapa sorteado demora tanto a gerar que o pedido estoura o tempo.

O que a investigação achou:

| O quê | Onde | Medida ou motivo |
| --- | --- | --- |
| O jogo desiste de todo pedido em 10 s | `Api.TIMEOUT_SECONDS` (`client/core/autoload/api.gd`) | O "timeout do servidor" é o do jogo, não o do Render |
| Gerar o mapa sorteado de 10.000 hexágonos | `generateMap` (`server/src/domain/exploration/map-generator.ts`) | De 0,3 a 0,47 s no PC; o Render dá uma fração de um núcleo, então lá são vários segundos |
| A resposta do mapa | `POST /v1/me/exploration` | Cerca de 580 KB de JSON, sem compressão |
| O shader do terreno no chão desenhado | `hex_grounds.gdshader`, código 3 | Até umas 40 leituras de textura por pixel, a cada quadro |
| Três camadas por cima da tela inteira | `FogLayer`, `DayLightLayer` (que copia a tela e, à noite, percorre até 32 luzes, 48 brilhos de lava e 32 enxames por pixel) e `WeatherLayer` | Rodam em cada pixel real da tela: no zoom 2 de um celular de 1080 px de largura, cada pixel da arte são 3 × 3 pixels reais com a mesma conta |
| As linhas do mapa de Explorar são uma peça só, da largura da ilha | `HexMapView.chunk_columns = 0` fora do editor | O Godot não descarta o que está fora da tela; o F2 já divide em pedaços de 16 colunas |

## Objetivos

1. O pedido do mapa sorteado e o da apresentação esperam o bastante para o Render responder.
2. Uma placa de desempenho no celular mostra o FPS e o custo de cada quadro, e liga e desliga cada camada, para medir o que pesa no aparelho de verdade.
3. As linhas de Explorar e de Liora são montadas em pedaços, e o que está fora da tela deixa de ser desenhado.
4. O dono testa no celular, pela placa, o mapa desenhado na resolução da arte e decide se ele vira o padrão.
5. O mapa desenhado na resolução da arte vira o padrão, e o jogo fica em no máximo 60 FPS (o dono não pôde medir e escolheu o modo 1 em 2026-12-12).

## Anti-objetivos

- A arte não muda: nenhum shader perde efeito, e nenhuma textura é trocada.
- O gerador do mapa não muda nesta iniciativa. Os mapas prontos de antemão são a iniciativa `daily-maps` do roadmap.
- O modo de desenho do Godot (Mobile ou Compatibility) só muda na fase 6, se as anteriores não bastarem.

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| 30 s para o mapa (o sorteado e o da ilha) e para a apresentação; as outras rotas seguem em 10 s | Só elas geram mapas no servidor. Esperar mais em toda rota esconderia um servidor fora do ar |
| A placa só existe na build de depuração e abre com três dedos na tela ou com o F7 | O APK de teste do dono é de depuração, e o celular não tem as teclas F. O F4 já é o Debug de Explorar |
| A placa fica pequena num canto e não cobre o mapa | Um painel grande por cima mudaria o próprio custo que ela mede |
| O pedaço de Explorar é de 16 colunas, como no F2 | No zoom 1, a tela mostra umas 11 colunas: no máximo 2 pedaços por linha aparecem |
| O teste da resolução da arte é uma chave da placa, não o padrão | O dono quer ver como fica antes de decidir |
| A resolução da arte vira o padrão no modo 1, sem medir no celular (fase 5) | O dono não pôde medir; ele escolheu o modo 1, que mais corta o trabalho da placa de vídeo |
| No máximo 60 FPS em todo o jogo | O Moto G84 tem tela de 120 Hz; tentar passar de 60 só esquenta o celular |

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-map-timeout](01-map-timeout.md) | 30 s de espera para o mapa e para a apresentação | concluída (falta o dono conferir no celular) |
| 2 | [02-perf-overlay](02-perf-overlay.md) | A placa de desempenho: FPS, tempos e as chaves das camadas | concluída (falta o dono medir no celular) |
| 3 | [03-explore-chunks](03-explore-chunks.md) | As linhas de Explorar em pedaços de 16 colunas | concluída (falta o dono conferir no celular) |
| 4 | [04-art-resolution](04-art-resolution.md) | O teste do mapa desenhado na resolução da arte, pela placa | concluída (falta o dono testar no celular e decidir) |
| 5 | [05-art-default](05-art-default.md) | A resolução da arte (modo 1) como padrão, o mapa escondido sem desenho e o limite de 60 FPS | concluída (falta o dono conferir no celular) |
| 6 | 06-compatibility | Testar o modo de desenho Compatibility, se as fases anteriores não bastarem | planejada |
