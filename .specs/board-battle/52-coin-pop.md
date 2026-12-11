# 52. A moedinha do último Ecobeast

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [48-victory-screen](48-victory-screen.md)

## Contexto

Quando o último Ecobeast inimigo cai, o `BoardView.vanish` some com ele e, se a luta deu moedas, solta uma moeda que sobe girando (`_pop_coin`). Hoje ela usa a moeda antiga em vetor (`res://ui/icons/coin.svg`), de 40 px, e não toca som.

Em 2026-12-11, o dono pediu para melhorar o ícone e ter um som de moeda nesse momento. O Hub, a Loja e o Perfil já usam a moeda em pixel art (`res://assets/ui/hud_icons/coin_pixel.png`).

## Requisitos

- **RF-01, o ícone:** a moeda que sobe vira a `coin_pixel.png`, a prévia C escolhida pelo dono em 2026-12-11 (as outras eram a de hoje e a de pixel com 48 e o mesmo movimento):
  - 56 de altura, nascendo em 60% do tamanho e crescendo num pulinho até 115% e voltando a 100%;
  - sobe 84 com a saída rápida e a chegada suave, em 2 giros, e some na segunda metade, em 1,1 s;
  - três brilhos em estrela de 4 pontas, em volta dela, que acendem e apagam no meio da subida.
  A arte da moeda é desenhada grande e reduzida, sem grade de pixels exata: ela usa o filtro linear.
- **RF-02, o som:** quando a moeda aparece, toca `res://assets/sounds/victory/coin_pop.wav`, o "tilintar" escolhido pelo dono (o 2 de 3): quatro notas subindo rápido (mi, sol sustenido, si e mi agudo), no mesmo chip dos sons da vitória, gerado pelo `make_victory_sounds.py`, no canal de efeitos dos outros sons da luta.
- **RF-03:** nada mais muda: a moeda só aparece quando a luta deu moedas, e a contagem da tela de vitória continua com o `coin_tick` e o `coin_total`.

## Fora do escopo

- A moeda em vetor das outras telas (o `TamerLevelOverlay` ainda usa a `coin.svg`).

## Desenho técnico

- `res://assets/sounds/victory/make_victory_sounds.py`: o `coin_pop.wav`; os outros 4 arquivos saem iguais.
- `res://screens/board_battle/board_view.gd`: o `COIN_PATH`, o tamanho e o som no `_pop_coin`.

## Verificação

- Uma prévia da moeda subindo (quadros renderizados) e o `coin_pop.wav` mandados ao dono antes de aplicar.
- `godot --headless -d --path client --quit-after 60` sem erros nem avisos de script.
- No editor (F5), vencer a luta de teste do Hub e conferir a moeda e o som.

## Tarefas

- [x] A prévia e o som, mandados ao dono; aplicar só depois do ok.
- [x] A moeda e o som na luta.
- [x] Rodar a verificação, dizer o que ficou para o dono e mudar o status aqui e no README.

O que foi conferido em 2026-12-11: o `coin_pop.wav` gerado é o mesmo da prévia, e os outros 4 sons saíram iguais; a tela da luta compila, e o `_pop_coin` rodou numa cena temporária sem erro, com o pulinho voltando aos poucos a 100% (`_coin_pop`), e não de uma vez, como a revisão apontou. Falta o dono ver e ouvir no jogo.
