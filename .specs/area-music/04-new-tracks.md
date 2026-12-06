# 04. As músicas novas

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [battle-intro/02](../battle-intro/02-battle-music.md) (o `compose.py`)

## Contexto

Só existe uma música de Explorar. Para as listas fazerem diferença, cada clima ganha 2 músicas, compostas no mesmo estilo retrô das de hoje.

## Requisitos

- **RF-01:** O `client/assets/music/compose.py` ganha 6 partituras originais, sem melodia de jogo nenhum, e escreve `town_1.ogg`, `town_2.ogg`, `calm_1.ogg`, `calm_2.ogg`, `danger_1.ogg` e `danger_2.ogg`, com os mesmos 4 canais (os dois pulsos, o triângulo e o ruído).
- **RF-02:** Cada uma toca de 60 a 90 s e termina numa cadência, sem loop (`loop=false` no `.import`), para a próxima da lista entrar.
- **RF-03:** Os climas:
  - **Cidade:** maior, andamento médio, alegre e de passeio, com a percussão leve.
  - **Campo:** maior ou modal, lento, aberto, quase sem percussão.
  - **Perigo:** menor, andamento mais rápido, o baixo insistente e a percussão marcada, sem virar música de luta.
- **RF-04:** As duas de cada clima têm tonalidade e melodia diferentes, para não parecer a mesma música.
- **RF-05:** A `explore.ogg` e as músicas de luta não mudam.

## Critérios de aceite

- [x] `python client/assets/music/compose.py` escreve as 6, e o Godot as importa sem loop.
- [ ] O dono ouve no F2 (o ▶ da seção Músicas) e aprova cada uma.

## Verificação

Em 2026-11-28, o `compose.py` escreveu as 6: Cidade 1 (fá maior, 112 bpm, 74,1 s), Cidade 2 (ré maior, 104 bpm, 79,7 s), Campo 1 (dó maior, 76 bpm, 83,7 s), Campo 2 (ré dórico, 84 bpm, 75,9 s), Perigo 1 (mi menor, 138 bpm, 74,0 s) e Perigo 2 (sol menor, 128 bpm, 64,8 s). As 4 de antes saíram com o mesmo md5, e o `--import` do Godot gerou os `.import` com `loop=false`.

## Notas da implementação

- O Campo toca o arpejo em colcheias e o baixo em semínimas (`Song.arp_step` e `bass_step`, que nas outras ficam em 1 e 2).
- Os acordes novos: si maior, si bemol maior, dó menor, mi bemol maior e sol menor.

## Tarefas

- [x] As 6 partituras e o `.import` de cada uma.
