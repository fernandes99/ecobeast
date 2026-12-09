# 03 — As linhas de Explorar em pedaços

O mapa de Explorar e o de Liora passam a montar cada linha em pedaços de 16 colunas, como o F2 já faz, e o Godot deixa de desenhar os pedaços fora da tela.

## Por quê

Fora do editor, o `HexMapView` tem `chunk_columns = 0`: cada linha é um nó de terreno e 6 de decoração da largura do mapa inteiro. O Godot descarta um nó só quando ele todo está fora da tela, e uma linha que atravessa a ilha está sempre dentro dela. Assim, toda linha perto da tela manda todos os hexágonos dela para a placa de vídeo, a cada quadro.

## O que muda

- `HexMapView.EXPLORE_CHUNK_COLUMNS := 16`, posto pela `ExplorationScreen` no `_map_view.chunk_columns` antes do `set_map`. O F2 segue com o `CHUNK_COLUMNS` dele.
- A apresentação do mapa sorteado (`explore_intro`) usa o mesmo valor.
- Nada mais muda: a ordem entre os pedaços de uma linha, os atores entre as faixas e a montagem só das linhas perto da tela já valem com pedaços desde o F2.

## Conferir

- O jogo roda sem erro de script.
- Em Explorar e em Liora, o mapa fica igual ao de antes: as árvores que passam da borda de um pedaço, as pontes, as cercas, os atores andando entre as faixas, a cor das ações nas ilhas e a janela em volta do Domador.
- Na placa da fase 2, as chamadas de desenho e o tempo da placa de vídeo caem, mais numa ilha larga como Liora.
