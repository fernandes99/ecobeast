# 06. O Limpo mais comum

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [01-world-weather](01-world-weather.md) (os tempos e a escada no catálogo)

## Contexto

Em 2026-12-06, o dono reviu as chances do tempo. Com o conteúdo da [01](01-world-weather.md), o Nublado (30%) passava mais tempo no ar que o Limpo (28%), a Chuva tinha 17%, e o Ensolarado, a Neblina, a Ventania e a Tempestade ficavam entre 4% e 10%. Ele pediu: "o limpo vai ser o mais comum, mas a ideia é que seja mais comum ter o tempo limpo, e vira e mexe vai ter mudanças de clima. Pode deixar também o ensolarado, neblina, ventania e tempestade com mais chances, mais equilibrado com a chuva e nublado".

A primeira versão alongava o Limpo para 12 a 35 minutos (49% do tempo). O dono pediu "diminui um pouco, uns 40%", e depois "Mantenha a duração de 5 a 20". Por isso, as durações voltam aos 5 a 20 minutos da decisão do [README](README.md), e o Limpo chega aos 40% só pela escada.

## Escopo

- As durações de `weathers` e as linhas de `weather_transitions`, em migrations de dados.
- O conteúdo do [architecture.md](architecture.md).

## Fora do escopo

- A conta do tempo, a troca de 2 minutos e a tradução pelo bioma e pela noite, que não mudam.
- A Neve e a Tempestade de areia, que só aparecem pela tradução.

## Requisitos

- **RF-01 (as durações):** os 7 tempos do mundo duram de 5 a 20 minutos (300–1200 s) em `weathers`. A Tempestade, a Neblina e a Ventania, que iam até 15 minutos, passam a ir até 20, como os outros.

- **RF-02 (a escada):** `weather_transitions` passa a ter, _a revisar_:

  ```
  Limpo      → Ensolarado 27 · Neblina 26 · Ventania 26 · Nublado 21
  Nublado    → Limpo 50 · Chuva 46 · Neblina 2 · Ventania 2
  Ensolarado → Limpo 100
  Chuva      → Tempestade 55 · Nublado 45
  Tempestade → Nublado 70 · Chuva 30
  Neblina    → Limpo 95 · Nublado 5
  Ventania   → Limpo 95 · Nublado 5
  ```

  O Limpo é o centro: o Ensolarado, a Neblina e a Ventania são passagens curtas que quase sempre voltam para ele, e o Nublado leva à Chuva ou volta. As passagens Nublado ↔ Neblina e Nublado ↔ Ventania ficam com peso pequeno, porque são linhas da carga inicial (o `seed.e2e-spec.ts` confere que elas existem). Como um tempo nunca vem depois dele mesmo, o Limpo fica abaixo de 50% com qualquer peso. A Chuva continua vindo só do Nublado (ou de volta da Tempestade), e a Tempestade só da Chuva. A linha nova é Tempestade → Nublado: a tempestade pode abrir direto em nuvens.

- **RF-03 (o resultado):** no longo prazo, pela conta da cadeia com a duração média de cada tempo:

  | Tempo | Antes | Agora |
  | --- | --- | --- |
  | Limpo | 28,1% | **38,2%** |
  | Nublado | 29,6% | **16,7%** |
  | Ensolarado | 9,8% | **10,3%** |
  | Neblina | 5,8% | **10,3%** |
  | Ventania | 5,7% | **10,3%** |
  | Chuva | 16,9% | **9,2%** |
  | Tempestade | 4,1% | **5,1%** |

  Uma troca acontece a cada 12,5 minutos em média, como antes. No Deserto, a Chuva aparece como Nublado e a Tempestade e a Ventania como Tempestade de areia (15,4%). Na Neve, a Chuva e a Tempestade aparecem como Neve (14,3%).

## Critérios de aceite

- [x] `GET /v1/catalog` traz as durações e os pesos dos RF-01 e RF-02.
- [x] `GET /v1/world-weather` responde 200 com o catálogo novo.
- [ ] No jogo, o Limpo aparece mais que os outros, com trocas de vez em quando.

## Desenho técnico

**Criar:** as migrations de dados, aplicadas com `npx prisma migrate deploy`, na ordem em que o dono pediu:

- `20270315000000_weather_balance`: a primeira versão, com o Limpo longo;
- `20270315000001_weather_clear_shorter`: o Limpo de 10 a 23 minutos;
- `20270315000002_weather_five_to_twenty`: as durações do RF-01 e a escada sem as passagens Nublado ↔ Neblina e Nublado ↔ Ventania;
- `20270315000003_weather_seed_neighbors`: o estado final, que devolve essas passagens com peso pequeno.

**Alterar:** o conteúdo de `weathers` e de `weather_transitions` no [architecture.md](architecture.md).

## Verificação

```bash
cd server && npx prisma migrate deploy
curl -s localhost:3100/v1/world-weather
```
