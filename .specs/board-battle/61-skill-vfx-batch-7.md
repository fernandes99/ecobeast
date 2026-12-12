# 61. O sétimo lote de Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [60-skill-vfx-batch-6](60-skill-vfx-batch-6.md)

## Contexto

Em 2026-12-12, o dono pediu mais 5 Técnicas. Claude escolheu as 5 que mais Ecobeasts aprendem entre as que faltavam. Ficaram de fora as Técnicas com projétil, as que deixam marca no chão e o Rasante, que avança em linha. O dono aprovou a prévia sem trocas.

## Requisitos

- **RF-01:** os efeitos:

  | Técnica | Elemento | Efeito do pacote | Onde fica |
  |---|---|---|---|
  | Desabamento | Terra | 24 quadros de `nature/rockfall`, sumindo nos 6 últimos | nos pés do alvo |
  | Laço de Raízes | Flora | `shadow/shadow-tendrils` | nos pés do alvo |
  | Voo Silencioso | Sombra | `shadow/shadow-cast`, em quem usa | no meio do corpo |
  | Cabeçada Zen | Psíquico | em quem usa, `impacts/magic-hit`; depois, no alvo, `impacts/crit-hit` | na cabeça; no meio do corpo |
  | Casca Fechada | Água | 20 quadros de `water/bubble-shield`, aparecendo nos 3 primeiros e sumindo nos 6 últimos, em quem usa | nos pés |

- **RF-02, a cor:**
  - O Desabamento e a Casca Fechada ficam com as cores do pacote, que já são de pedra e terra e de água.
  - O Laço de Raízes usa a rampa `strong` da Flora.
  - O Voo Silencioso usa a `bright` da Sombra.
  - A Cabeçada Zen usa a `strong` do Psíquico no brilho de quem usa e a `bright` no estouro do alvo.

## Fora do escopo

- As Técnicas com projétil.
- As que deixam marca no chão.
- O Rasante, que avança em linha.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: as 6 folhas novas no `SKILLS`, com a `cabecada_zen_user`.
- `res://screens/board_battle/skill_fx.gd`: as 6 entradas novas.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-7.html`, fora do git) foi mandada ao dono e aprovada.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada:
  - as pedras caem e a poeira sobe no mantrock;
  - as raízes se fecham no seedlet;
  - o redemoinho de sombra aparece no ruvo;
  - o brilho rosa acende na cabeça do ruvo, e depois vem o estouro no arbornix;
  - a bolha d'água envolve o ruvo.
- Falta usar as 5 Técnicas numa luta de teste (F5), no editor.

## Tarefas

- [x] Mandar a prévia ao dono e aplicar só depois do ok.
- [x] Exportar as 6 folhas e preencher a tabela.
- [ ] O dono conferir no jogo.
