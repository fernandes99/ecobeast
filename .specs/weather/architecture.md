# Arquitetura do tempo

O desenho que as fases da [weather](README.md) compartilham. Os números marcados _a revisar_ são o ponto de partida e mudam depois de ver no aparelho.

## Os dois níveis do tempo

- **O tempo do mundo:** um só para todos, calculado pela hora. Só alguns tempos existem nesse nível: Limpo, Nublado, Ensolarado, Chuva, Tempestade, Neblina e Ventania.
- **O tempo que aparece:** o tempo do mundo traduzido pelo bioma do hexágono do Domador e pela parte do dia. Na Neve, a Chuva vira Neve. No Deserto, a Ventania vira Tempestade de areia. À noite, o Ensolarado vira Limpo. É esse tempo que o jogador vê e que vale na luta.

## O catálogo

Três tabelas novas no schema `ecobeasts`, servidas no `GET /v1/catalog` como as outras.

**`weathers`**

| Coluna | Tipo | Regra |
| --- | --- | --- |
| `id` | int | id estável |
| `slug` | text, único | `^[a-z0-9_]+$` |
| `name` | text | o nome que o jogador vê, em pt-BR |
| `element_id` | int? | FK `elements`; o Elemento que ganha o bônus, ou `null` |
| `bonus_percent` | int | 0 a 100; 0 quando `element_id` é `null` |
| `night_weather_id` | int? | FK `weathers`; em que tempo este vira à noite, ou `null` (não muda) |
| `min_seconds` | int | ≥ 120; a menor duração no mundo |
| `max_seconds` | int | ≥ `min_seconds`; a maior duração no mundo |

Conteúdo, com as durações da [06](06-weather-balance.md), _a revisar_:

| id | slug | name | Elemento | bonus | à noite | duração |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `clear` | Limpo | — | 0 | — | 300–1200 |
| 2 | `cloudy` | Nublado | — | 0 | — | 300–1200 |
| 3 | `sunny` | Ensolarado | Fogo | 5 | 1 | 300–1200 |
| 4 | `rain` | Chuva | Água | 5 | — | 300–1200 |
| 5 | `storm` | Tempestade | Volt | 5 | — | 300–1200 |
| 6 | `snow` | Neve | Gelo | 5 | — | — |
| 7 | `fog` | Neblina | Sombra | 5 | — | 300–1200 |
| 8 | `gale` | Ventania | Vento | 5 | — | 300–1200 |
| 9 | `sandstorm` | Tempestade de areia | Terra | 5 | — | — |

A Neve e a Tempestade de areia só aparecem pela tradução do bioma. A duração delas não é usada, mas fica preenchida com 300–1200 para passar no `CHECK`. "À noite" vale quando a parte do dia é a `night` (id 4 de `day_phases`).

**`weather_transitions`**: a escada. Ao fim de um tempo, o próximo é sorteado pelo peso entre as linhas que saem dele.

| Coluna | Tipo | Regra |
| --- | --- | --- |
| `from_weather_id` | int | FK `weathers`; parte da PK |
| `to_weather_id` | int | FK `weathers`; parte da PK; diferente de `from_weather_id` |
| `weight` | int | ≥ 1 |

Conteúdo, da [06](06-weather-balance.md), _a revisar_:

```
Limpo      → Ensolarado 27 · Neblina 26 · Ventania 26 · Nublado 21
Nublado    → Limpo 50 · Chuva 46 · Neblina 2 · Ventania 2
Ensolarado → Limpo 100
Chuva      → Tempestade 55 · Nublado 45
Tempestade → Nublado 70 · Chuva 30
Neblina    → Limpo 95 · Nublado 5
Ventania   → Limpo 95 · Nublado 5
```

A Tempestade só vem da Chuva, e a Chuva só vem do Nublado ou de volta da Tempestade. Por isso a chuva nunca começa com o céu limpo. No longo prazo, o Limpo fica no ar uns 40% do tempo (as porcentagens estão no RF-03 da 06).

**`weather_biome_variants`**: a tradução pelo bioma.

| Coluna | Tipo | Regra |
| --- | --- | --- |
| `weather_id` | int | FK `weathers`; parte da PK |
| `biome_id` | int | FK `biomes`; parte da PK |
| `shown_weather_id` | int | FK `weathers` |

Conteúdo inicial:

| Bioma | Chuva | Tempestade | Ventania |
| --- | --- | --- | --- |
| `snow`, `glacier` | Neve | Neve | — |
| `desert` | Nublado | Tempestade de areia | Tempestade de areia |

Um par sem linha não muda. Primeiro vem a tradução pelo bioma, depois a da noite.

