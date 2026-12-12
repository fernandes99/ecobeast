# 54. As marcas no chão com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [35-ground-mark-effects](35-ground-mark-effects.md) e [53-status-vfx](53-status-vfx.md)

## Contexto

Desde a [35](35-ground-mark-effects.md), o `GroundEffects` desenha à mão, com polígonos, o efeito de cada marca no chão. Em 2026-12-12, depois dos estados ([53](53-status-vfx.md)), o dono pediu para trocar também os efeitos das marcas pelos do pacote PVFX Foundry 1.3 (CC0, em `art-source/pvfx/`). Ele escolheu um efeito para cada marca, pediu a Maré Elétrica com o nome de Eletrificado e acertou os tamanhos olhando as prévias.

## Requisitos

- **RF-01:** cada marca mostra, em loop e no centro do hexágono, o efeito escolhido pelo dono:

  | Marca | Efeito do pacote | Edição |
  |---|---|---|
  | Chão em chamas (`fire`) | `fire/ground-flames` | — |
  | Penas no ar (`feathers`) | `wind/updraft` | — |
  | Redemoinho (`whirlwind`) | `wind/whirlwind` | — |
  | Espinheiro (`thorns`) | `nature/thorn-wall` | só os quadros com o espinho de pé (9 a 15), indo e voltando, a 110 ms, e reduzido a 45% |
  | Eletrificado (`electric_tide`) | `lightning/storm-field` | reduzido a 65% |
  | Lamaçal (`mud`) | `nature/mud-splash` | só a poça no chão (quadros 11 a 17), indo e voltando, a 120 ms |
  | Geada (`frost`) | `status/frozen-chill` | sem os cristais do chão, ficam os flocos e o gelo caindo |
  | Poça Tóxica (`toxic_pool`) | `nature/poison-cloud` | — |
  | Areia Movediça (`quicksand`) | `nature/quicksand` | reduzido a 60% |
  | Jardim (`garden`) | `ambient/magic-motes`, variante `venom` | — |
  | Poça d'Água (`puddle`) | `movement/water-surface-ripples` | — |

  A redução pega, em cada bloco, a cor que mais aparece, sem misturar cores: o pixel continua do tamanho do pixel do Ecobeast.
- **RF-02:** a marca `electric_tide` passa a se chamar **Eletrificado** no catálogo. O `slug` e a Técnica Maré Elétrica não mudam.
- **RF-03:** o resto da [35](35-ground-mark-effects.md) continua valendo. A cor do hexágono fica por baixo, o efeito fica por cima dela e por baixo dos Ecobeasts, e cada hexágono começa a animação num ponto sorteado pela coordenada. O Melado (`honey`), que o dono não pôs na lista, continua com o desenho à mão. Uma marca nova sem efeito fica só com a cor.
- **RF-04:** os efeitos dos hexágonos de trás são desenhados antes dos da frente, para um efeito alto da frente cobrir o de trás.

## Fora do escopo

- Os efeitos das Técnicas e o Melado.
- Mudar alguma regra das marcas.

## Desenho técnico

- `art-source/pvfx/exportar_marcas.py` corta cada efeito (tier `lit`, layout `grid`) numa tira horizontal em `res://assets/effects/ground/<slug>.png`, já na ordem em que toca, com as idas e voltas. Ele também faz as edições do RF-01: os quadros, a redução e os cristais da Geada (some cada mancha que encosta na linha 26 do quadro). No fim, mostra a tabela de tamanho, pivô e tempo de cada marca, que vai no `GroundEffects.FX`.
- `res://screens/board_battle/ground_effects.gd`: um `draw_texture_rect_region` da tira por hexágono, com o pivô do efeito no centro do hexágono e filtro `NEAREST`. Saem os desenhos à mão das 11 marcas, e fica o do Melado. Os hexágonos são desenhados em ordem de altura na tela.
- `res://ui/theme/palette.gd`: saem as cores `GROUND_*` que eram usadas só nos desenhos antigos.
- A migração `server/prisma/migrations/20270417000000_electrified_mark/`, com SQL à mão e `migrate deploy`, troca o nome da marca 5.

## Verificação

- Prévia mandada ao dono antes de aplicar (`art-source/pvfx/previa-marcas.html`, fora do git). Ele pediu o Espinheiro em 45%, o Eletrificado em 65%, a Areia Movediça em 60% e o Lamaçal no tamanho original.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada, as 12 marcas num tabuleiro, num print com janela.
- No editor, numa luta de teste (F5), ligar cada marca pelo F3.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] O exportador e as 11 tiras.
- [x] O `GroundEffects` com as tiras.
- [x] O nome Eletrificado no catálogo.
- [ ] O dono conferir no jogo.
