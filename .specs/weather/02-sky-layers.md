# 02. O céu por cima do mapa

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01](01-world-weather.md), [day-night/02](../day-night/02-day-light.md), [explore-hud/04](../explore-hud/04-top-info.md)

## Contexto

O jogo já sabe o tempo de agora (fase 01), mas nada aparece. Esta fase desenha o céu (as nuvens com a sombra no chão, o sol e a neblina) por cima de Explorar e da ilha da Home, e põe o ícone do tempo na HUD de Explorar. A chuva e o resto do que cai ficam para a fase 03, no mesmo shader.

## Escopo

- O `WeatherLayer` (`ui/components/weather_layer.gd`) e o shader `weather.gdshader`, com as receitas do [architecture.md](architecture.md#o-desenho).
- A camada em Explorar, entre o mapa e o `DayLightLayer`, traduzida pelo bioma do hexágono do Domador.
- A camada na ilha da Home, traduzida pela Planície.
- Os 9 ícones de `assets/weather/` e o tempo na placa da hora de Explorar.

## Fora do escopo

- A chuva, a neve, as folhas, a areia e o relâmpago (fase 03). O tabuleiro da luta (fase 04).
- O editor de ilhas (F2), que fica sem tempo.

## Requisitos

- **RF-01:** O shader trabalha no grid do pixel da arte (`art_origin`, `art_scale`), como o `DayLightLayer`. As nuvens e a sombra andam com o vento, presas ao mapa, e a borda da nuvem tem dois degraus, como pixel art.
- **RF-02:** O shader só mistura por cima, sem ler a tela. O `DayLightLayer` vem depois e escurece o tempo à noite.
- **RF-03:** O desenho de agora é a soma das receitas pela força de cada tempo (`WorldWeather.shown_blend`). Cada ingrediente anda até a meta a 0,35 por segundo, e a troca de bioma leva uns 3 s. Ao abrir a tela, o tempo já aparece pronto (`snap`).
- **RF-04:** A neblina abre em volta do Domador em Explorar (`set_player`).
- **RF-05:** Com todos os ingredientes em 0, a camada fica invisível.
- **RF-06:** A placa da hora de Explorar mostra, depois de um separador, o ícone e o nome do tempo mais forte que aparece agora. Sem tempo, eles somem.
- **RF-07:** O tempo forçado no F4 aparece em Explorar e na Home.

## Critérios de aceite

- [ ] Em Explorar, o Nublado mostra nuvens passando com a sombra no chão, o Ensolarado um tom quente com raios, e a Neblina uma névoa mais rala perto do Domador.
- [ ] À noite, as nuvens escurecem com o mapa.
- [ ] Andar da Planície para a Neve com Chuva troca o desenho aos poucos, em uns 3 s.
- [ ] A placa mostra o tempo e muda com ele.
- [ ] A ilha da Home mostra o mesmo tempo da Planície.

## Desenho técnico

- Jogo: `ui/components/weather_layer.gd` (`WeatherLayer`, as receitas, a força e o clarão), `ui/components/weather.gdshader`, `screens/exploration/exploration_screen.gd` (`_build_weather`, `_sync_view_layers`, `_show_biome`), `screens/exploration/explore_plates.gd` e `screens/hub/hub_island.gd`.
- Ícones: `assets/weather/make_weather_icons.py` gera os 16×16.
- O ruído usa um hash sem seno, porque o seno de números grandes perde precisão na placa de vídeo e desenha as nuvens em blocos.
