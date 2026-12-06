# 08. O foco nos iniciais

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [06-starter-island](06-starter-island.md)

## Contexto

Em 2026-11-29, depois da fase 7, o dono pediu: "Na hora da escolha do ecobeast, gostaria que tivesse um foco para os 3 ecobeasts ali em cima, talvez alguma seta em cada um ou um foco de luz". Ele pediu 3 exemplos com a pasta `UI` do Sunnyside World: o "!" (`expression_alerted`), as setas e um livre. Claude montou os três sobre a ilha (`mockups/starter-focus-options.png`): o "!", a seta para baixo e o foco de luz (o resto da ilha escurecido e um anel de luz no chão de cada um). O dono escolheu: "Deixe com a 2, eu quero testar aqui no jogo, mas vou querer testar os outros já deixa facil ai".

## Escopo

- `client/screens/hub/` (`hub_island.gd`, `hub_screen.gd` e um `starter_spot.gdshader` novo).
- `client/ui/theme/palette.gd` (as cores do anel e dos brilhos).
- `client/assets/ui/hub/` (o `starter_arrow.png` e o `alert.png`, cópias do pacote, e o `CREDITOS.md`).

## Requisitos

- **RF-01:** Na escolha da chegada, os iniciais ganham o foco de luz: a ilha escurece de leve (a interface não), menos um círculo de luz em pixels em cada inicial (44 pixels da arte) e um maior no Domador (60), que seguem a câmera e o Domador quando ele anda.
- **RF-02:** Cada inicial tem um anel dourado pulsando no chão, atrás dele, com alguns brilhos, e a seta para baixo do pacote 3 pixels da arte acima da cabeça, balançando devagar em passos de 1 pixel.
- **RF-03:** Ao escolher, o foco do escolhido sai com ele, os dos outros somem no brilho deles, e o escurecido some aos poucos.
- **RF-04:** A arte do pacote é copiada sem mudar os pixels e desenhada na escala do mapa, sem filtro. O "!" (`assets/ui/hub/alert.png`) fica guardado para usar em outros lugares.

## Decisões

O dono testou os três exemplos no jogo (a seta, o "!" e o foco de luz, trocados pelo F7), pediu os círculos maiores, o do Domador ainda maior, e a seta também no foco de luz, e decidiu: "Vamos manter com o foco e as setas. Pode manter o asset de "!", talvez seja útil em outros lugares. E pode remover as outras duas opções". A troca pelo F7 e as opções só da seta e só do "!" saíram.

## Fora do escopo

- O foco em outras telas.

## Critérios de aceite

- [x] Na escolha, a ilha escurece em volta dos 3 iniciais e do Domador, e as setas balançam em cima dos iniciais.
- [x] Ao escolher, os focos somem.
- [x] O jogo sem janela abre sem erro de script.

## Verificação

```bash
godot --headless -d --path client --quit-after 240
```

Depois, no jogo, com uma conta nova: ver o foco de luz e as setas, andar e escolher.

## Tarefas

- [x] Copiar a arte com os créditos.
- [x] O foco de luz com as setas.
- [x] Atualizar o `client/CLAUDE.md` e o README da iniciativa.
- [x] A verificação.
