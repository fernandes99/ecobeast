# 05. O Naufrágio

- **Status:** concluída em 2026-12-12 (falta o dono conferir no F2 e em Explorar)
- **Depende de:** [03-decoration-art](03-decoration-art.md), [giant-rocks](../giant-rocks/), [prop-depth-blocks](../prop-depth-blocks/), [beach-life](../beach-life/)

## Contexto

Ver o [README](README.md#contexto). O dono gostou do Naufrágio e pediu capricho: "Naufrágio vamos ter que ir caprichado pra ficar bom". É um lugar só, raro, e não uma faixa repetida pela Praia: um barco encalhado na areia, com os destroços espalhados em volta.

## Escopo

- O casco do barco como peça solta grande, que bloqueia pelo pé.
- A zona `beach_wreck`, com os destroços.
- A mancha do Naufrágio no mapa sorteado.

## Fora do escopo

- Algo para achar dentro do barco (fica para a `rare-buildings` ou a `hidden-items` do roadmap).

## Requisitos

- **RF-01:** O casco, aprovado na prévia da [fase 02](02-decoration-preview.md), vira um tipo de peça solta (`prop_types`) com as 2 variantes aprovadas na prévia (o casco encalhado e a proa enterrada, `wreck_hull` no `make_zones.py`), que ocupa de 2 a 3 hexágonos, com a linha de bloqueio no pé (`prop_type_blocks`) e espelhável. Ele entra na categoria Praia do F2.
- **RF-02:** A migration insere a zona `beach_wreck` (Praia, "Naufrágio", `share` 0), e `HexDecorations.RECIPES` ganha a receita dela com os destroços da fase 03 (`wreck_plank`, `wreck_crate`, `barrel`, `broken_mast`) e os tipos de hoje da Praia (`driftwood`, `shells`), aprovada na cena da fase 02.
- **RF-03:** No mapa sorteado, com a chance `WRECK_CHANCE` por mapa (0,3, _a revisar_) e por um sorteio próprio (`seed ^ WRECK_SALT`), `assignZones` escolhe um hexágono de Praia encostado no mar (não num lago nem num rio) e faz em volta dele uma mancha de 3 a 5 hexágonos de Praia na zona `beach_wreck`, ao lado de `placePatches`.
- **RF-03b:** Um passo novo, `placeZoneProps(tiles, seed, …)`, roda depois de `assignZones` nos três lugares que a chamam e devolve as peças das zonas, que se somam às do gerador. Ele põe o casco no hexágono da mancha do Naufrágio mais perto do mar, como as pedras da [giant-rocks/02](../giant-rocks/02-generated-rocks.md): só se couber sem fechar passagem e sem cair em cima de outra peça nem de uma ponte. Com o mar à esquerda ou à direita, o casco é espelhado para ficar virado para ele; com o mar em cima ou embaixo, o espelho é sorteado. Sem lugar, o mapa fica só com a mancha.
- **RF-03c:** As tocas grandes das Tocas (`big_burrow` e `big_burrow_mound`, aprovadas na rodada 2 da [fase 02](02-decoration-preview.md)) viram dois tipos de peça solta que bloqueiam pelo pé, na categoria Pedras do F2, e o `placeZoneProps` põe uma delas, sorteada, em hexágonos de `hill_burrows` com a chance `BURROW_CHANCE` (0,2, _a revisar_), pelas mesmas regras do casco (sem fechar passagem, sem cair em cima de outra peça nem de uma ponte). Elas eram do README e ficaram sem fase até a fase 04.
- **RF-04:** Os Ecobeasts e os Domadores NPC não nascem nos hexágonos fechados pelo casco ou por uma toca grande: a conta dos hexágonos fechados em `exploration.service.ts` passa a incluir as peças de `placeZoneProps`.
- **RF-05:** O gerador do F2 devolve o casco em `props`, e a ilha nova começa com ele como peça comum, que o dono pode mover ou apagar. Nas ilhas, o dono pinta a zona pela ferramenta Zona e põe o casco pelas Peças.

## Decisões da implementação

- **A arte:** o `make_zones.py` grava, a cada vez que roda, as peças em `client/assets/props/` (`write_props`): `wreck_hull/1.png` (o casco encalhado), `wreck_hull/2.png` (a proa enterrada), `big_burrow/1.png` e `big_burrow_mound/1.png`, iguais às da prévia. O pé é o meio da borda de baixo, como as outras peças.
- **A migration `zone_landmarks`:** a zona 69 (`beach_wreck`, `share` 0) e os tipos 237 (`wreck_hull`, Praia, 2 variantes), 238 (`big_burrow`) e 239 (`big_burrow_mound`), os dois na categoria Pedras, com as linhas do pé em `prop_type_blocks` (a do casco encalhado é a padrão, e a proa enterrada tem a dela, na variante 2).
- **A mancha:** `wreckTiles` em `map-zones.ts`, com `WRECK_CHANCE` (0,3) e o sorteio `seed ^ WRECK_SALT`; o hexágono do meio é de Praia encostado no mar (fora da água de `inland`), e a mancha cresce pela Praia até 3 a 5. Uma Praia pequena demais para 3 fica sem Naufrágio.
- **O casco:** `placeZoneProps` (`map-zone-props.ts`) tenta os hexágonos da mancha do mais perto do mar para o mais longe, cada um com as 2 variantes (a primeira sorteada). O casco pode cobrir Praia ou mar (meio na arrebentação), nunca a ponta de uma ponte, uma peça do gerador nem a chegada, e não tira terra do alcance da chegada (as regras e as funções das pedras gigantes, `fits` e `staysConnected`). Na arte, a proa fica à direita, então a popa vai para o mar, como um barco que encalhou de proa: sem espelho com o mar à esquerda, espelhado com o mar à direita, sorteado com o mar em cima ou embaixo (a menos de 8 pixels do meio).
- **Quantos hexágonos:** o casco encalhado fecha 3 hexágonos, e a proa enterrada fecha 1, porque a proa dela fica no ar e só a popa toca a areia. É menos que os "2 a 3" do RF-01, mas fechar a sombra da proa no ar pararia o Domador longe do barco.
- **O espelho:** o `rockAt` de `map-rocks.ts` passou a espelhar o deslocamento do pé (`dx`) junto com a linha, para uma peça de pé torto como o casco. As pedras de antes têm o pé no meio e não mudam.
- **As tocas grandes (RF-03c):** `BURROW_CHANCE` (0,2) por hexágono das Tocas, uma das duas sorteada e o espelho sorteado. Sem encostar uma na outra, entram em cerca de 14% dos hexágonos das Tocas.
- **Em 100 seeds:** 30 têm o Naufrágio, com manchas de 3 a 5 hexágonos, e as 30 têm o casco. Nos três lugares que chamam `assignZones` (Explorar, a apresentação e o gerador do F2), as peças das zonas se somam às do gerador, e Explorar não põe Ecobeasts nem Domadores nos hexágonos fechados por elas.
- **Os testes:** `map-zone-props.spec.ts`, com litorais montados à mão (gerar um mapa leva 0,4 s) e 4 mapas sorteados de verdade. O teste do Coqueiral (`map-zones.spec.ts`) e o da Colina (`map-generator.spec.ts`), que geram vários mapas, ganharam o limite de 20 s, porque estouravam os 5 s com a suíte inteira.
- **Fotos:** o casco e as tocas grandes em 3 mapas sorteados, desenhados pelo `HexMapView`, foram ao dono.

## Critérios de aceite

- [x] Em 100 seeds com mar e Praia, cerca de 30 têm Naufrágio, com uma mancha de 3 a 5 hexágonos de Praia encostada no mar e o casco nela.
- [x] Nenhum Naufrágio fica num lago ou num rio, e nenhum casco fecha a passagem entre duas partes do mapa.
- [x] O mapa de uma seed tem o mesmo terreno de antes, hexágono por hexágono.
- [ ] Em Explorar, o Domador para no casco pelo pé, e o casco fica na frente ou atrás do Domador pela ordem do pé.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e a suíte e2e passam, e `godot --headless --path client --quit-after 30` sobe sem erro de script.

## Desenho técnico

- `server/src/domain/exploration/map-zone-props.ts` (novo), no molde de `map-rocks.ts`, com `map-zone-props.spec.ts`; a chamada depois de `assignZones` em `exploration.service.ts`, `explore-intro.service.ts` e `map-generator.controller.ts`.
- `server/src/domain/exploration/map-zones.ts`: a mancha, ao lado de `placePatches`.
- A migration da zona e do tipo de peça, e a arte do casco pelo `make_zones.py`.

## Tarefas

- [x] O casco como peça, com o bloqueio.
- [x] A zona e a receita.
- [x] A mancha e o casco no gerador, com os testes.
- [ ] A conferência no F2 e em Explorar.
