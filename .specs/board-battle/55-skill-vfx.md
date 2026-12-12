# 55. As primeiras Técnicas com os efeitos do PVFX Foundry

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [53-status-vfx](53-status-vfx.md), [11-support-skill-effects](11-support-skill-effects.md)

## Contexto

Depois dos estados ([53](53-status-vfx.md)), o dono passou para as Técnicas em 2026-12-12. Ele começou por três, escolhendo os efeitos no catálogo do pacote, e pediu uma animação nova, que toca em quem usa a Técnica. Ele aprovou depois de ver a prévia, com o efeito de hoje e o novo lado a lado.

## Requisitos

- **RF-01:** o efeito no alvo de cada Técnica:

  | Técnica | Efeito do pacote | Onde fica |
  |---|---|---|
  | Arranhão | `melee/shadow-claw`, recolorido para marrom | no meio do corpo |
  | Rugido Feroz | `telegraphs/danger-exclamation` | em cima da cabeça |
  | Investida Veloz | `melee/spear-thrust`, recolorido para marrom | a ponta no meio do corpo, saindo do lado de quem ataca |

  O marrom, pedido pelo dono para reconhecer de relance as Técnicas de Instinto, é a mesma rampa nas duas.
- **RF-02, o efeito em quem usa:** uma Técnica pode ter mais um arquivo, `<técnica>_user.png`, que toca em quem a usa, depois da frase "X usou Y." e antes do golpe, espelhado para o lado do alvo. O som da Técnica toca junto dele, e não de novo no alvo. A Rugido Feroz é a primeira: o efeito dela da [11](11-support-skill-effects.md) passou para `rugido_feroz_user.png`.
- **RF-03, o tamanho:** os efeitos do pacote crescem com o alvo como os estados, de 1× até 1,75×, e espelham em volta do pivô. Os efeitos do kit antigo continuam como antes: quadros quadrados, no meio do corpo, em 1,5×.
- **RF-04:** o F1 mostra o efeito em quem usa entre os arquivos opcionais da Técnica ("em quem usa"), e cada efeito anima com o tamanho de quadro e o tempo dele.

## Fora do escopo

- As outras Técnicas, que vêm em próximos pedidos do dono.
- Girar o efeito na direção do ataque: ele só espelha para a esquerda ou a direita, como os do kit antigo, porque girar pixel art em ângulos quebrados deixa os pixels serrilhados.

## Desenho técnico

- `art-source/pvfx/exportar_efeitos.py` (era o `exportar_estados.py`): além dos estados, corta as Técnicas do `SKILLS` em `res://assets/effects/skills/<técnica>.png`, com a rampa marrom e o pivô trocado (o ponto que fica no alvo).
- `res://screens/board_battle/skill_fx.gd` (`class_name SkillFx`): a tabela `FX` (tamanho do quadro, pivô, tempo e apoio `Anchor`) pelo nome do arquivo; `of`, `cell` e `frame_seconds`. Um nome fora da tabela é do kit antigo.
- `board_view.gd`: o `play_effect` recebe o `fx` do `SkillFx.of`. Com ele, o efeito usa o pivô e a escala do `CreatureAura.scale_for`, espelha pela escala negativa e conta os quadros pelo tempo do efeito.
- `board_battle_screen.gd`: o `_play_user_effect` no `skill_used`. A flag `_sound_played` faz o som tocar uma vez só, no lançamento do projétil, no efeito em quem usa ou no impacto.
- `tools/content_viewer/`: o `ContentFiles.SKILL_USER_EFFECT_PATH`, a entrada opcional "em quem usa" e o `FilePreview` animando pelo `SkillFx`.

## Verificação

- A prévia (`art-source/pvfx/previa-tecnicas.html`, fora do git) mandada ao dono e aprovada, com a Investida Veloz recolorida para marrom a pedido dele.
- `godot --headless -d --path client --quit-after 60` sem avisos novos.
- Numa cena temporária com o código do jogo, já apagada: o Arranhão no seedlet, o efeito no ruvo e depois a exclamação em cima do arbornix, e a Investida Veloz com a ponta no mantrock.
- No editor, numa luta de teste (F5): o Arranhão, a Rugido Feroz e a Investida Veloz; no F1, os arquivos da Rugido Feroz.

## Tarefas

- [x] A prévia mandada ao dono; aplicar só depois do ok.
- [x] O exportador, as três folhas e o `rugido_feroz_user.png`.
- [x] O `SkillFx`, o efeito em quem usa na luta e no F1.
- [ ] O dono conferir no jogo.
