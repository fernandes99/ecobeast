# 02. Os ícones na interface

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-icons](01-icons.md)

## Contexto

Em 2026-11-29, depois da lista de lugares da fase 1, o dono respondeu: "Sim, ponha".

## Requisitos

- **RF-01:** O `ElementIcon` (`ui/components/element_icon.gd`, um `TextureRect`) mostra o ícone de um Elemento (`set_element(id)`) no tamanho `icon_size`, com o filtro mais próximo nos múltiplos de 40 e o linear nos outros (a metade, 20 px, é a média exata de 2×2). `ElementIcon.texture_of(id)` devolve a textura, ou `null` sem arquivo.
- **RF-02:** A pílula de Elemento (`ElementBadge`) mostra o ícone de 20 px antes do nome em todo lugar; o `show_icon` passa a ser verdadeiro por padrão.
- **RF-03:** Cada uma das 3 Técnicas da luta (`BattleSkillButton`) mostra o ícone do Elemento dela em 40 px no canto de cima à esquerda, por baixo do véu de PP ou de countdown; o botão vazio não mostra.
- **RF-04:** O filtro do Santuário (`storage_screen.gd`) tem o "Todos" com o nome e um botão por Elemento presente só com o ícone em 40 px, com o nome no `tooltip_text`.
- **RF-05:** Na frase de dano com "Muito eficaz!" ou "Pouco eficaz.", o ícone do balão à esquerda do log da luta (`%ChatIcon`) vira o ícone do Elemento da Técnica, e volta ao balão na frase seguinte; o balão passa a ter 40×40.
- **Substituídos pela [board-battle/47](../board-battle/47-battle-blue-hud.md) em 2026-12-07:** o RF-03 e o RF-05. A Técnica virou um cartão na cor do Elemento, sem o ícone no canto. O log perdeu o balão, a pedido do dono ("sem aquele ícone do lado").
- **RF-06:** No F1, aba Elementos: o ícone de 20 px na linha da lista (no lugar da bolinha de cor), o de 80 px no topo do detalhe e, na tabela de efetividade, o cabeçalho das colunas só com o ícone e o das linhas com o ícone e o nome.

## Fora do escopo

- O rosto do Ecobeast (`CreatureFace`) fica só com a cor do Elemento.

## Critérios de aceite

- [ ] As pílulas do detalhe do Ecobeast, do Bestiário, da tela Ecobeasts, do cartão da luta e das Técnicas mostram o ícone nítido.
- [ ] Na luta, cada Técnica mostra o ícone do Elemento no canto, e o "Muito eficaz!" troca o balão pelo ícone.
- [ ] O filtro do Santuário mostra os ícones dos Elementos da caixa.
- [ ] O F1 mostra os ícones na aba Elementos e na tabela.
