# 02. Os ícones do hostil

- **Status:** concluída (aprovada pelo dono em 2026-12-07, depois de testar no jogo: "ficou muito bom ta tudo ok")
- **Depende de:** [quest-markers](../quest-markers/README.md) (o `QuestMarker`)

## Contexto

Ver o [README](README.md). O hostil precisa de três ícones em cima da cabeça: o "!" amarelo do aviso, o "!" vermelho da perseguição e o "?" da desistência. O "!" das missões (`res://ui/components/quest_marker.gd`) já é desenhado por código em pixel art, com contorno de 1 pixel, subindo e descendo 1 pixel. Os ícones do hostil seguem o mesmo jeito.

O dono pede uma prévia antes de mudar a interface: esta fase só termina com a prévia aprovada.

## Escopo

- O componente `AlertMarker`, com os três tipos.
- A prévia renderizada, mandada ao dono.

## Fora do escopo

- Pôr o ícone nos Ecobeasts do mapa ([03](03-hostile-chase.md)).
- Som.

## Requisitos

- **RF-01:** `class_name AlertMarker extends Node2D`, em `res://ui/components/alert_marker.gd`, com `enum Kind { WARN, CHASE, LOST }`, `set_kind(kind: Kind)` e `set_top(top: float)` (o mesmo do `QuestMarker`: a distância do pé ao topo do desenho, em pixels da arte).
- **RF-02:** O WARN é o "!" com o desenho e as cores do `QuestMarker` (`#FFD23F`, sombra `#E39A1E`, contorno `#3A2210`).
- **RF-03:** O CHASE é o mesmo "!" em vermelho: `#E8413A`, sombra `#A8231E`, contorno `#3A2210` (_a revisar_).
- **RF-04:** O LOST é um "?" de 6×10 pixels com o contorno (o desenho em retângulos, como o `QuestMarker`), em `#E8EEF8`, sombra `#9AA4BC`, contorno `#2A2E3A` (_a revisar_).
- **RF-05:** Os três sobem e descem 1 pixel, como o `QuestMarker` (`BOB_SECONDS` 1,2). Ao trocar de tipo, o ícone dá um pulo de 2 pixels para cima e volta em 0,15 s, para o jogador notar a troca.
- **RF-06:** As cores ficam em `UiPalette` (`ALERT_WARN`, `ALERT_CHASE`, `ALERT_LOST`, com as sombras e os contornos), como manda o `client/SYSTEMS.md` (nenhum script tem cor fixa). O `QuestMarker` passa a ler as dele de lá também.

## Critérios de aceite

- [x] A prévia mostra os três ícones em cima de um Ecobeast do mapa, no capim, ampliada 8×, e o dono aprovou no chat.
- [x] O `QuestMarker` continua igual na tela.
- [x] O projeto abre no editor sem erros nem avisos de script.

## Desenho técnico

- `res://ui/components/alert_marker.gd`: o RF-01 a RF-05.
- `res://ui/theme/palette.gd` (`UiPalette`): as cores do RF-06.
- `res://ui/components/quest_marker.gd`: as cores vindas do `UiPalette`.
- A prévia: uma cena temporária em `client/zz_tmp_check/`, que desenha um Ecobeast com os três ícones e grava um PNG ampliado; a cena é apagada depois. O PNG vai ao dono no chat.

## Verificação

- A prévia mandada e aprovada.
- F5 numa ilha com um NPC de missão: o "!" dele não mudou.

## Tarefas

- [x] O `AlertMarker` e as cores no `UiPalette`.
- [x] A prévia, mandada ao dono; ajustes até o ok.
- [x] Apagar a cena temporária.
