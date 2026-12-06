# 04. A música da luta da Arena

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [02-battle-music](02-battle-music.md) e `.specs/arenas-league/` (a placa da porta)

## Contexto

Em 2026-12-06, o dono pediu a música da luta de cada Arena e logo corrigiu: "na verdade faz 1 só para arena, caso precise mais eu crio."

Até aqui, toda luta contra Domador, de Arena ou não, tocava a `battle_tamer`.

## Requisitos

- **RF-01 (a música):** `battle_arena` no `compose.py`, épica, em mi menor e a 160 BPM, com uma subida a sol maior na parte do meio e a bateria `arena`. Como as outras de luta, ela tem uma abertura de 2 compassos tocada uma vez (as batidas de mi e dó e a descida até o ré sustenido) e repete do fim da abertura (`loop=true` e `loop_offset` no `.import`).
- **RF-02 (onde toca):** nas lutas contra os Domadores de uma sala de Arena, o Mestre e os da sala dele. O Interior sabe que a sala é de Arena pela placa da porta (`gate.kind == "arena"`, de `GET /v1/me/interiors/:id/gate`), e o `BattleIntro.cover` recebe `&"arena"`.
- **RF-03 (o resto):** a Liga, os Domadores do mapa, o Desafiar e os Domadores de outras salas seguem com a `battle_tamer`. O toque de vitória e o sumiço na derrota não mudam.

## Critérios de aceite

- [x] `compose.py battle_arena` gera o `.ogg`, com a volta em 3 s.
- [x] O jogo abre sem erro de script, e uma cena temporária conferiu a música em loop e a sala de Arena marcada só com a placa `arena`.
- [ ] O dono confere no jogo, numa luta de Arena.

## Arquivos

- `client/assets/music/compose.py`: a partitura `arena_battle` e o padrão de bateria `arena`.
- `client/assets/music/battle_arena.ogg` e o `.import` (novos).
- `client/core/autoload/music.gd`: `&"arena"` em `BATTLE_TRACKS`.
- `client/core/autoload/battle_intro.gd`: o comentário do `cover`.
- `client/screens/interior/interior_screen.gd`: `_arena`, da placa, e a música no `_finish_talk`.
