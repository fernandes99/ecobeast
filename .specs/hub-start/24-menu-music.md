# 24. A música do Hub e das telas de menu

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [07-opening](07-opening.md) (a música da abertura) e `.specs/area-music/03-playback.md` (o `Music.play_list`)

## Contexto

Em 2026-12-06, o dono pediu: "eu quero uma musica para o hub (vão ser duas que podem tocar aleatoriamente), que vai ter em todas as páginas de quando o usuário estiver na interface".

Até aqui, o Hub e as telas de menu ficavam em silêncio. Só a abertura do Hub tinha a `opening.ogg`, que some no fim.

A primeira tentativa foi no PixelLab (`create_music`), mas a conta do dono não tem o tier 2, que a música exige. O dono escolheu seguir pelo `compose.py`, ouviu as duas músicas de teste e aprovou as duas como estão.

## Requisitos

- **RF-01 (as músicas):** duas músicas novas no `compose.py`, as duas no mesmo estilo calmo de "estar em casa" e cada uma com a sua cara:
  - `hub_1` (fá maior, 96 BPM, balanço leve, melodia na quadrada de 25%, bateria do padrão `town`);
  - `hub_2` (sol maior, 88 BPM, melodia fina de 12,5% como um sino, baixo em oitavas, bateria do padrão `explore`).

  As duas tocam inteiras, sem loop, e terminam numa cadência, como as músicas das áreas das ilhas.
- **RF-02 (a lista do menu):** nas telas de menu, o `Music` toca a lista `hub_1` e `hub_2` pelo `play_list`. Ele sorteia uma, puxa a outra quando ela acaba e troca suave.
- **RF-03 (sem recomeçar):** passar de uma tela de menu para outra não troca nem recomeça a música.
- **RF-04 (as telas de menu):** `hub`, `shop`, `team`, `storage`, `bag`, `codex`, `creature_details`, `profile`, `settings`, `appearance`, `starter_select`, `league`, `ranked`, `heal_station`, `archipelago`, `travel`, `explore_menu` e `placeholder`. Elas também valem quando abertas por cima de Explorar, como o Hub sobre a ilha casa ou a tela Ecobeasts aberta do mapa. Ao fechar, Explorar volta à música da ilha, como já fazia depois da luta.
- **RF-05 (as que têm a sua):** Explorar, a apresentação de Explorar, a luta e os Interiores seguem com a música que já tinham. No login, a música some.
- **RF-06 (a abertura):** enquanto a `opening.ogg` toca na chegada do Hub, a lista do menu espera. No fim da chegada, a música do menu entra trocando suave com a abertura, que já está sumindo.

## Critérios de aceite

- [x] `compose.py hub_1 hub_2` gera os dois `.ogg` em `client/assets/music/`.
- [x] O jogo abre sem erro de script, e uma cena temporária conferiu a troca pelo `Router` (a mesma música entre Hub, Loja e Ecobeasts, nada em Explorar, o sumiço no login e a espera da abertura).
- [ ] O dono confere no jogo: a música toca no Hub, segue igual ao abrir a Loja e a tela Ecobeasts, troca para a da ilha em Explorar e para a da luta na luta.

## Como ficou

- A lista e as telas são as constantes `MENU_TRACKS` e `MENU_SCREENS` do `Music`, que ouve o `Router.screen_changed` (o `Router` vem antes dele nos autoloads). O `Music.play_menu()` é a lista do menu; o Hub chama ele no fim da chegada.

## Arquivos

- `client/assets/music/compose.py`: as partituras `hub_1` e `hub_2`.
- `client/assets/music/hub_1.ogg` e `hub_2.ogg` (novos, com os `.import`).
- `client/core/autoload/music.gd`: `MENU_TRACKS`, `MENU_SCREENS`, `play_menu` e a escuta do `Router`.
- `client/screens/hub/hub_screen.gd`: a música do menu no fim da chegada.
