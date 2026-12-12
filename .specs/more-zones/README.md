# more-zones

Mais zonas em cada bioma, com as decorações novas que elas pedem. As zonas da [biome-zones](../biome-zones/) deixaram a Montanha, a Geleira, o Vulcão e a Praia quase sem variação, e a Pedra só com o Rochedo. Esta iniciativa leva o jogo de 38 para 68 zonas, desenha cerca de 25 tipos novos de decoração e põe o Naufrágio e as pedras gigantes do mar.

## Contexto

Em 2026-12-11, o dono pediu: "Aumentar os tipos de zonas de cada bioma, vamos discutir as zonas existentes e sugestões de quais zonas existir" e "sugestões de novas decorações de cada bioma para gerar novas zonas". A conversa foi em 2026-12-12, sobre uma lista de sugestões de Claude.

Como funciona hoje ([biome-zones/README](../biome-zones/README.md)):

- **A zona** é uma linha de `biome_zones` (id, slug, bioma, nome, `share`, `sort_order`). A Comum de cada bioma tem o slug do bioma.
- **No mapa sorteado**, `assignZones` (`server/src/domain/exploration/map-zones.ts`) ordena os hexágonos de cada bioma por um ruído próprio e os divide em faixas, na ordem de `sort_order`, do tamanho do `share` de cada zona (o `share` é dividido pela soma do bioma). As zonas com `share` 0 não viram faixa: a água doce cai inteira no Lago (`LAKE_ZONES`), o lago da Geleira no Lago gelado e o lixo em manchas (`placePatches`).
- **As plantas** saem da receita da zona em `HexDecorations.RECIPES` (`res://ui/components/hex_decorations.gd`), pelo slug. A mesma receita vale no mapa, nas ilhas e no tabuleiro da luta, e o F1 (aba Biomas) mostra todas.
- **Quem nasce** no mapa sorteado: a taxa de `species_biomes` vezes o `rate_percent` de `species_biome_zones` (sem linha, 100). A exceção só muda quem já nasce no bioma.
- **Nas ilhas**, o dono pinta a zona pela ferramenta Zona do F2, que lista as zonas do bioma pelo catálogo. Quem nasce continua pelas áreas.
- **A arte das decorações** é toda desenhada por código: cada tipo é uma linha de `res://assets/terrain/decorations/decorations.png` (células de 48×64, 4 variantes), escrita pelos scripts `make_nature.py`, `make_sea.py`, `make_glacier.py`, `make_volcano.py` e os outros de `res://assets/terrain/`. A folha tinha 79 linhas (0 a 78), com 77 tipos (as linhas 55 e 57 estão vazias); a fase 01 pôs o cogumelo gigante na 79. A árvore da Planície (`tree`, linha 0) e as outras das linhas 0 a 16 não têm script: a arte delas está só na folha.
- **As pedras gigantes da Montanha** ([giant-rocks](../giant-rocks/)) são peças soltas que bloqueiam, sorteadas pelo `placeGiantRocks` (`map-rocks.ts`) dentro do gerador, antes de existir zona.
- **Quem chama `assignZones`:** a entrada em Explorar (`exploration.service.ts`), o gerador do F2 (`map-generator.controller.ts`) e a apresentação do mapa sorteado (`explore-intro.service.ts`). As zonas vêm do catálogo do banco, depois do gerador.
- **A altura da Montanha** vai de 8 na borda do maciço a 9 e a 10 no miolo (`placeMountainHeights`).
- **O clima do mapa e os lagos** ficam só dentro do gerador (`ShapedMap`): o mapa devolvido (`GeneratedMap`) não tinha o clima (a fase 01 o acrescentou, RF-03b) e junta os lagos e os rios em `inland`.

## Objetivos

1. 30 zonas novas, na tabela abaixo, cada uma com a receita de plantas dela e no F2.
2. As decorações novas que essas zonas pedem, desenhadas por código no traço das 78 de hoje, **vistas e aprovadas pelo dono antes de entrar no jogo**.
3. O Naufrágio, um encalhe raro na Praia, caprichado.
4. O Rochedo da Água profunda reforçado com pedras gigantes do mar que bloqueiam.
5. Os Nenúfares só nos lagos.

## Anti-objetivos

- Uma decoração nova entrar no jogo sem o dono ter visto e aprovado a prévia dela.
- Nenúfares num rio, no mar ou no lago da Geleira.
- O terreno de uma seed mudar: o bioma, a altura, a água e as pontes continuam iguais. Só as zonas e as peças novas mudam.
- Um hexágono que o dono pintou numa ilha mudar de zona sozinho.
- Uma decoração destoar das 78 de hoje (outro traço, outra luz, outro contorno).

## Decisões

Do dono, em 2026-12-12:

