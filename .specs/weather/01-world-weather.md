# 01. O tempo do mundo

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [day-night/01](../day-night/01-world-clock.md)

## Contexto

O tempo ainda não existe. Esta fase cria os dados, a conta e a rota, e o jogo passa a saber o tempo de agora. Nada aparece na tela ainda; o F4 só mostra o tempo em texto (ver o [architecture.md](architecture.md)).

## Escopo

- As tabelas `weathers`, `weather_transitions` e `weather_biome_variants` no banco, no seed e no catálogo do jogo, e a FK de `skill_effects.weather_id`.
- A conta do tempo no domínio do servidor e a rota `GET /v1/world-weather`.
- A tradução do tempo pelo bioma do mapa e pela parte do dia, no servidor e no jogo.
- A exploração em memória guarda os hexágonos que traduzem o tempo (Neve, Geleira e Deserto), para a luta da fase 04.
- O autoload `WorldWeather` e, no F4, o tempo de agora em texto e o forçar.

## Fora do escopo

- O desenho do tempo (fases 02 e 03) e a luta (fase 04).

## Requisitos

- **RF-01:** As três tabelas e o conteúdo inicial são os do [architecture.md](architecture.md), com os `CHECK`: `slug` no padrão, `bonus_percent` de 0 a 100 e 0 sem Elemento, `min_seconds` ≥ 120, `max_seconds` ≥ `min_seconds`, `weight` ≥ 1 e `from` diferente de `to`.
- **RF-02:** Os biomas do mapa que não estão em `biomes` entram na tradução como um bioma da tabela: a Geleira como Neve, a água de lago (`lshallow`, `ldeep`) como a água do mar. O Vulcão não traduz nada.
- **RF-03:** `worldSegmentAt(nowMs, table)` devolve o segmento que contém `nowMs`, pela conta do architecture.md. O mesmo instante dá sempre o mesmo segmento.
- **RF-04:** Um tempo sem linha em `weather_transitions` fica nele mesmo no segmento seguinte.
- **RF-05:** `shownWeatherId(worldId, mapBiome, phaseSlug, table)` aplica primeiro a variante do bioma e depois a da noite.
- **RF-06:** `GET /v1/world-weather`, sem login, devolve `previous_weather_id`, `current` (`weather_id`, `elapsed_s`, `duration_s`) e os 3 próximos em `next`. No segmento 0, o anterior é o próprio tempo.
- **RF-07:** O `WorldWeather` conta sozinho a partir da resposta e pede de novo ao chegar ao último segmento conhecido, ao entrar em Explorar e quando o app volta do segundo plano. Antes da primeira resposta, o tempo é Limpo com força 1.
- **RF-08:** `WorldWeather.world_blend()` devolve os um ou dois tempos com força acima de 0, somando 1, com a troca de 120 s centrada na fronteira.
- **RF-09:** No F4, a aba Tempo mostra o tempo do mundo, a força e quanto falta, e força um tempo e uma força só neste aparelho.

## Critérios de aceite

- [x] Os testes do domínio cobrem a mesma resposta para o mesmo instante, a escada sem Limpo → Chuva, a duração entre o mínimo e o máximo, o tempo sem transição e a tradução (Neve, Geleira, Deserto, Ensolarado à noite).
- [x] Ao longo de 30 dias de jogo, a Chuva nunca vem logo depois de Limpo, e a Tempestade só vem depois da Chuva.
- [x] O e2e da rota devolve o formato do RF-06, e o banco recusa uma linha que quebra os `CHECK`.
- [ ] O jogo abre com o catálogo novo, e o F4 mostra o tempo mudando.

## Desenho técnico

- Servidor: `src/domain/weather/weather.ts` (conta e tradução), `src/weather/` (serviço, controller e módulo). O serviço lê as três tabelas a cada pedido e guarda o último segmento achado enquanto as tabelas não mudarem.
- Banco: migration `weathers`, à mão.
- Jogo: `domain/models/weather.gd` e `core/autoload/world_weather.gd`, que também faz a tradução (espelho do servidor), porque ela lê o `GameData` e o `domain/` não usa autoload.
