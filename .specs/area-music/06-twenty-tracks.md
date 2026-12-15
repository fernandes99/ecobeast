# 06. Mais 20 músicas

- **Status:** concluída (falta o dono ouvir e aprovar)
- **Depende de:** [05](05-more-tracks.md)

## Contexto

Em 2026-12-15, o dono pediu: "adicione mais umas 20 novas musicas todas diferentes para eu escolher no catalogo de musicas no f2".

## Requisitos

- **RF-01:** O `compose.py` escreve 20 músicas novas, originais, no mesmo chip (os dois pulsos, o triângulo e o ruído), sem loop, de 60 a 90 s, terminando numa cadência.
- **RF-02:** Cada uma tem a sua tonalidade ou modo, o seu andamento e o seu jeito, diferente das outras 20 e das 22 de antes. Para isso, o gerador ganha o vibrato na melodia (`vibrato`, em semitons), a melodia dobrada no segundo pulso (`double`, quantos semitons abaixo), o arpejo de Alberti (`alberti`, 1-5-3-5) e o acorde nos contratempos (`offbeat`, o "um-pá"), o baixo que anda pelas notas do acorde (`bass_style = "walk"`) e o tambor (`t`) e o chimbal aberto (`o`) na percussão.
- **RF-03:** As 29 músicas de antes não mudam (o mesmo md5): os recursos novos ficam desligados por padrão.
- **RF-04:** A migration `twenty_more_music` põe as 20 em `music_tracks` (ids 23 a 42), e o `music_tracks.json` da carga inicial as repete.
- **RF-05:** No F2, tocar uma música para ouvir cala o jogo: o `Music.hold` pausa a música do jogo (as duas faixas, também a que começar durante a prévia) e silencia os barramentos Voices, Sfx e Ambience, devolvendo cada um como estava ao parar; tocar uma faz parar a de outra lista (o grupo `track_previews`). Pedido do dono em 2026-12-15: "ta dificil de escutar as musicas, mais por conta do som do jogo".

## As músicas

| Id | Slug | Nome | Jeito |
| --- | --- | --- | --- |
| 23 | `dawn` | Amanhecer (calma) | Mi maior, 72 bpm, a melodia na triangular, o arpejo de Alberti lento, bordão e eco |
| 24 | `rain` | Chuva | Lá menor, 88 bpm, o arpejo agudo e rápido como gotas, o chimbal solto e eco |
| 25 | `meadow` | Campina | Ré maior, uma giga em 6/8 a 112 bpm |
| 26 | `castle` | Castelo | Mi bemol maior, 100 bpm, nobre, a melodia dobrada na oitava como metais |
| 27 | `lullaby` | Cantiga de ninar (calma) | Si bemol maior, 3/4 a 72 bpm, a melodia na triangular, sem percussão |
| 28 | `mine` | Mina | Fá sustenido menor, 112 bpm, o tambor das picaretas, o baixo andando |
| 29 | `sky` | Céu | Lá lídio, 104 bpm, aguda e aberta, o arpejo brilhando lá em cima |
| 30 | `deep_sea` | Fundo do mar | Dó sustenido menor, 64 bpm, grave, a triangular com vibrato e eco longo |
| 31 | `chase` | Perseguição | Fá menor, 176 bpm, o baixo batendo em semicolcheias |
| 32 | `campfire` | Fogueira | Sol maior, 84 bpm, com balanço, o arpejo de violão |
| 33 | `temple` | Templo | Lá menor pentatônico, 76 bpm, o tambor e o bordão, com vibrato |
| 34 | `carnival` | Parque | Dó maior, 138 bpm, cromática, o "um-pá" nos contratempos |
| 35 | `haunted` | Mansão assombrada | Sol menor, 3/4 a 108 bpm, cromática e com vibrato |
| 36 | `sunset` | Pôr do sol | Ré bemol maior, 80 bpm, com balanço, o baixo andando |
| 37 | `journey` | Jornada | Lá maior, 132 bpm, heroica, galope e a melodia dobrada |
| 38 | `jungle` | Selva | Sol menor, 112 bpm, os tambores na frente |
| 39 | `river` | Rio | Dó maior, 100 bpm, o arpejo de Alberti correndo em semicolcheias |
| 40 | `workshop` | Oficina | Ré menor, 126 bpm, a melodia em engrenagem, o chimbal como relógio |
| 41 | `starry_night` | Noite estrelada | Lá bemol maior, 76 bpm, sem percussão, o arpejo cintilando e vibrato |
| 42 | `bounce` | Brincadeira | Si maior, 144 bpm, saltitante, as notas soltas e o chimbal aberto |

## Critérios de aceite

- [x] `python client/assets/music/compose.py` escreve as 20, e o Godot as importa sem loop.
- [x] As 29 de antes saem com o mesmo md5.
- [ ] Depois do "Aplicar", o F2 lista as 42 músicas na seção Músicas.
- [x] Ouvir uma música no F2 pausa a do jogo e cala os sons, e parar devolve tudo como estava.
- [ ] O dono ouve e aprova cada uma.

## Verificação

Em 2026-12-15, o `compose.py` escreveu as 20, de 65,8 s (Oficina) a 86,5 s (Fundo do mar), com o fim em silêncio e o pico como o das outras (50% a 70% nas duas calmas, no Fundo do mar e na Noite estrelada). As 29 de antes saíram com o mesmo md5, o `--import` do Godot gerou os `.import` com `loop=false`, o `catalog-tables.spec.ts` confere as 42 músicas e os arquivos, e, com a migration aplicada, o `GET /v1/catalog` manda as 42.

## Tarefas

- [x] O gerador com os recursos novos, sem mudar as de antes.
- [x] As 20 partituras e o `.import` de cada uma.
- [x] A migration, a carga inicial e o teste do catálogo.