| Decisão | Motivo |
| --- | --- |
| As 30 zonas da tabela abaixo | Escolheu da lista de sugestões: "Pode seguir com todas menos" o Oásis, a Salina e o Mangue |
| O Cogumelal fica no Boreal, e não na Planície | "a de cogumelos vamos deixar na boreal" |
| O Pomar silvestre ganha árvores da Planície em versões com fruta | "vamos fazer também de decoração arvores da planícies com versões frutiferas, para conseguir dar mais diversidade" |
| O nome Brejo fica | Viu as outras opções (Várzea, Charco, Banhado, Taboal) e escolheu "Vamos seguir com o Brejo mesmo" |
| O "Bosque de frutas de inverno" da Neve se chama Bosque de Frutas | "vai ficar, mas renomeie para Bosque de Frutas só" |
| O Oásis e o Mangue viram biomas, fora desta iniciativa | "vamos deixar ele como um bioma raro (igual geleira sabe?)"; anotados no [roadmap](../roadmap.md) (`oasis` e `mangrove`) |
| A Salina sai | Pediu para tirar |
| O Naufrágio fica, com capricho | "Naufrágio vamos ter que ir caprichado pra ficar bom" |
| Os Nenúfares só nos lagos | "deve existir apenas nos LAGOS e não pode existir nos rios ou mares" |
| A Água profunda ganha pedras grandes, que bloqueiam | "vão ter varias pedras grandes lá (que até bloqueiam)" |
| A arte nova é desenhada por código, nos scripts de hoje | Escolheu o caminho 1 (ver Abordagens) |
| Todas as decorações passam por prévia antes de entrar no jogo | "Eu quero ver todas as decorações e validar antes de aplicar de fato" |

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| Uma iniciativa só, juntando a `more-zones` e a `zone-decorations` do roadmap | Cada decoração nova existe para uma zona, e a prévia aprovada abre as fases seguintes |
| As zonas que usam a arte de hoje vêm primeiro (fase 01) | Mudam o mapa logo, sem esperar a arte nova |
| As pedras do mar reforçam o Rochedo da Água profunda (`wdeep_rocks`, id 28), sem zona nova | Já existe uma zona de pedras lá, com poucas colunas; o pedido do dono cabe nela |
| As pedras gigantes do mar são peças soltas sorteadas como as da Montanha | O bloqueio já existe nas peças ([prop-depth-blocks](../prop-depth-blocks/)), e as decorações não bloqueiam. Hoje o Domador não entra na água funda; o bloqueio passa a valer quando ele puder nadar (`skill-tree`, a montaria do roadmap) |
| O Naufrágio é uma zona de `share` 0, posta pelo gerador numa mancha da costa, com o casco como peça solta de vários hexágonos | Um encalhe é um lugar só, e não uma faixa repetida pelo bioma |
| O Brejo nasce na beira dos lagos e rios, e não numa faixa qualquer da Planície | Um brejo longe da água não faz sentido; o mapa sorteado já busca realismo ([map-realism](../map-realism/)) |
| O Pico nevado é a parte mais alta da Montanha, e não uma faixa pelo ruído | A neve fica no alto |
| O Recife não nasce em mapa de clima Frio | Coral em mar frio não faz sentido; o clima do mapa já existe ([map-realism](../map-realism/)) |
| O Pico nevado é o miolo da Montanha, com altura 10, em todo o mapa, menos no clima Quente; as pedras gigantes nele são as com neve (136 a 138) | A altura só vai de 8 a 10, então "o quarto mais alto" daria empate; o miolo é o alto de verdade. A regra é uma função de domínio, usada pelo gerador das pedras e pelas zonas, sem precisar do catálogo |
| As peças das zonas (o casco do Naufrágio e as pedras do mar) são postas num passo novo, depois de `assignZones`, nos três lugares que a chamam | As pedras da Montanha são postas antes das zonas existirem; estas peças dependem da zona |
| O gerador passa a devolver o clima e os lagos separados dos rios | O Recife (fase 04) precisa do clima, e os Nenúfares (fase 06) precisam separar o lago do rio |
| As 7 paisagens da apresentação do mapa sorteado passam a mostrar as zonas novas, e são conferidas de novo em cada fase | Elas mostram o que dá para encontrar; as zonas novas fazem parte disso |
| As árvores com fruta são a `tree` da folha com as frutas pintadas por cima, lida da própria folha | Assim a copa fica igual à da Planície; redesenhar a árvore por código mudaria a cara |
| O casco do Naufrágio fica virado para o mar só na horizontal, pelo espelho, quando o mar está de lado; com o mar em cima ou embaixo, fica como sorteado | A peça só espelha na horizontal; desenhar o casco em 4 direções custaria arte sem ganho claro |
| Cada zona nova deixa 1 ou 2 Ecobeasts mais comuns, entre os que já nascem no bioma, com a lista aprovada pelo dono antes de gravar | Assim a zona vira um lugar para procurar alguém, como nas zonas de hoje |
| As decorações novas também viram peças soltas no F2, nos grupos do pincel Vegetação | Como na [nature-variety/02](../nature-variety/02-nature-props.md): o dono usa a mesma arte nas ilhas |

