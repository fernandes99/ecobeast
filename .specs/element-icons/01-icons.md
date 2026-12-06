# 01. Os ícones dos Elementos

- **Status:** concluída (aprovada pelo dono em 2026-12-05)

## Requisitos

- **RF-01:** `client/assets/ui/elements/<slug>/icon.png` existe para os 15 Elementos (`fire`, `water`, `flora`, `volt`, `earth`, `wind`, `ice`, `metal`, `toxin`, `mind`, `shadow`, `light`, `instinct`, `arcane`, `insect`), cada um com 40×40 px e o círculo centrado.
- **RF-02:** O `client/assets/ui/elements/make_icons.py` gera os 15 a partir de `source/row_16.webp` (os 11 primeiros da fileira) e `source/large_4.webp` (Luz, Instinto, Arcano e Inseto), reduzindo cada círculo pela própria altura até 40 px com o `reduce` do `assets/items/from_sheet.py` (cada pixel novo pega a cor que mais cobre a área dele, numa paleta de 18 cores do ícone).
- **RF-03:** O jogo continua igual: o `ElementBadge` já lê `icon.png` pelo slug, e só o cartão do inicial liga o `show_icon`, agora com o ícone novo.

## Onde os Elementos aparecem hoje (para a fase 2)

| Lugar | Arquivo | Como mostra hoje | Sugestão |
| --- | --- | --- | --- |
| Pílula de Elemento (detalhe do Ecobeast, Bestiário, aviso de registro, Equipe, cartão da luta, confirmação do inicial) | `ui/components/element_badge.gd` | Pílula colorida com o nome | Ligar o `show_icon` em todas, com o ícone em 20 px |
| Técnica na luta (os 3 botões) | `screens/board_battle/battle_skill_button.gd` | A borda na cor do Elemento | Ícone de 20 px num canto do botão |
| Detalhe da Técnica (segurar na luta, aprender Técnica, linha de Técnica do detalhe) | `skill_detail_card`, `skill_learn_overlay`, `creature_details/skill_row` | Pílula com o nome | Vem junto com a pílula |
| Filtro do Santuário | `screens/storage/storage_screen.gd` | Botões só com o nome | Botões só com o ícone (40 px), cabem os 15 numa fileira rolável |
| Aviso de eficácia na luta ("Muito eficaz!") | `screens/board_battle/battle_narrator.gd` | Texto | Ícone do Elemento da Técnica ao lado do texto |
| F1, abas Elementos, Ecobeasts e Técnicas | `tools/content_viewer/` | Pílula e cor | Ícone na lista dos Elementos e na tabela de eficácia |
| Rosto do Ecobeast | `ui/components/creature_face.gd` | O fundo na cor do Elemento | Fica como está: o ícone brigaria com o rosto |

## Critérios de aceite

- [ ] Os 15 ícones abrem nítidos no jogo, sem erro de importação.
- [ ] O cartão do inicial mostra o ícone novo de Fogo, Água e Flora.
