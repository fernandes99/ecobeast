# 57. O terceiro lote de Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [56-skill-vfx-batch-2](56-skill-vfx-batch-2.md)

## Contexto

Em 2026-12-12, o dono pediu mais 5 Técnicas, no mesmo processo da [56](56-skill-vfx-batch-2.md): Claude escolhe os efeitos, na cor do Elemento, e mostra uma prévia antes de aplicar. Claude escolheu as 5 Técnicas que mais Ecobeasts aprendem, fora as já feitas, todas sem projétil. Depois da prévia, o dono trocou três efeitos: a Lâmina Sombria, a Garra de Espinho e a Espuma Densa.

## Requisitos

- **RF-01:** os efeitos:

  | Técnica | Elemento | Efeito do pacote | Onde fica |
  |---|---|---|---|
  | Vento a Favor | Vento | `status/haste`, em quem recebe (o aliado ou quem usa) | nos pés |
  | Eco Mental | Psíquico | `wind/shock-cone`, com o pivô na frente das ondas, que chegam ao alvo | no meio do corpo |
  | Lâmina Sombria | Sombra | `shadow/blood-slash` | no meio do corpo |
  | Garra de Espinho | Flora | `nature/vine-snare`, inteiro (as vinhas agarram e se desfazem) | nos pés |
  | Espuma Densa | Água | `smoke/dust-puff` | nos pés |

- **RF-02, a cor:** a rampa do Elemento da [56](56-skill-vfx-batch-2.md). A Sombra usa a rampa `strong`, que segura o roxo escuro nos claros. A Garra de Espinho fica na cor original do pacote, que já é verde, a pedido do dono.

## Fora do escopo

- As outras Técnicas, que vêm em próximos pedidos do dono.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py`: as 5 folhas novas no `SKILLS`.
- `res://screens/board_battle/skill_fx.gd`: as 5 entradas novas.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas-3.html`, fora do git) mandada ao dono e aprovada depois das três trocas.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada: o vento no próprio ruvo, as ondas chegando ao mantrock, o corte no seedlet, as vinhas no arbornix e a espuma nos pés do mantrock.
- No editor, numa luta de teste (F5), usar as 5 Técnicas.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] As 5 folhas e a tabela.
- [ ] O dono conferir no jogo.