## Abordagens

Para a arte nova, foram considerados três caminhos:

1. **Tudo por código, nos scripts de hoje (o escolhido).** Fica no traço das 78 decorações, sem custo, e cada uma pode ser refeita rodando o script de novo. O Naufrágio ganha mais tamanho e detalhe.
2. **Código para as simples e PixelLab para as árvores com fruta e o Naufrágio.** A arte poderia sair mais rica, mas gasta gerações e corre o risco de destoar das de hoje.
3. **O dono desenha ou manda a arte das peças principais.** O melhor acabamento, mas o mais lento.

O dono escolheu o caminho 1.

## As zonas

As 30 zonas novas, com o slug, a fase e a parte (`share`) e a ordem das manchas (`sort_order`) no bioma, _a revisar_. O `share` é dividido pela soma das zonas do bioma, então as zonas de hoje encolhem quando as novas entram. ✦ marca as zonas que pedem decoração nova.

| Bioma | Zona | slug | Fase | share | sort_order |
| --- | --- | --- | --- | ---: | ---: |
| Planície | Pomar silvestre ✦ | `temperate_orchard` | 04 | 10 | 6 |
| Planície | Brejo ✦ | `temperate_marsh` | 04 | 0 (na beira da água) | — |
| Boreal | Cogumelal | `boreal_mushrooms` | 01 | 12 | 4 |
| Boreal | Bosque de bétulas | `boreal_birches` | 01 | 12 | 5 |
| Boreal | Tronqueira | `boreal_deadfall` | 01 | 12 | 6 |
| Boreal | Musgal ✦ | `boreal_moss` | 04 | 12 | 7 |
| Colina | Capinzal | `hill_grass` | 01 | 20 | 4 |
| Colina | Urzal ✦ | `hill_heather` | 04 | 15 | 5 |
| Colina | Tocas ✦ | `hill_burrows` | 04 | 10 | 6 |
| Pedra | Musgal de pedra | `stone_moss` | 01 | 25 | 3 |
| Pedra | Cristais ✦ | `stone_crystals` | 04 | 15 | 4 |
| Pedra | Fendas ✦ | `stone_cracks` | 04 | 20 | 5 |
| Montanha | Encosta de líquen | `mountain_lichen` | 01 | 30 | 2 |
| Montanha | Pico nevado | `mountain_snowcap` | 01 | 0 (o miolo, altura 10) | — |
| Montanha | Ninhal ✦ | `mountain_nests` | 04 | 20 | 3 |
| Deserto | Pedras de arenito | `desert_sandstone` | 01 | 25 | 4 |
| Deserto | Ossada ✦ | `desert_bones` | 04 | 10 | 5 |
| Neve | Bosque de Frutas | `snow_berries` | 01 | 20 | 4 |
| Neve | Bétulas nevadas ✦ | `snow_birches` | 04 | 20 | 5 |
| Praia | Costão | `beach_rocks` | 01 | 20 | 3 |
| Praia | Restinga | `beach_scrub` | 01 | 25 | 4 |
| Praia | Naufrágio ✦ | `beach_wreck` | 05 | 0 (mancha rara) | — |
| Água rasa | Recife ✦ | `wshallow_reef` | 04 | 15 | 5 |
| Água rasa | Nenúfares ✦ | `wshallow_lilies` | 06 | 0 (só nos lagos) | — |
| Água profunda | Recife fundo ✦ | `wdeep_reef` | 04 | 15 | 5 |
| Geleira | Campo de fendas | `glacier_cracks` | 01 | 30 | 2 |
| Geleira | Cristais de gelo | `glacier_shards` | 01 | 20 | 3 |
| Vulcão | Campo de fumarolas | `volcano_vents` | 01 | 25 | 2 |
| Vulcão | Mata queimada | `volcano_burnt` | 01 | 25 | 3 |
| Vulcão | Obsidiana | `volcano_obsidian` | 01 | 15 | 4 |

A Comum da Montanha, da Geleira, do Vulcão e da Praia passa a ter `share` 50 (hoje é 100 ou 75), para as zonas novas terem espaço. A Comum dos outros biomas fica como está.

## As decorações novas

Os tipos novos, _a revisar_ (os nomes no código, a zona e o que é). O desenho final sai da prévia da [fase 02](02-decoration-preview.md).

