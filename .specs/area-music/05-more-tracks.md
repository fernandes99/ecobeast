# 05. Mais 15 músicas

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [04](04-new-tracks.md)

## Contexto

Em 2026-11-28, o dono pediu: "Coloque mais opções de áudios, pode colocar uns 15, e que sejam bem retrô e diferentes entre si, 2 deles eu quero que sejam bem calmos".

## Requisitos

- **RF-01:** O `compose.py` escreve 15 músicas novas, originais, no mesmo chip (os dois pulsos, o triângulo e o ruído), sem loop, de 60 a 90 s, terminando numa cadência.
- **RF-02:** Cada uma tem a sua tonalidade ou modo, o seu andamento e o seu jeito de tocar, para nenhuma parecer outra. Para isso, o gerador ganha o compasso de 12 semicolcheias (3/4 e 6/8, `Song.meter`), o balanço (`swing`), a melodia na triangular (`melody_wave`), o arpejo que sobe e desce, o acorde sustentado e o da valsa (`arp_style`), o baixo só na fundamental, na fundamental e na quinta ou numa nota longa (`bass_style`), o eco (`echo`) e o pico próprio (`peak`).
- **RF-03:** A Brisa e o Lago são as bem calmas: lentas (66 e 60 batidas por minuto), sem percussão, com notas longas, eco e o volume mais baixo (pico de 50% e 45%, contra 89% das outras).
- **RF-04:** As 14 músicas de antes não mudam (o mesmo md5).
- **RF-05:** A migration `more_music` põe as 15 em `music_tracks` (ids 8 a 22), e o `music_tracks.json` da carga inicial as repete.

## As músicas

| Id | Slug | Nome | Jeito |
| --- | --- | --- | --- |
| 8 | `breeze` | Brisa (calma) | Sol maior, 66 bpm, a melodia na triangular, acordes sustentados, um bordão e eco |
| 9 | `still_lake` | Lago (calma) | Fá maior, 60 bpm, notas soltas e finas, arpejo em semínimas, bordão e eco longo |
| 10 | `market` | Feira | Dó maior, 120 bpm, com balanço, o baixo na fundamental e na quinta |
| 11 | `harbor` | Porto | Ré menor, uma cantiga de marujo em 6/8 |
| 12 | `forest` | Bosque | Mi dórico, 92 bpm, misteriosa, o arpejo subindo e descendo |
| 13 | `cave` | Caverna | Lá menor grave, 72 bpm, acordes sustentados e eco longo |
| 14 | `dunes` | Dunas | Mi frígio maior, 100 bpm, o tempero do deserto |
| 15 | `snowfall` | Neve | Fá lídio, 88 bpm, uma caixinha de música aguda |
| 16 | `festival` | Festa | Sol maior, uma polca rápida a 152 bpm |
| 17 | `night_waltz` | Valsa da noite | Si menor, valsa em 3/4, o acorde nos tempos 2 e 3 |
| 18 | `ruins` | Ruínas | Ré menor, antiga, sobre um bordão grave |
| 19 | `road` | Estrada | Si bemol maior, uma marcha de aventura |
| 20 | `volcano` | Vulcão | Dó menor, 152 bpm, tensa, o baixo grave insistente |
| 21 | `swamp` | Pântano | Mi menor, 96 bpm, sinistra e cromática, com eco curto |
| 22 | `tropical` | Ilha tropical | Fá maior, 108 bpm, sincopada |

## Critérios de aceite

- [x] `python client/assets/music/compose.py` escreve as 15, e o Godot as importa sem loop.
- [x] As 14 de antes saem com o mesmo md5.
- [ ] Depois do "Aplicar", o F2 lista as 22 músicas na seção Músicas.
- [ ] O dono ouve e aprova cada uma.

## Verificação

Em 2026-11-28, o `compose.py` escreveu as 15, de 65,5 s (Porto) a 83,0 s (Brisa), sem estalo no fim. As 14 de antes saíram com o mesmo md5, o `--import` do Godot gerou os `.import` com `loop=false`, e o `catalog-tables.spec.ts` confere as 22 músicas e os arquivos.

## Notas da implementação

- `python client/assets/music/compose.py breeze cave` escreve só as músicas pedidas; sem nomes, todas (cerca de 2 minutos).
- Os acordes novos: lá bemol maior, fá menor, fá sustenido maior, si diminuto e os de sétima de si, dó, ré e sol.
- As melodias são escritas por `notes("E5:4 G5:4")`, a nota e as semicolcheias.

## Tarefas

- [x] O gerador com os recursos novos, sem mudar as de antes.
- [x] As 15 partituras e o `.import` de cada uma.
- [x] A migration, a carga inicial e o teste do catálogo.
