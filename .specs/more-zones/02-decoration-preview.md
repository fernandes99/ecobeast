# 02. A prévia das decorações novas

- **Status:** concluída em 2026-12-12 (as 7 rodadas aprovadas pelo dono)
- **Depende de:** [nature-variety](../nature-variety/) (o traço das decorações)

## Contexto

Ver o [README](README.md#contexto). O dono quer ver todas as decorações novas e validar antes de elas entrarem no jogo. Esta fase só desenha e mostra: nada entra na folha do jogo, nas receitas nem no catálogo.

## Escopo

- O script que desenha os tipos novos da [tabela do README](README.md#as-decorações-novas).
- A arte das peças soltas novas: o casco do Naufrágio (fase 05) e as pedras gigantes do mar (fase 06).
- As prévias mandadas ao dono no chat, e as rodadas de ajuste até ele aprovar.

## Fora do escopo

- Gravar a arte em `decorations.png` ou nas folhas das peças (fase 03 em diante).

## Requisitos

- **RF-01:** `res://assets/terrain/make_zones.py` (Python com Pillow) desenha os tipos novos com o traço das decorações de hoje: o contorno, a luz de cima à esquerda, a sombra (12, 26, 18, 72), 4 variantes por tipo e a célula de 48×64 com o pé no ponto (24, 60). Ele reaproveita as funções de `make_nature.py` (`tree`, `blob`, `trunk`, `facet_rock`, `blades` e as outras) em vez de copiar.
- **RF-02:** Com `--preview <pasta>`, o script não toca em `decorations.png` e grava, na pasta dada (fora do repositório):
  - uma folha por grupo de zona, com as 4 variantes de cada tipo ampliadas 4 vezes pelo vizinho mais próximo, sobre o chão do bioma, e o nome do tipo embaixo;
  - uma cena de cada zona: 7 hexágonos do chão do bioma com as decorações sorteadas pela receita proposta da zona, ao lado de um hexágono da Comum do mesmo bioma, para comparar.
- **RF-03:** As árvores com fruta (`red_fruit_tree`, `yellow_fruit_tree`) e a árvore em flor (`pink_blossom_tree`) partem das 4 variantes da `tree` de hoje, lidas da linha 0 de `decorations.png` (a arte dela não tem script), com as frutas ou as flores pintadas por cima da copa. A forma da copa fica a mesma, para o Pomar silvestre parecer a Planície.
- **RF-04:** O casco do Naufrágio e as pedras gigantes do mar são desenhados no tamanho de peça solta, como as pedras da [giant-rocks](../giant-rocks/), e vão na prévia com uma régua do tamanho do Domador ao lado. O casco é desenhado virado para um lado, para o espelho o virar para o outro.
- **RF-05:** As prévias vão para o dono em rodadas, um grupo por vez, nesta ordem: Planície (Pomar e Brejo), Boreal e Colina, Pedra e Montanha, Deserto e Neve, água (Recife, Recife fundo, Nenúfares), Naufrágio, pedras do mar. Cada rodada espera a resposta do dono antes da seguinte.
- **RF-06:** O dono aprova, pede ajuste ou recusa cada tipo. Um tipo recusado sai da tabela do README, e a receita da zona dele é refeita sem ele; uma zona que perde toda a arte nova volta para a conversa com o dono.
- **RF-07:** A tabela abaixo guarda o resultado, tipo por tipo, com a data do ok.

| Tipo | Situação |
| --- | --- |
| `giant_mushroom` | aprovado em 2026-12-12, já no jogo pela fase 01 (linha 79) |
| `red_fruit_tree` | aprovado em 2026-12-12 (rodada 1) |
| `yellow_fruit_tree` | aprovado em 2026-12-12 (rodada 1) |
| `pink_blossom_tree` | aprovado em 2026-12-12 (rodada 1) |
| `fallen_fruit` | aprovado em 2026-12-12 (rodada 1) |
| `cattail` | aprovado em 2026-12-12 (rodada 1) |
| `reeds` | aprovado em 2026-12-12 (rodada 1) |
| `mud_puddle` | aprovado em 2026-12-12 (rodada 1) |
| Receitas do Pomar silvestre e do Brejo | aprovadas em 2026-12-12, como estão em `ROUNDS` do `make_zones.py` |
| `moss_carpet` | aprovado em 2026-12-12 (rodada 2) |
| `mossy_boulder` | aprovado em 2026-12-12 (rodada 2) |
| `heather` | aprovado em 2026-12-12 (rodada 2) |
| `dirt_mound` | aprovado em 2026-12-12 (rodada 2) |
| `burrow`, `burrow_mound`, `big_burrow` e `big_burrow_mound` | aprovados em 2026-12-12 (rodada 2), depois de duas rodadas de ajuste: o barranco de grama foi recusado, e o dono quis o buraco no chão com grama caindo para dentro e o monte de terra do exemplo dele, as duas versões; as grandes são peças soltas que bloqueiam |
| Receitas do Musgal, do Urzal e das Tocas | aprovadas em 2026-12-12, como estão em `ROUNDS` do `make_zones.py` |
| `crystal` | aprovado em 2026-12-12 (rodada 3) |
| `ground_crack` | aprovado em 2026-12-12 (rodada 3) |
| `rock_nest` | aprovado em 2026-12-12 (rodada 3) |
| `fallen_feathers` | aprovado em 2026-12-12 (rodada 3) |
| Receitas dos Cristais, das Fendas e do Ninhal | aprovadas em 2026-12-12, como estão em `ROUNDS` do `make_zones.py` |
| `ribcage` | aprovado em 2026-12-12 (rodada 4) |
| `bones` | aprovado em 2026-12-12 (rodada 4) |
| `snow_birch` | aprovado em 2026-12-12 (rodada 4) |
| Receitas da Ossada e das Bétulas nevadas | aprovadas em 2026-12-12, como estão em `ROUNDS` do `make_zones.py` |
| `coral` | aprovado em 2026-12-12 (rodada 5) |
| `deep_coral` | aprovado em 2026-12-12 (rodada 5) |
| `lily_pad` | aprovado em 2026-12-12 (rodada 5) |
| Receitas do Recife, do Recife fundo e dos Nenúfares | aprovadas em 2026-12-12, como estão em `ROUNDS` do `make_zones.py` (o coral, o coral fundo e o nenúfar com raio menor, 11, 13 e 10, para caberem no hexágono) |
| `wreck_plank` | aprovado em 2026-12-12 (rodada 6) |
| `wreck_crate` | aprovado em 2026-12-12 (rodada 6) |
| `barrel` | aprovado em 2026-12-12 (rodada 6) |
| `broken_mast` | aprovado em 2026-12-12 (rodada 6) |
| `wreck_hull` (o casco, peça solta) | aprovado em 2026-12-12 (rodada 6), em 2 variantes: o casco encalhado e a proa enterrada; o dono pediu tirar o banco de areia de baixo (fica só a sombra, a madeira molhada e algas, conchas e uma estrela-do-mar na beira), arredondar o barril deitado e refazer a ponta quebrada da proa, que pareciam cortados |
| Receita do Naufrágio | aprovada em 2026-12-12, como está em `ROUNDS` do `make_zones.py` |
| `sea_column`, `sea_arch` e `sea_boulders` (as pedras gigantes do mar, peças soltas) | aprovadas em 2026-12-12 (rodada 7): a coluna alta (2 variantes), o arco (só as pernas bloqueiam) e o grupo de pedras, na pedra cinza-azulada molhada, com marcas de ave no alto, algas e cracas perto da água, a parte de baixo afundada na cor da água funda e a espuma ondulada na beira |
| Receita do Rochedo da Água profunda | aprovada em 2026-12-12, com o `sea_stack` e o `sea_rock` em 0,25, como está em `ROUNDS` do `make_zones.py` |

## Critérios de aceite

- [x] Todo tipo novo e toda peça nova do README tem um ok do dono, um ajuste feito e aprovado ou uma recusa anotada na tabela.
- [x] Rodar `make_zones.py --preview` duas vezes dá as mesmas imagens.
- [x] `decorations.png` não muda nesta fase.

## Desenho técnico

- `res://assets/terrain/make_zones.py`, importando de `make_nature.py` (e de `make_sea.py` para a água e do `Rock` de `assets/props/make_giant_rocks.py` para as pedras do mar).
- As peças soltas (as tocas grandes, o casco e as pedras do mar) ficam em `ROUNDS` como funções de uma semente que devolvem a imagem; o `--preview` as põe na cena da zona e, nas rodadas com `big`, numa folha com o Domador ao lado (`rodadaN_pecas.png`).
- No `--preview`, o chão do lago é o da Água rasa (`SURFACE_OF`), porque o `lshallow` é a lava rasa.
- As prévias numa pasta temporária, mandadas pelo chat; só o script e esta spec entram no commit.

## Tarefas

- [x] O script com o modo `--preview`.
- [x] As 7 rodadas de prévia, com os ajustes.
- [x] A tabela de resultado preenchida.
