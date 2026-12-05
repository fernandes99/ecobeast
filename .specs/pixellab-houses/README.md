# pixellab-houses

As casas da vila geradas pelo PixelLab, uma por vez, para o dono validar o estilo e o [guia de estilo da cidade](../town-art/style-guide.md).

## Contexto

Em 2026-12-04, o dono mostrou as casas de um tileset pago e pediu para gerar casas parecidas pelo PixelLab, uma por vez, testando no F2 se o guia de estilo está certo. A descrição do estilo mandada ao PixelLab:

- vista de frente, um pouco de cima, sem parede lateral;
- reboco creme com moldura de madeira laranja-amarronzada (vigas nos cantos, viga sob o beiral, rodapé);
- porta de tábuas em arco com a maçaneta dourada, janelas de 4 vidros ciano com o brilho;
- telhado de placas retangulares em fileiras desencontradas, cada placa num tom sorteado, com os remates dourados na cumeeira;
- contorno de 1 px no tom mais escuro de cada material, nunca preto; sem degradê nem anti-serrilhado; fundo transparente.

## Decisões

Escolhas de Claude (corrigíveis; ao mudar uma, atualize aqui e na fase):

| Decisão | Motivo |
| --- | --- |
| A partir da fase 02, gerar pelo objeto de 1 direção (`create_1_direction_object`, o "normal" do site), vista `top-down`, no lugar do Pro Flash da fase 01 | O dono preferiu o resultado dele; 10 gerações até 128 px e 15 de 129 a 170, com 4 candidatos |
| A tela segue o tamanho da construção: 96×96 para a casinha, 112 a 128 para a casa e os prédios comuns, 160 para o sobrado e a Arena | Dá artes de 84 a 150 px de largura, na escala das casas do jogo |
| A partir da fase 06, a vista é a de cima, aprovada pelo dono pela `big_house`: "steep three-quarter top-down view, looking down at about 45 degrees, perfectly front-facing and symmetric (NOT isometric, NOT rotated, no side walls). The roof is seen mostly from above and is the biggest part of the house: it fills the top 60% of the sprite, with the ridge running straight back away from the viewer, both roof slopes visible as two big slanted planes, and a triangular gable on the front. Below the roof only a short front wall is visible." | A vista baixa das fases 01 a 05 mostrava pouco o telhado; o `high top-down` do `create_map_object` sai isométrico |
| Só o texto vai ao PixelLab, sem a imagem do tileset | O tileset é pago, e a licença dele pode não permitir |
| As construções de teste entram como peças soltas, com os candidatos como variantes e "(teste)" no nome (as casas em Casas, o Refúgio, a Loja e a Arena em Prédios) | O dono confere no F2 antes de decidir o estilo |

## Fases

1. [01-test-cottage.md](01-test-cottage.md): a primeira casa baixa de teste (em andamento).
2. [02-site-houses.md](02-site-houses.md): as 4 casas que o dono gerou no site (em andamento).
3. [03-key-buildings.md](03-key-buildings.md): o Refúgio e a Loja, 4 variantes cada (em andamento).
4. [04-arena.md](04-arena.md): a Arena, 2 variantes (em andamento).
5. [05-house-sizes.md](05-house-sizes.md): a casa pequena, a cabana de pescador e o sobrado, 4 variantes cada (em andamento).
6. [06-steep-view.md](06-steep-view.md): a vista de cima, com as casas de 3 tamanhos e o Refúgio e a Loja (em andamento).
7. [07-steep-arena.md](07-steep-arena.md): a Arena na vista de cima, 4 variantes (em andamento).
8. [08-steep-shop.md](08-steep-shop.md): mais 4 Lojas na vista de cima, as variantes 3 a 6 da peça 207 (em andamento).
