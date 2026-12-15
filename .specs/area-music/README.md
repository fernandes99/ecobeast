# Area music

Cada lugar da ilha tem a sua música: a cidade, o campo tranquilo, a área de risco com Ecobeasts e Domadores. O dono escolhe no F2 uma lista de músicas para cada área, e o jogo sorteia uma delas a cada vez.

## Contexto

Em 2026-11-26, o dono pediu: "quero escolher quais sons vão tocar em cada área que eu selecionar no F2, e quero que seja uma lista de sons e que toque de forma aleatória, às vezes vai ser um som naquele momento, às vezes vai ser outro. Eu quero fazer isso para que, quando o jogador esteja na cidade, fique com um som; caso ele esteja fora da cidade, numa área tranquila, seja outro som; caso ele entre numa área de risco, de Ecobeasts e Domadores, seja outro som". Perguntado onde ficam as listas, ele respondeu: "Em ambos, uma área de Ecobeast pode selecionar som para tocar. E vamos ter uma camada própria também."

Hoje Explorar toca uma música só, a `explore.ogg`, que se repete sem parar, pelo autoload `Music`. As áreas do F2 servem só para os Ecobeasts nascerem, e o jogo nem sabe em que área está cada hexágono.

## Decisões

| Decisão | Motivo |
| --- | --- |
| "Som" aqui é a música de fundo, faixas inteiras | O pedido fala do clima de cada lugar, que a música de fundo já faz em Explorar |
| As listas ficam nas áreas de Ecobeasts e numa camada própria, as áreas de música | Pedido do dono ("em ambos"). A cidade não tem Ecobeasts, e uma área de música pode cobrir várias áreas de Ecobeasts |
| Num hexágono com as duas, vale a área de música; sem ela, a lista da área de Ecobeasts; sem nenhuma lista, a `explore.ogg` de hoje | A área de música é pintada de propósito, por cima. Decisão de Claude |
| As músicas são um catálogo (`music_tracks`), com o arquivo em `res://assets/music/<slug>.ogg` | Como as vozes: o F2 lista o catálogo, e a ilha guarda só ids |
| Uma música da lista toca inteira; quando acaba, sai outra, sorteada, nunca a mesma duas vezes seguidas (com 2 ou mais na lista) | O pedido: "às vezes um, às vezes outro" |
| Ao entrar num hexágono de outra lista, a música troca suavemente (uma some e a outra entra, em 1,5 s); entre duas áreas com as mesmas músicas, ela continua | Para a troca não cortar a música no meio do passo |
| Só nas ilhas; o mapa sorteado continua com a `explore.ogg` | As áreas só existem nas ilhas |
| 6 músicas novas, 2 de cada clima (Cidade, Campo e Perigo), compostas pelo `compose.py` no estilo retrô das de hoje | Hoje só existe uma música de Explorar. Com 2 por clima, o sorteio já faz diferença no primeiro dia. Decisão de Claude |

## Fora do escopo

- A música das salas (interiores), da luta e da Home.
- Sons de ambiente soltos (pássaros, vento, ondas) por cima da música.
- Trocar a música pela parte do dia.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-music-data](01-music-data.md) | O catálogo `music_tracks`, as listas nas áreas de Ecobeasts, as áreas de música no rascunho e na ilha publicada, e a lista de cada hexágono no mapa de Explorar | concluída |
| [02-editor](02-editor.md) | No F2, as músicas no painel da área de Ecobeasts e a ferramenta Música, que pinta as áreas de música | concluída (aprovada pelo dono em 2026-12-05) |
| [03-playback](03-playback.md) | Explorar toca a lista do hexágono do Domador, sorteando, e troca suavemente entre listas | concluída (aprovada pelo dono em 2026-12-05) |
| [04-new-tracks](04-new-tracks.md) | As 6 músicas novas, 2 de Cidade, 2 de Campo e 2 de Perigo | concluída (aprovada pelo dono em 2026-12-05) |
| [05-more-tracks](05-more-tracks.md) | Mais 15 músicas, cada uma com o seu jeito, 2 delas bem calmas (a Brisa e o Lago) | concluída (aprovada pelo dono em 2026-12-05) |
| [06-twenty-tracks](06-twenty-tracks.md) | Mais 20 músicas, todas diferentes, 2 delas calmas (o Amanhecer e a Cantiga de ninar) | concluída (falta o dono ouvir) |
