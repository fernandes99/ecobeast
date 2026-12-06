# Creature sounds

Cada Ecobeast tem um som característico, só dele, que mais tarde toca quando o Domador o seleciona ou quando ele entra na luta.

## Contexto

O jogo não tinha nenhum som de Ecobeast: só os de dano (`res://assets/sounds/hits/`) e o da Técnica Arranhão. O dono quer que cada Ecobeast tenha o seu som, "o som característico dele", e desistiu do som de derrota. Os sons ainda vão ser feitos, então a primeira entrega organiza onde cada um mora e mostra no visualizador de conteúdo quem já tem. Por enquanto o jogo fica em silêncio.

## Decisões

| Decisão | Motivo |
| --- | --- |
| Um som por espécie, também para cada Evolução | Pedido do dono: "cada ecobeast vai ter seu som" |
| Sem som de derrota | O dono desistiu dele |
| O arquivo é `res://assets/creatures/<slug>/call.wav`, ao lado do `front.png` | O nome em inglês, como os outros arquivos da pasta, a pedido do dono. `call`, e não `cry`, porque "cry" é o termo do Pokémon para isso (decisão de Claude, aceita pelo dono) |
| `.wav`, como os sons das Técnicas e de dano | Um formato só para os sons do jogo |
| Na fase 01, o som não toca em nenhum lugar do jogo | Pedido do dono: "por enquanto fica em silencio" |
| O dono manda os sons; nenhum é gerado. Desde a [02](02-ruvo-call.md), Claude também gera, quando o dono pede: sons de chip de videogame antigo, que não imitam um bicho de verdade | Como os ícones das Técnicas. O dono pediu o do Ruvo "característico mas não animalesco" e "que lembre um jogo retro" |

## Fora do escopo

- Tocar o som no jogo (ao selecionar, ao entrar na luta e onde mais o dono decidir): é a próxima fase, ainda sem spec.
- Som de derrota.
- O som do Domador.

## Fases

| Fase | Entrega | Status |
| --- | --- | --- |
| [01-call-files](01-call-files.md) | O lugar do `call.wav` e a linha "call" no visualizador de conteúdo | concluída (aprovada pelo dono em 2026-12-05) |
| [02-ruvo-call](02-ruvo-call.md) | O som do Ruvo, um "ru-vo" rápido de chip, gerado por `art-source/ruvo/call.py` | concluída (aprovada pelo dono em 2026-12-05) |
| [03-all-calls](03-all-calls.md) | O som dos outros 49 Ecobeasts, no mesmo chip, gerados por `art-source/calls/make_calls.py`: sílabas do nome, o efeito do Elemento e o jeito de cada um | concluída (aprovada pelo dono em 2026-12-05) |
| [04-nearby-sounds](04-nearby-sounds.md) | O barulho dos Ecobeasts selvagens perto do Domador no Explorar: o chão do bioma ou um rosnado, vindo do lado dele e mais baixo de longe | concluída (falta o dono conferir no jogo) |
