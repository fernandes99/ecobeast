# 03. A versão pequena de 32×32

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [02-use](02-use.md)

## Contexto

Em 2026-11-29, o dono mandou uma imagem de 480×32 com os 15 ícones, um quadro de 32×32 por Elemento na ordem dos ids, e pediu: "A versão pequena de cada icone em 32x32, atualize em todos os lugares que precisam dessa versão menor."

A imagem trazia o alfa com meio-tom: ~253 por dentro e a borda suavizada.

## Requisitos

- **RF-01:** `client/assets/ui/elements/<slug>/icon_small.png` existe para os 15 Elementos, com 32×32 px, recortado de `source/small_15.png` pelo `make_icons.py`, com o alfa só em 0 ou 255 (corte em 128) e as cores como vieram.
- **RF-02:** O `ElementIcon` usa a versão pequena quando o tamanho mostrado é menor que 40 ou é múltiplo de 32 sem ser de 40 (`texture_of(id, tamanho)` e `filter_for`), com o filtro mais próximo nos múltiplos da arte escolhida; sem `icon_small.png`, cai no `icon.png`. Os lugares de 40 px (as Técnicas da luta, o balão do log e o filtro do Santuário) e o detalhe do F1 (80 px) continuam com a versão grande.
- **RF-03:** A pílula de Elemento (`ElementBadge`) mostra a versão pequena em 32 px, com o filtro mais próximo, encostada na ponta redonda da esquerda: com o ícone, a pílula perde as margens de cima, de baixo e da esquerda e fica com a altura dele. O espaço do ícone fica reservado antes do `set_element`, para a medida da altura no cartão da luta (`board_creature_card.gd`) bater com a pílula cheia.
- **RF-04:** No F1, aba Elementos, a lista (linha de 38 px) e o cabeçalho da tabela de efetividade (células de 44×36) mostram a versão pequena em 32 px.

## Critérios de aceite

- [ ] As pílulas mostram o ícone de 32 px nítido, encostado na ponta, sem mudar a altura do cartão da luta entre vazio e cheio.
- [ ] O F1 mostra a versão pequena na lista e na tabela.