| Tipo | Zona | O que é |
| --- | --- | --- |
| `giant_mushroom` | Cogumelal | O cogumelo do tamanho de uma árvore, em 4 variantes (aprovado e no jogo desde a fase 01, linha 79) |
| `red_fruit_tree` | Pomar silvestre | A árvore da Planície (`tree`) com frutas vermelhas na copa |
| `yellow_fruit_tree` | Pomar silvestre | A mesma árvore, com frutas amarelas |
| `pink_blossom_tree` | Pomar silvestre | A árvore em flor, com a copa rosa-clara |
| `fallen_fruit` | Pomar silvestre | Frutas caídas no chão |
| `cattail` | Brejo | Taboa, o caule alto com a espiga marrom |
| `reeds` | Brejo | Juncos em tufo |
| `mud_puddle` | Brejo | Poça de lama com água por cima |
| `moss_carpet` | Musgal | Tapete de musgo alto no chão |
| `mossy_boulder` | Musgal | Pedra grande coberta de musgo |
| `heather` | Urzal | Urze, um arbusto baixo de flores roxas |
| `burrow` | Tocas | O buraco no chão (pequeno e médio): a terra cavada em volta, a parede de trás à vista com a grama caindo para dentro e o fundo escuro |
| `burrow_mound` | Tocas | O monte de terra (pequeno e médio), do exemplo do dono: o cone de terra claro à esquerda, a boca em arco, o chão claro na frente e o tufo de grama no alto |
| `dirt_mound` | Tocas | Montinho de terra cavada |
| `crystal` | Cristais | Cristal claro saindo da pedra, que brilha um pouco |
| `ground_crack` | Fendas | Fenda funda no chão de pedra |
| `rock_nest` | Ninhal | Ninho de galhos sobre a pedra |
| `fallen_feathers` | Ninhal | Penas caídas |
| `ribcage` | Ossada | A costela de um bicho grande, meio enterrada |
| `bones` | Ossada | Ossos soltos na areia |
| `snow_birch` | Bétulas nevadas | A bétula com neve nos galhos |
| `coral` | Recife | Coral raso e colorido, visto pela água |
| `deep_coral` | Recife fundo | Coral grande, mais escuro, visto pela água |
| `lily_pad` | Nenúfares | Vitória-régia, às vezes com flor |
| `wreck_plank`, `wreck_crate`, `barrel`, `broken_mast` | Naufrágio | Os destroços espalhados (fase 05) |

Também passam pela prévia as peças soltas novas: as duas tocas grandes das Tocas (`big_burrow`, o buraco grande, e `big_burrow_mound`, o monte grande; elas bloqueiam o caminho como as pedras gigantes e o servidor as põe nos hexágonos das Tocas, pedido do dono na rodada 2, que quis as duas versões), o casco do Naufrágio (fase 05) e as pedras gigantes do mar (fase 06).

## Fora do escopo

- Os biomas Oásis e Mangue (`oasis` e `mangrove` no roadmap) e a Salina.
- Mudar a cor do chão, a música, os vagalumes ou a luz da noite por zona.
- A zona nas equipes dos Domadores NPC e no Ecobeast posto pelo debug.
- Mexer nas receitas das zonas de hoje.

## Pré-requisitos

- [biome-zones](../biome-zones/): as zonas, as receitas e a ferramenta Zona.
- [nature-variety](../nature-variety/), [sea-life](../sea-life/), [glacier](../glacier/), [volcano](../volcano/): os scripts da arte e as receitas de hoje.
- [giant-rocks](../giant-rocks/), [prop-depth-blocks](../prop-depth-blocks/): as peças que bloqueiam.
- [map-realism](../map-realism/), [coast-rivers](../coast-rivers/): o clima, os lagos e os rios do mapa sorteado.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-zones-current-art](01-zones-current-art.md) | As 16 zonas que usam a arte de hoje, com o Pico nevado no alto da Montanha | concluída (falta o dono conferir no jogo) |
| 2 | [02-decoration-preview](02-decoration-preview.md) | A prévia de todas as decorações e peças novas, até o dono aprovar cada uma | concluída |
| 3 | [03-decoration-art](03-decoration-art.md) | As decorações aprovadas na folha do jogo e como peças soltas no F2 | concluída (falta o dono conferir no F2 e no jogo) |
| 4 | [04-zones-new-art](04-zones-new-art.md) | As 12 zonas com as decorações novas, com o Brejo na beira da água e o Recife fora do frio | concluída (falta o dono conferir no jogo) |
| 5 | [05-shipwreck](05-shipwreck.md) | O Naufrágio: o casco, os destroços e a mancha rara na costa | concluída (falta o dono conferir no F2 e em Explorar) |
| 6 | [06-sea-rocks-and-lilies](06-sea-rocks-and-lilies.md) | As pedras gigantes no Rochedo da Água profunda e os Nenúfares nos lagos | concluída (falta o dono conferir no F2 e em Explorar) |

As fases 03 a 06 só começam com a prévia das decorações delas aprovada na fase 02.
