# arena-field

A luta dentro de uma sala acontece na própria sala, num campo de lajes hexagonais, e não mais na grama.

## Contexto

Em 2026-12-01, o dono perguntou: "nas lutas de interior, eu precisa pensar como vamos colocar o campo de batalha, como você pensa que podemos fazer esse campo de batalha? Principalmente para as arenas...". Hoje, a luta contra um Domador de uma sala (os de treino, o Mestre da Arena e os 5 da Liga) abre sem bioma, e o tabuleiro sai no chão padrão de Explorar, a grama da Planície (`BoardView.DEFAULT_BIOME`).

Claude mostrou três prévias na Arena do Castelo, com um tabuleiro de 5×6 e Ecobeasts de verdade em cima:
- **A:** a grade de hexágonos desenhada sobre o piso de quadrados;
- **B:** o mesmo piso recortado em hexágonos;
- **C:** o campo calçado com lajes de seis lados, na pedra do campo, com o resto da sala nos quadrados.

O dono escolheu: "C, lajes hexagonais".

A prévia também mostrou que um tabuleiro de 5×6 já passa do campo da sala, e que os sorteados, de até 16 colunas, não cabem nela.

## Objetivos

1. A luta contra um Domador de uma sala com campo mostra a sala inteira, parada, com o tabuleiro calçado de lajes hexagonais no lugar do campo.
2. O tabuleiro dessa luta é sempre o mesmo, o do campo da sala, sem sorteio nem mordidas: quem tenta de novo encontra o mesmo lugar.
3. As 8 salas de Arena ([arena-rooms](../arena-rooms/)) já nascem com o campo, cada uma com a laje do seu tema.

## Anti-objetivos

- As regras da luta não mudam: a fila, o andar, o alcance, as marcas da casa (`arena_marks`) e a câmera continuam como são.
- A luta de Explorar e o tabuleiro sorteado não mudam.
- Obstáculos no campo, como pilares ou favos que bloqueiam, ficam para depois. O tabuleiro ainda não tem obstáculos (board-battle, "fora do escopo").
- Os NPCs da sala não aparecem durante a luta: a torcida e o Mestre assistindo ficam para depois.

## Decisões

| Decisão | Motivo |
| --- | --- |
| O campo calçado de lajes hexagonais, e o resto da sala nos quadrados | Escolha do dono (prévia C). As juntas de um piso de quadrados brigam com a grade de hexágonos (A e B). A Arena é construída para lutar, então o calçamento hexagonal faz sentido dentro do mundo |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| O campo é um dado da sala (`interiors.field_*`): o tamanho do tabuleiro, onde ele fica em pixels da sala e a laje. Sala sem campo luta como hoje | Qualquer sala pode ganhar um campo depois, não só as de Arena. O servidor decide o tabuleiro, então ele precisa saber o tamanho |
| A sala é desenhada na escala 3: o quadrado de 16 px vira 48 px, e a laje de 32×29 px vira o hexágono de 96×87 da luta, com os mesmos cantos do `BoardView.CORNERS` | O hexágono da luta não muda de tamanho, e a laje sai em pixels inteiros |
| As 8 salas de Arena ganham um campo de 5×5, centrado no campo de lajes da planta, entre o tapete do Mestre e o capacho | É o maior tabuleiro que cabe entre as colunas da planta de 19×16. As Arenas de hoje são todas 1×1 (first-arenas), e o 5×5 também aceita o 2×2 e o 3×3, apertados |
| O servidor acha a sala pelo NPC do Domador (`interior_npcs`); na Liga, pela sala dela (`leagues.interior_id`) | Os Domadores não guardam a sala; o NPC posto nela é o que liga os dois |
| A laje de cada tema sai de um script, o `make_arena_field.py`, a partir das cores do tile do campo de cada tema | O mesmo caminho das salas (`make_arena_rooms.py`); refazer é rodar de novo |

## Fases

| #   | Fase                              | Status   |
| --- | --------------------------------- | -------- |
| 1   | [01-room-field](01-room-field.md) | concluída (aprovada pelo dono em 2026-12-05) |
| 2   | O campo no F2: a ferramenta Campo de luta do modo Interiores, que põe, move e muda o tamanho e a laje do campo de qualquer sala | proposta |
