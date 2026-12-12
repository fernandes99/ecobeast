# 03. As decorações novas no jogo

- **Status:** concluída em 2026-12-12 (falta o dono conferir no F2 e no jogo)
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
- **RF-03:** Na luta, os tipos baixos (`fallen_fruit`, `mud_puddle`, `moss_carpet`, `dirt_mound`, `ground_crack`, `fallen_feathers`, `bones`, `lily_pad`, `wreck_plank`) entram em `LOW_DECORATIONS` (`res://screens/board_battle/board_view.gd`). Nas trilhas, `moss_carpet` e `fallen_feathers` entram em `TRAIL_DECORATIONS` (`res://ui/components/hex_grounds.gd`).
- **RF-04:** Como na [nature-variety/02](../nature-variety/02-nature-props.md), cada tipo novo vira um tipo de peça solta (`prop_types`, só enfeite, sem bloqueio), com o grupo do pincel Vegetação. A categoria do F2 (`prop_categories`) segue o que a peça é, como hoje: as árvores em Árvores, as plantas em Plantas, as pedras, os cristais e as fendas em Pedras, os destroços do Naufrágio em Praia, e o coral e o `lily_pad` em Mar.
- **RF-05:** A migration grava os tipos de peça novos com os ids seguintes ao maior de hoje.

## Decisões da implementação

- **Os nomes:** cinco tipos da prévia tinham o slug de uma peça que já existe (`fruit_tree` e `blossom_tree` são árvores do pacote, `nest` o ninho grande, `feathers` as penas no ar e `crate` o caixote boiando), e o `PropArt` daria a arte da folha às peças de antes. Viraram `red_fruit_tree`, `pink_blossom_tree`, `rock_nest`, `fallen_feathers` e `wreck_crate`; no `make_zones.py`, eles guardam o nome antigo como semente (`kind.seed`), e a arte fica igual à aprovada, pixel por pixel.
- **A costela:** a coluna dela saía pela borda esquerda da célula; agora termina enterrada num montinho de areia, dentro da célula, e a de 5 costelas tem o espaço entre elas de 7 px em vez de 8.
- **As linhas:** 80 a 106, na ordem da tabela do README. O cogumelo gigante (linha 79, da fase 01) também virou tipo de peça.
- **A migration `zone_decoration_props`:** os tipos de peça 209 a 236. As categorias: o cogumelo gigante, as árvores com fruta e em flor e a bétula nevada em Árvores; a fruta caída, a taboa, os juncos, o tapete de musgo e a urze em Plantas; a poça de lama em Água; a pedra musgosa, o cristal, a fenda, as tocas e o montinho de terra em Pedras; o ninho em Troncos e galhos; as penas, a costela e os ossos em Objetos; o coral, o coral fundo e a vitória-régia em Mar; e os destroços em Praia.
- **O pincel Vegetação:** os tipos entram nos grupos de hoje (Árvores, Arbustos, Gramas, Flores, Pedras médias, Mar e Praia), desligados, menos os destroços e o coral; um grupo novo, "Chão" (0,5 por hexágono), junta o montinho de terra (ligado), a poça, as tocas, a fenda, o ninho, as penas, os ossos e a costela.
- **O vento:** as três árvores, a taboa, os juncos, a urze, a bétula nevada, o coral e a vitória-régia.
- **O F1** mostra as decorações pela receita de cada bioma, então os tipos novos aparecem nele com as zonas da fase 04; até lá, o F2 é o lugar de vê-los.

## Critérios de aceite

- [x] As linhas 0 a 79 de `decorations.png` são as mesmas de antes, pixel por pixel.
- [ ] No F1, a aba das decorações mostra cada tipo novo nas 4 variantes (vai com as receitas da fase 04).
- [ ] No F2, cada tipo novo aparece na categoria dele e no pincel Vegetação, e uma peça posta aparece em Explorar.
- [ ] Na luta, um tipo baixo fica embaixo dos Ecobeasts.
- [x] O jogo abre sem erro do `CatalogValidator`, e `godot --headless --path client --quit-after 30` sobe sem erro de script.

## Desenho técnico

- `res://assets/terrain/make_zones.py` e `decorations.png`.
- `res://ui/components/hex_decorations.gd`, `res://screens/board_battle/board_view.gd`, `res://ui/components/hex_grounds.gd`.
- A migration dos `prop_types` e o que a [nature-variety/02](../nature-variety/02-nature-props.md) mexeu para as peças soltas da natureza.

## Tarefas

- [x] As linhas novas na folha.
- [x] Os tipos no `HexDecorations`, na luta e nas trilhas.
- [x] Os tipos de peça, os grupos e as categorias.
- [ ] A conferência no F1, no F2 e no jogo.