A coluna `skill_effects.weather_id` ganha a FK para `weathers` nesta iniciativa. O `CHECK (weather_id IS NULL)` continua, porque as Técnicas que mudam o tempo ficam para depois.

## A conta do tempo do mundo

Um domínio novo no servidor, `server/src/domain/weather/`, sem banco e sem estado, como o `world-clock`:

```
WEATHER_EPOCH_MS = 2026-01-01T00:00:00Z     (o mesmo EPOCH do relógio)
WEATHER_SEED     = um inteiro fixo
segmento 0: tempo Limpo, começa em WEATHER_EPOCH_MS
segmento n:
    duração(n) = min + floor(hash(SEED, n, 0) × (max − min + 1))  segundos, do tempo do segmento n
    tempo(n+1) = sorteio por peso entre weather_transitions do tempo(n), com hash(SEED, n, 1)
```

- `hash` é um número de 0 a 1 que sai só dos três inteiros, sem estado (o mesmo gerador com semente do `map-generator`, ou um hash inteiro).
- `worldWeatherAt(nowMs, catalog)` anda os segmentos a partir do 0 até achar o que contém `nowMs`. São uns 42 mil segmentos por ano, uma conta de milissegundos. O serviço guarda o último segmento achado e volta a andar dali; esse cache cai quando o catálogo é relido.
- Mudar as durações ou os pesos no painel muda o tempo dali em diante e pode trocar o tempo de agora de uma vez. Isso é aceito: só o dono mexe nisso.

## A força e a troca

Cada troca dura `FADE_S = 120` segundos reais (2 horas do jogo, _a revisar_), centrada na fronteira entre dois segmentos: o tempo que sai vai de 1 a 0, e o que entra vai de 0 a 1. Na fronteira, os dois estão em 0,5. Como `min_seconds` ≥ 120, duas trocas nunca se encostam.

- **Na tela:** os dois tempos aparecem misturados pela força de cada um (ver "O desenho").
- **Na luta:** vale o tempo do segmento que contém o instante do começo, ou seja, o que passou da metade da força.

## A rota

`GET /v1/world-weather`, sem login, devolve o tempo do mundo de agora e os próximos, sem tradução:

```json
{
  "previous_weather_id": 2,
  "current": { "weather_id": 4, "elapsed_s": 312.4, "duration_s": 900 },
  "next": [
    { "weather_id": 2, "duration_s": 640 },
    { "weather_id": 1, "duration_s": 1100 },
    { "weather_id": 3, "duration_s": 480 }
  ]
}
```

O jogo nunca recebe uma hora do celular nem a manda. Ele recebe quanto do tempo de agora já passou e conta sozinho dali. O `previous_weather_id` serve para a primeira metade da troca, quando o tempo que saiu ainda aparece.

## O jogo

- **Autoload `WorldWeather`** (`res://core/autoload/world_weather.gd`), irmão do `WorldClock`. Ele chama a rota, guarda a resposta com o `Time.get_ticks_msec()` daquele momento e daí conta sozinho. Pede de novo quando a lista chega ao último segmento, ao entrar em Explorar e quando o app volta do segundo plano. Até a primeira resposta, o tempo é Limpo.
- `WorldWeather.world_blend() -> Array[{weather_id, strength}]`: os um ou dois tempos do mundo com força acima de 0 agora.
- `WorldWeather.shown_blend(biome_slug) -> Array[...]`: a mesma mistura traduzida pelo bioma e pela parte do dia (`WorldClock`), com as tabelas do `GameData`.
- **A troca de bioma:** quando o Domador passa para um hexágono cuja tradução é outra (da Planície para a Neve), o desenho mistura o antes e o depois em 3 segundos (_a revisar_), sem esperar a fronteira do mundo.
- **Forçar no F4:** um tempo e uma força, só na tela, até desligar.

## O desenho

> **Shader** é um programinha que roda na placa de vídeo para cada pixel do retângulo. Aqui ele calcula, pixel a pixel, se ali passa uma nuvem, uma gota ou um floco, sem criar um nó para cada gota.

Tudo é desenhado por um shader só (`ui/components/weather.gdshader`), num `ColorRect`, o `WeatherLayer`. Cada tempo é uma receita de ingredientes, cada um de 0 a 1, numa tabela do jogo, `WeatherLayer.PRESETS`. Ela não fica no catálogo porque é ajuste de visual, sem regra de jogo, como as `KEYFRAMES` da luz. O desenho de agora é a soma das receitas, cada uma multiplicada pela força do seu tempo:

