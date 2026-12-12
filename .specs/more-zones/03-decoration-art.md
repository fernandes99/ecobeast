# 03. As decorações novas no jogo

- **Status:** planejada
- **Depende de:** [02-decoration-preview](02-decoration-preview.md) (os tipos aprovados), [nature-variety/02](../nature-variety/02-nature-props.md)

## Contexto

Ver o [README](README.md#contexto). Os tipos aprovados na fase 02 entram na folha das decorações e viram peças soltas no F2. As zonas que os usam vêm na [fase 04](04-zones-new-art.md); os destroços do Naufrágio e os Nenúfares entram aqui também, mas as zonas deles são das fases 05 e 06.

## Escopo

- As linhas novas em `decorations.png` e os tipos em `HexDecorations`.
- Os tipos novos na luta e nas trilhas.
- Os tipos novos como peças soltas no F2.

## Fora do escopo

- As receitas das zonas (fases 04 a 06).
- O casco do Naufrágio e as pedras gigantes do mar, que são peças com bloqueio (fases 05 e 06).

## Requisitos

- **RF-01:** `make_zones.py`, sem `--preview`, escreve os tipos aprovados nas linhas seguintes à última de `decorations.png` (a folha tem as linhas 0 a 79, com a 55 e a 57 vazias, e a 79 é o cogumelo gigante da fase 01; as novas vão da 80 em diante), na ordem da tabela do README, sem mudar as linhas de antes. Rodar de novo regrava só essas linhas.
- **RF-02:** `HexDecorations` ganha cada tipo em `KIND_ROWS`, `KIND_RADIUS` (o raio do chão que ele ocupa) e, se balança com o vento, em `KIND_SWAY`: as árvores, a taboa, os juncos, a urze, o coral e o `lily_pad` (_a revisar_).
- **RF-03:** Na luta, os tipos baixos (`fallen_fruit`, `mud_puddle`, `moss_carpet`, `dirt_mound`, `ground_crack`, `feathers`, `bones`, `lily_pad`, `wreck_plank`) entram em `LOW_DECORATIONS` (`res://screens/board_battle/board_view.gd`). Nas trilhas, `moss_carpet` e `feathers` entram em `TRAIL_DECORATIONS` (`res://ui/components/hex_grounds.gd`).
- **RF-04:** Como na [nature-variety/02](../nature-variety/02-nature-props.md), cada tipo novo vira um tipo de peça solta (`prop_types`, só enfeite, sem bloqueio), com o grupo do pincel Vegetação. A categoria do F2 (`prop_categories`) segue o que a peça é, como hoje: as árvores em Árvores, as plantas em Plantas, as pedras, os cristais e as fendas em Pedras, os destroços do Naufrágio em Praia, e o coral e o `lily_pad` em Mar.
- **RF-05:** A migration grava os tipos de peça novos com os ids seguintes ao maior de hoje.

## Critérios de aceite

- [ ] As linhas 0 a 79 de `decorations.png` são as mesmas de antes, pixel por pixel.
- [ ] No F1, a aba das decorações mostra cada tipo novo nas 4 variantes.
- [ ] No F2, cada tipo novo aparece na categoria dele e no pincel Vegetação, e uma peça posta aparece em Explorar.
- [ ] Na luta, um tipo baixo fica embaixo dos Ecobeasts.
- [ ] O jogo abre sem erro do `CatalogValidator`, e `godot --headless --path client --quit-after 30` sobe sem erro de script.

## Desenho técnico

- `res://assets/terrain/make_zones.py` e `decorations.png`.
- `res://ui/components/hex_decorations.gd`, `res://screens/board_battle/board_view.gd`, `res://ui/components/hex_grounds.gd`.
- A migration dos `prop_types` e o que a [nature-variety/02](../nature-variety/02-nature-props.md) mexeu para as peças soltas da natureza.

## Tarefas

- [ ] As linhas novas na folha.
- [ ] Os tipos no `HexDecorations`, na luta e nas trilhas.
- [ ] Os tipos de peça, os grupos e as categorias.
- [ ] A conferência no F1, no F2 e no jogo.
