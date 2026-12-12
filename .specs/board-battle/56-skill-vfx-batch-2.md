# 56. Mais 5 Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [55-skill-vfx](55-skill-vfx.md)

## Contexto

Em 2026-12-12, o dono pediu mais 5 Técnicas, com Claude escolhendo os efeitos do pacote, na cor do Elemento de cada Técnica e com prévia antes de aplicar. Claude escolheu as 5 que mais Ecobeasts aprendem no nível 1, fora as da [55](55-skill-vfx.md), todas sem projétil. O dono trocou o efeito do Espinho Venenoso pelo `arcane-bolt-impact` e aprovou.

## Requisitos

- **RF-01:** os efeitos:

  | Técnica | Elemento | Efeito do pacote | Onde fica |
  |---|---|---|---|
  | Olhar Manhoso | Instinto | em quem usa, `telegraphs/attack-glint`; no alvo, `telegraphs/lock-on-reticle` | o brilho no olho de quem usa; a mira no meio do alvo |
  | Beliscão | Instinto | `melee/dagger-slash` | no meio do corpo |
  | Couraça | Metal | `status/petrified`, em quem usa (a Técnica é nele mesmo) | nos pés |
  | Espinho Venenoso | Toxina | `projectiles/arcane-bolt-impact` | o ponto do impacto no meio do corpo, chegando do lado de quem ataca |
  | Nuvem de Poeira | Terra | `smoke/smoke-bomb` | nos pés, cobrindo o alvo |

- **RF-02, a cor do Elemento:** cada efeito é recolorido pela claridade de cada pixel. O Instinto usa o marrom da [55](55-skill-vfx.md). Os outros Elementos usam uma rampa feita da cor deles no catálogo: escura nas sombras, a cor nos tons médios e clara no brilho. A rampa da Toxina segura a cor nos claros (`strong`), porque o efeito é fino e ficaria quase branco.
- **RF-03:** o tamanho, o espelho e o efeito em quem usa seguem a [55](55-skill-vfx.md). O olho fica na frente do corpo, do lado para onde quem usa olha.

## Fora do escopo

- As outras Técnicas, que vêm em próximos pedidos do dono.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: as 6 folhas novas no `SKILLS` e a rampa do Elemento (`element_ramp`, edição `element` e `strong`).
- `res://screens/board_battle/skill_fx.gd`: as entradas novas e os apoios `FEET` e `EYE`.
- `board_view.gd`: o `_fx_anchor` decide o ponto de cada apoio. O olho anda com o lado espelhado.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-2.html`, fora do git) mandada ao dono e aprovada, com o Espinho Venenoso trocado a pedido dele.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada: o brilho no olho do ruvo, a Couraça no próprio ruvo, o Beliscão no seedlet, o Espinho Venenoso no arbornix e a Nuvem de Poeira no mantrock.
- No editor, numa luta de teste (F5), usar as 5 Técnicas.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] As 6 folhas, a tabela e os apoios.
- [ ] O dono conferir no jogo.
