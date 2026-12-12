# 53. Os estados com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [23-battle-effect-states](23-battle-effect-states.md)

## Contexto

Desde a [23](23-battle-effect-states.md), o `CreatureAura` desenha à mão, com polígonos, o efeito de cada estado no corpo do Ecobeast. Em 2026-12-12, o dono pediu para trocar esses desenhos pelos efeitos do pacote PVFX Foundry 1.3 (CC0, em `art-source/pvfx/`), começando pelos estados, e escolheu um efeito para cada um depois de ver as prévias.

## Requisitos

- **RF-01:** cada estado mostra no Ecobeast o efeito escolhido pelo dono, em loop, enquanto dura:

  | Estado | Efeito do pacote | Onde fica |
  |---|---|---|
  | Queimado | `telegraphs/enrage-flare` | nos pés |
  | Envenenado | `status/poisoned` | nos pés |
  | Paralisado | `status/electrified`, recolorido para amarelo | nos pés |
  | Adormecido | `status/sleep` | ao lado da cabeça, subindo |
  | Congelado | `status/frozen-chill` | nos pés |
  | Confuso | `status/confused` | em cima da cabeça |
  | Amedrontado | `shadow/doom-mark` | acima da cabeça |
  | Preso | `nature/vine-snare`, editado (RF-02) | nos pés |
  | Atordoado | `status/stun-stars` | em cima da cabeça |
  | Encharcado | `status/soaked` | nos pés |
  | Revigorado | `ambient/magic-motes`, variante `venom` | no meio do corpo |
  | Protegido | `scifi/energy-shield` | nos pés |
  | Calmo | `emotes/music-notes` | ao lado da cabeça |

  O Calmo, que antes só tinha o ícone, passa a ter efeito no corpo. Com mais de um estado, todos aparecem juntos, na ordem do `BattleStatuses.ORDER`.
- **RF-02, o Preso:** as vinhas sobem e prendem uma vez (os quadros 1 a 8 do efeito) e nunca secam nem quebram. Depois ficam no quadro 8, sem os torrões soltos, e, de tempos em tempos (a cada 1,5 s), apertam: tremem 1 pixel para os lados enquanto um brilho verde-dourado sobe por elas.
- **RF-03, o tamanho:** um pixel do efeito é um pixel da arte do Ecobeast até 44 px de altura. Acima disso, o efeito cresce com o Ecobeast em passos de 0,25, até 1,75×.
- **RF-04:** nada mais muda. A cor e o tremor do corpo da 23 continuam: o Queimado e o Envenenado pulsando, o Congelado azul e parado, o choque do Paralisado e o tremor do Amedrontado. Também continuam os ícones da [16](16-status-icons.md) e o F3.

## Fora do escopo

- Os efeitos das Técnicas, do chão e do campo, que vêm nas próximas fases.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: corta cada efeito (tier `lit`, layout `grid`) numa tira horizontal em `res://assets/effects/status/<estado>.png` e faz as edições: o amarelo do Paralisado (cada pixel ganha a cor de uma rampa de amarelos pela claridade) e o loop do Preso (RF-02). Ele mostra a tabela de tamanho, pivô e tempo de cada estado, que vai no `CreatureAura.FX`.
- `res://screens/board_battle/creature_aura.gd`: no lugar do desenho, um `Sprite2D` por estado ativo, com a tira em quadros (`hframes`) e filtro `NEAREST`. O pivô do efeito fica no ponto de apoio (`Anchor`), e os quadros são contados pelo tempo desde que o estado entrou. O `intro` do Preso toca uma vez, e o resto repete. Saem a camada de trás (`back`) e o desenho à mão.
- `res://ui/theme/palette.gd`: saem o `AURA_STAR` e o `AURA_SWEAT`, que eram usados só no desenho antigo.

## Verificação

- Prévias mandadas ao dono antes de aplicar (`art-source/pvfx/previa-estados.html`, fora do git). Ele escolheu o `enrage-flare` para o Queimado e o `doom-mark` para o Amedrontado, e pediu o Preso sem quebrar.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada: os 13 estados no seedlet e no arbornix, nos lugares da tabela.
- No editor, numa luta de teste (F5), ligar cada estado pelo F3.

## Tarefas

- [x] As prévias mandadas ao dono; aplicar só depois do ok.
- [x] O exportador e as 13 tiras.
- [x] O `CreatureAura` com as tiras.
- [ ] O dono conferir no jogo.
