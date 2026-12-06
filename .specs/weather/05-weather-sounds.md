# 05. Os sons do tempo

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [03-falling-weather](03-falling-weather.md) (o relâmpago) e [04-battle-weather](04-battle-weather.md) (o tempo na luta)

## Contexto

Em 2026-12-06, o dono pediu os sons do clima. Ele ouviu três versões de prévia da chuva, da tempestade e da ventania: uma realista, uma de chip 8-bit ("ficou péssimo") e uma abafada e relaxante. Escolheu a primeira, a realista: "segue com as 3 primeiras versões que me mandou".

Até aqui, o tempo só aparecia na tela e não tinha som. Os sons do tempo estavam fora do escopo do [README](README.md).

## Escopo

- Um som de fundo, em loop, para cada tempo que tem som, saído da mesma conta que o desenho.
- O trovão, tocado logo depois do clarão do relâmpago.
- Um canal de áudio próprio, o `Ambience`, regulado pelo controle Sons do Ajustes.

## Fora do escopo

- Abafar a música na Neblina e na Tempestade.
- A chuva no telhado dentro das salas.
- Os grilos à noite e outros sons da parte do dia.

## Requisitos

- **RF-01 (os sons):** o `art-source/sounds/weather.py` gera por síntese, sem gravação de terceiros, os loops de 20 s em `client/assets/sounds/weather/<slug>.ogg`, cujo fim emenda no começo. São eles:
  - `cloudy`: uma brisa leve e grave;
  - `sunny`: cigarras baixinhas;
  - `rain`: a chuva da prévia, com o chiado, o grave e as gotas;
  - `storm`: a chuva forte com vento, sem o trovão;
  - `snow`: um vento abafado;
  - `fog`: um zumbido grave e distante;
  - `gale`: as rajadas com o assobio da prévia;
  - `sandstorm`: as rajadas com o chiado de grãos.

  O Limpo fica em silêncio. Os trovões `thunder_close.ogg` e `thunder_far.ogg` tocam uma vez cada vez que são chamados. Rodar o script de novo dá os mesmos sons.
- **RF-02 (a mistura):** o `WeatherSound` é filho do `WeatherLayer`. Ele toca cada som com a força do tempo dele na mesma mistura do desenho (`WorldWeather.shown_blend` pelo bioma, ou o tempo preso da luta) e vezes o `strength_scale`. Por isso, na luta, tudo toca pela metade. O volume anda até a meta em cerca de 2 s, o que suaviza a troca de bioma, e cada tempo tem um volume próprio em `LEVELS` (_a revisar_).
- **RF-03 (onde toca):** o som só toca enquanto a tela da camada aparece (`is_visible_in_tree` do pai): em Explorar, na ilha da Home e no tabuleiro da luta. Ao abrir outra tela por cima, ele some aos poucos. Na chegada do Hub, com o céu limpo, fica em silêncio. Um som com volume 0 para de tocar.
- **RF-04 (o trovão):** cada clarão do relâmpago toca um trovão depois de 0,3 a 2 s, sorteados. Até 1 s, é o trovão perto; depois, o longe. O volume segue a força do clarão, e o trovão não toca com a tela escondida.
- **RF-05 (o canal):** o `default_bus_layout.tres` ganha o canal `Ambience` (−6 dB, _a revisar_). O controle Sons do Ajustes regula o `Ambience` junto com o `Sfx` e o `Voices`.

## Critérios de aceite

- [x] O `weather.py` gera os 8 loops e os 2 trovões.
- [x] O jogo abre sem erro de script, e uma cena temporária confere a mistura (o volume segue a força, some com a tela escondida e para no 0) e o trovão.
- [ ] O dono confere no jogo, forçando cada tempo pelo F4.

## Arquivos

- `art-source/sounds/weather.py` (novo): a síntese dos sons do tempo.
- `client/assets/sounds/weather/*.ogg` e os `.import` (novos, os loops com `loop=true`).
- `client/ui/components/weather_sound.gd` (novo): a mistura e o trovão.
- `client/ui/components/weather_layer.gd`: o `WeatherSound` filho, alimentado no `_process`, e o trovão no relâmpago.
- `client/default_bus_layout.tres`: o canal `Ambience`.
- `client/core/settings/audio_settings.gd`: o Sons regula também o `Ambience`.
