# 03. O que cai do céu

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [02](02-sky-layers.md)

## Contexto

Com o céu desenhado (fase 02), faltam a chuva com as gotas, a tempestade com o relâmpago, a neve, as folhas da ventania e a tempestade de areia. Tudo entra no mesmo shader, sem nós de partícula: cada gota e cada floco é calculado pixel a pixel no grid da arte, e por isso o desenho é o mesmo em qualquer zoom e no tabuleiro.

## Escopo

- Os ingredientes `rain`, `snow`, `wind`, `sand` e `lightning` no `WeatherLayer`.
- O clarão do relâmpago, um `ColorRect` que soma luz (`flash`), depois do `DayLightLayer`.

## Fora do escopo

- Poças, neve acumulada e sons.

## Requisitos

- **RF-01:** A chuva são riscos de 1 pixel da arte, em três camadas de velocidade, inclinados pelo vento, com respingos em cruz no chão.
- **RF-02:** A neve são flocos de 1 e 2 pixels caindo devagar e balançando.
- **RF-03:** A ventania leva folhas de 2 pixels, em dois tons, cruzando rápido na direção do vento.
- **RF-04:** A tempestade de areia pinta um tom de areia e riscos curtos de 1 pixel de altura voando com o vento.
- **RF-05:** O relâmpago cai de 20 a 60 s (mais rápido com a tempestade mais forte), só com `lightning` acima de 0,4, num clarão de duas batidas. Ele vem depois do `DayLightLayer` e clareia a noite.
- **RF-06:** A densidade de cada um segue o ingrediente, e a chuva começa rala quando o Nublado vira Chuva.

## Critérios de aceite

- [ ] Chuva, Tempestade, Neve, Ventania e Tempestade de areia aparecem em Explorar e na Home, forçados no F4.
- [ ] A chuva não esconde o caminho no celular.
- [ ] O relâmpago clareia a tela à noite.

## Desenho técnico

- Jogo: `rain_at`, `splash_at`, `snow_at`, `leaf_at` e `sand_at` em `ui/components/weather.gdshader`; o `_lightning` e o `flash` em `ui/components/weather_layer.gd`. Quem usa a camada põe o `flash` logo depois do `DayLightLayer`.
