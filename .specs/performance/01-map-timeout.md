# 01 — A espera do mapa

O jogo espera até 30 s pelo mapa de Explorar e pela apresentação do mapa sorteado.

## Por quê

O `Api.request` desiste em 10 s (`TIMEOUT_SECONDS`). No Render, gerar o mapa sorteado e mandar cerca de 580 KB pela rede do celular passa disso, e o jogador vê o erro mesmo com o servidor respondendo.

## O que muda

- `client/core/services/api_game_service.gd`: a constante `MAP_TIMEOUT_SECONDS := 30.0`, passada como `timeout` no `POST /v1/me/exploration` (o mapa sorteado e o da ilha) e no `GET /v1/explore-intro` (as 7 paisagens, geradas na primeira leitura depois que o servidor sobe).
- As outras rotas seguem nos 10 s do `Api`.

## Conferir

- O jogo roda sem erro de script (`godot --headless --path client --quit-after 30`).
- No celular, contra o Render, o Explorar abre o mapa sorteado sem o erro de tempo.