| Ingrediente | Como aparece |
| --- | --- |
| `cloud_cover` | nuvens brancas translúcidas passando por cima, com a sombra delas no chão deslocada para baixo e para a direita |
| `cloud_dark` | as nuvens e a sombra mais cinzas, e o mapa um pouco menos saturado |
| `sun` | um tom quente e um pouco mais de saturação, sem nuvens |
| `rain` | riscos diagonais de 1 pixel da arte, e gotas que respingam no chão e em anéis na água |
| `lightning` | um clarão da tela inteira, de tempos em tempos (de 20 a 60 s, _a revisar_) |
| `snow` | flocos de 1 ou 2 pixels caindo devagar, balançando |
| `fog` | uma névoa de ruído, mais grossa longe do Domador e mais rala perto dele |
| `wind` | folhas e poeira cruzando a tela rápido, na direção do vento |
| `sand` | faixas de areia na direção do vento e um tom amarelado |

Receitas iniciais, _a revisar_: Nublado `cloud_cover` 0,6; Chuva `cloud_cover` 0,9, `cloud_dark` 0,5, `rain` 0,7; Tempestade `cloud_cover` 1, `cloud_dark` 0,9, `rain` 1, `lightning` 1; Ensolarado `sun` 1; Neve `cloud_cover` 0,8, `snow` 0,8; Neblina `fog` 0,8; Ventania `cloud_cover` 0,3, `wind` 1; Tempestade de areia `sand` 1, `wind` 0,6.

Como as receitas se somam, Nublado → Chuva não apaga as nuvens para depois acendê-las: elas só escurecem, e a chuva começa rala.

**As camadas em Explorar**, dentro do `MapArea`, de baixo para cima:

```
MapView (o mapa)
WeatherLayer      ← um shader, de baixo para cima: o tom do sol e da areia, as sombras das
                    nuvens, os respingos e a chuva, a neve, as folhas, a areia, as nuvens e a névoa
DayLightLayer     (a noite escurece tudo acima, inclusive a chuva)
flash             ← o clarão do relâmpago, um ColorRect que soma luz
BuildingNames e a UI
```

- O shader segue o pixel da arte como o `DayLightLayer` (`art_origin`, `art_scale`), para as nuvens e a névoa andarem em degraus de pixel em qualquer zoom.
- As nuvens e a sombra andam devagar com o vento, presas ao mapa e não à tela, para não parecerem coladas na câmera.
- Com todos os ingredientes em 0, o `WeatherLayer` fica `visible = false`.
- O shader só mistura por cima, sem ler a tela, porque o `DayLightLayer` lê a tela e precisa vir depois.
- O ruído usa um hash sem seno: o seno de números grandes perde precisão na placa de vídeo e desenha as nuvens em blocos.
- **Na Home:** as mesmas camadas por cima da ilha, traduzidas pela Planície. Na chegada do Hub o céu fica limpo (`clear_sky`, hub-start/07 RF-07a).
- **Na luta:** as mesmas camadas por cima do tabuleiro, antes do filtro da hora e da UI do tabuleiro, com os ingredientes pela metade e sem a névoa grossa (`fog` no máximo 0,3). A barra de HP, os chips e os números de dano ficam por cima, como na noite.

## A luta

- As rotas `POST /v1/me/board-battle/wild`, `/tamer` e `/island-tamer` calculam, no começo, o tempo que aparece no hexágono do Domador: `shownWeather(worldWeatherAt(agora), bioma, parte do dia)`. O resultado vai para o estado da luta (`weather_id`) e não muda até o fim.
- As outras lutas (Arena, Liga, Glória, Desafiar, teste, Testar técnica) guardam `weather_id = null`.
- A resposta da luta traz `weather`: `{ "id", "element_id", "bonus_percent" }` ou `null`.
- **O dano:** em `calculateDamage`, o fator `others` ganha `weatherMultiplier`: `1 + bonus_percent / 100` quando o Elemento da Técnica é o `element_id` do tempo, e 1 nos outros casos. Vale para qualquer lado.
- **Forçar:** o tempo forçado no F4 vai no corpo da luta (`debug_weather_id`), e o servidor só o aceita com a mesma chave de ambiente das rotas de teste (`ENABLE_TEST_BATTLE`).
- **O selo** fica no canto de cima à direita do tabuleiro, logo abaixo do cartão do inimigo: o ícone, o nome e o bônus na cor do Elemento ("Chuva · Água +5%"). Sem tempo ou com Limpo e Nublado, o selo some.

## Os ícones

Um ícone de pixel art por tempo, em `res://assets/weather/<slug>.png`, no tamanho e no acabamento do ícone da parte do dia da HUD de Explorar. Eles aparecem na HUD de Explorar (no lugar do "brilho", ao lado da parte do dia) e no selo da luta.
