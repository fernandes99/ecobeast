# 10. O Andando do Domador, a partir do Parado de cada peça

- **Status:** concluída (prévia aprovada e conferida no jogo pelo dono em 2026-12-08)
- **Depende de:** [07](07-pixellab-wardrobe.md)

## Contexto

Em 2026-12-08, o dono pediu: "Eu quero criar as animações de andar dos NPCs / Player. Para isso, utilize o mesmo sprite que temos no pixallab [...] Eu já tenho a animação de walking lá. Mas não deve ter nenhum outfit por lá. [...] tenta você criar os outfits adaptando do que ja temos de cada peça."

A primeira tentativa, que repintava o corpo do quadro por baixo da peça, ficou ruim ("ta muito ruim"). O dono estimou o caminho pelo PixelLab (42 gerações só para a Camiseta e a Calça), preferiu não gastar e pediu outra tentativa por script. Ela separa braços e pernas em cada quadro, e o dono aprovou ("Ficou muito bom, vamos seguir com o script em vez de gastar o pixellab"). Depois ele apontou a manga que descia até a mão e pediu: "Gostaria que fizesse a definição das mãos para evitar esses problemas futuros, eu posso ver como estão essas definições? Eu quero que faça algo escalavel para quando precisarmos colocar outros assets no futuro eu te mande apenas o sprite de parado."

O boné apareceu com o cabelo inteiro por cima, e o dono lembrou que já era um problema resolvido. A correção foi usar o corte `_short`. Por fim, ele pediu: "agora preciso que seja feito para todos os outros outfits", e depois "Sim, levar".

## Escopo

- O Andando (8 quadros, nas 5 linhas do jogo) do corpo de adulto e de toda peça de adulto que tem o Parado, incluindo os cortes de cabelo sob chapéu.
- O script `walk_from_idle.py`, que cria o Andando de uma peça nova só a partir do Parado dela.
- Os NPCs que passeiam devagar tocam o Andando.

## Fora do escopo

- A criança: o corpo de criança não tem o Andando e continua correndo.
- O jogador: ele anda a 130 px/s (`WalkRoute.WALK_SPEED`) e continua com o Correndo.
- As peças sem o Parado de adulto (Shorts, Saia, Botas, Botas de chuva, Sapato social, Capacete e Rabo de cavalo).

## Requisitos

- **RF-01:** O `walk_from_idle.py <zip>` lê do zip do corpo no PixelLab (o personagem `5db1cff1`) a animação Walking: 8 quadros de 44 por direção, postos no meio do de 48. Ele converte o corpo para as cinzas-chave com a mesma regra do Parado e grava o `walk.png` de cada corpo de `BODIES`. A cueca de cada quadro é só o maior pedaço dela (`clean_body`).
- **RF-02:** O mapa de partes (`anatomy`) marca cada pixel abaixo da cabeça, no Parado e em cada quadro:
  - as partes: tronco, quadril, braço, mão, perna e pé, com frente e trás;
  - o passo de cada pixel a partir do ombro ou do quadril, e o comprimento do membro;
  - a mão são os 2 últimos passos do braço (`HAND`), e a frente é o membro mais claro;
  - a cueca é sempre corpo e nunca braço;
  - o braço sai do corte abaixo do ombro que separa mais pedaços.

  O `--map <png>` grava a figura dos mapas com a legenda.
- **RF-03:** A peça é medida no mapa do Parado (`measure`): quanto do braço, da perna e do pé (de baixo) ela cobre, e o tronco, o quadril, a mão e as linhas do quadril. O tipo sai da medida (`kind_of`), sem lista de peças:

  | Tipo | Quando | No Andando |
  | --- | --- | --- |
  | Vestido | cobre o tronco e a perna | o desenho do Parado preso ao corpo, sem cobrir o braço que passa na frente; o tronco a mais e a perna acima da barra no pano |
  | De cima | cobre o tronco | o desenho do Parado no tronco e nas linhas medidas do quadril; a manga na medida do braço |
  | De baixo | cobre o quadril | o quadril e a perna na medida, com a barra um tom mais escuro |
  | Calçado | cobre o pé | o pé e a parte de baixo da perna na medida |
  | De cabeça | não chega ao corpo | segue a cabeça de cada quadro, como o rosto, o cabelo e o chapéu |

  O pano dos membros usa os tons da peça, um degrau por cinza a partir do mais usado (`cloth_tones`), e ganha o contorno do corpo em volta.
- **RF-04:** Cada `idle<sufixo>.png` de adulto em `parts/` ganha o `walk<sufixo>.png`, inclusive o `_short` e o `_short_straw_hat` dos cabelos. Com slugs (`walk_from_idle.py <zip> <slug> ...`), só essas peças são gravadas, e o corpo não.
- **RF-05:** O `TamerSprite` monta a animação `walk` quando a pasta tem o `walk<sufixo>.png`, em 0,8 s por ciclo (`WALK_SECONDS`). O `play_walk` toca o Andando só se o corpo e todas as peças vestidas o têm (`can_walk`); senão, toca o Correndo. Trocar a aparência no meio do Andando para uma que não o tem passa para o Correndo.
- **RF-06:** O Domador que passeia pelo hexágono (`_play_moving`) e o NPC pessoa que anda mais devagar que o jogador (`NpcSprite.play_walk`, com `walk_speed` abaixo de `WalkRoute.WALK_SPEED`) tocam o Andando. O seguidor da história, na velocidade do jogador, continua correndo.

## Critérios de aceite

- [x] No mapa, os NPCs pessoas de adulto passeiam andando, com as peças acompanhando o passo, nas 8 direções.
- [x] O cabelo sob o Boné, o Chapéu de palha e o Capuz fica como no Parado.

## Desenho técnico

- `client/assets/tamer/walk_from_idle.py` (novo, usa as funções do `from_pixellab.py`).
- `client/assets/tamer/bodies/<corpo>/walk.png` e `client/assets/tamer/parts/<slug>/walk*.png`.
- `client/ui/components/tamer_sprite.gd` (`WALK`, `WALK_SECONDS`, `play_walk`, `can_walk`) e `client/ui/components/npc_sprite.gd`.

## Verificação

- As 36 folhas das peças e do corpo masculino são iguais, pixel a pixel, às da prévia aprovada. O corpo feminino é o mesmo do masculino.
- Uma cena temporária montou 4 visuais (Boné e Curto, Vestido e Chanel, Capuz, e uma criança) e fotografou os 8 quadros nas 5 direções. Os 3 de adulto tocam o `walk`, e a criança cai no `run`.

## Tarefas

- [x] O mapa de partes com as mãos e a figura dele.
- [x] A medida do Parado e o tipo de cada peça.
- [x] O `walk_from_idle.py` e as folhas gravadas.
- [x] O `TamerSprite` e o `NpcSprite` tocando o Andando.
- [x] O dono conferir no jogo.

## Notas

- Numa janela de escala quebrada, o Godot puxa a última linha do quadro de cima da folha (a sola que o `fitted` põe na linha 47). Já acontecia no Parado e no Correndo.
- O vestido, de lado, mostra o braço de trás como uma faixa de pele nas costas, porque ele é sem manga.
