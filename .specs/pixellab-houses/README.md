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
| Gerar pelo Pro Flash (`create_object_pro_flash`), uma direção, vista *low top-down* | Aceita a lista de cores exata e uma imagem de estilo; 5 gerações até 96 px |
| Tela de 96×96 para a casa baixa e 128×128 para a de frontão | É o tamanho das casas do jogo (96 a 131 px de largura) |
| Só o texto vai ao PixelLab, sem a imagem do tileset | O tileset é pago, e a licença dele pode não permitir |
| As casas de teste entram como peças soltas da categoria Casas, uma variante, com "(teste)" no nome | O dono confere no F2 antes de decidir o estilo |

## Fases

1. [01-test-cottage.md](01-test-cottage.md): a primeira casa baixa de teste (em andamento).
2. [02-site-houses.md](02-site-houses.md): as 4 casas que o dono gerou no site (em andamento).
3. [03-key-buildings.md](03-key-buildings.md): o Refúgio e a Loja, 4 variantes cada (em andamento).
4. [04-arena.md](04-arena.md): a Arena, 2 variantes (em andamento).
