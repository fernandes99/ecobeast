# 04. O tempo na luta

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01](01-world-weather.md), [03](03-falling-weather.md), [board-battle](../board-battle/)

## Contexto

O tempo aparece no mapa (fases 02 e 03), mas ainda não vale na luta. Esta fase prende o tempo no começo das lutas de Explorar, dá +5% ao Elemento dele no dano, desenha o tempo leve por cima do tabuleiro e mostra o selo com o bônus.

## Escopo

- O tempo no começo de `POST /v1/me/board-battle/wild`, `/tamer` e `/island-tamer`, guardado na luta.
- O `weatherMultiplier` no fator "outros" do dano.
- O `weather` na resposta da luta.
- O desenho no tabuleiro e o selo na tela da luta.
- O tempo forçado do F4 na luta (`debug_weather_id`).

## Fora do escopo

- Arena, Liga, Glória, Desafiar, a luta de teste e o Testar técnica, que ficam sem tempo.
- A luta numa sala com campo, que fica sem tempo como fica sem a luz da hora.

## Requisitos

- **RF-01:** No começo da luta, o servidor acha o tempo que aparece no hexágono do Domador: o tempo do mundo de agora, traduzido pelo bioma do hexágono (guardado na exploração, ou Planície) e pela parte do dia. O resultado vai para a cópia do catálogo da luta e não muda até o fim.
- **RF-02:** `calculateDamage` multiplica por `1 + bonus_percent / 100` quando o Elemento da Técnica é o do tempo, para os dois lados.
- **RF-03:** A resposta da luta traz `weather`: `{ id, element_id, bonus_percent }` ou `null`.
- **RF-04:** O corpo das três rotas aceita `debug_weather_id`, que só vale com `ENABLE_TEST_BATTLE`. O jogo manda o tempo forçado no F4.
- **RF-05:** O tabuleiro desenha o tempo preso, com os ingredientes pela metade e a neblina no máximo 0,3, entre o chão e o filtro da hora. Os Ecobeasts ficam embaixo do tempo; a barra de HP e os chips, por cima.
- **RF-06:** O selo fica no canto de cima à direita do tabuleiro, logo abaixo do cartão do inimigo: o ícone, o nome e "Elemento +5%" na cor do Elemento (clareada quando é escura demais para o painel). Sem tempo ou sem bônus, ele some.

## Critérios de aceite

- [x] Os testes do dano cobrem o bônus no Elemento do tempo, o fator 1 nos outros e a luta sem tempo.
- [x] O e2e da luta selvagem traz um tempo do mundo (nunca Neve nem Tempestade de areia na Planície), o `debug_weather_id` força a Neve, e a luta de teste vem sem tempo.
- [ ] Na luta de Explorar com Chuva, o tabuleiro tem chuva leve e o selo "Chuva · Água +5%".
- [ ] Um tempo que muda durante a luta não muda o selo nem o bônus.

## Desenho técnico

- Servidor: `BattleWeather` e `BattleCatalog.weather` em `src/domain/battle/types.ts`, `weatherMultiplier` em `src/domain/battle/damage.ts`, `BoardBattleService.exploreWeather` (`src/board-battle/`), `BattleRecordsService.weatherBiomeAt` e os hexágonos de bioma na exploração (`weatherBiomes`).
- Jogo: `BoardBattleView.weather_*`, `BoardView.set_weather`, `ui/components/weather_badge.gd` (`WeatherBadge`) e o `_force_weather` do `ApiGameService`.
