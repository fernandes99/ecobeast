# 01. As zonas com a arte de hoje

- **Status:** concluída (conferida pelo dono em 2026-12-12)
- **Depende de:** [biome-zones](../biome-zones/), [glacier](../glacier/), [volcano](../volcano/)

## Contexto

Ver o [README](README.md#contexto). Esta fase põe as 16 zonas que só usam as 78 decorações de hoje. Ela não precisa da prévia da [fase 02](02-decoration-preview.md), porque nenhuma arte é nova.

## Escopo

- As 16 zonas no catálogo e as receitas delas.
- O Pico nevado no alto da Montanha, no mapa sorteado.
- O `share` da Comum da Montanha, da Geleira, do Vulcão e da Praia.
- Quem nasce mais em cada zona, com a lista aprovada pelo dono.

## Fora do escopo

- As zonas com decoração nova (fases 04 a 06).

## Requisitos

- **RF-01:** A migration `more_zones` insere as zonas da fase 01 da [tabela do README](README.md#as-zonas), com os ids seguintes ao maior de hoje (41 em diante), e muda o `share` das Comuns: Montanha (5), Geleira (35), Vulcão (38) e Praia (10) para 50. O seed (`biome_zones.json`) não é editado: é só a foto da carga inicial.
- **RF-02:** `HexDecorations.RECIPES` ganha as receitas abaixo (tipo, chance, mínimo, máximo; _a revisar_):

| Zona | Receita |
| --- | --- |
| `boreal_mushrooms` | `mushrooms` 0,8 2–4 · `stump` 0,3 1–1 · `log` 0,2 1–1 · `pine` 0,2 1–1 · `mossy_rock` 0,1 1–1 · `fern` 0,3 1–2 |
| `boreal_birches` | `birch` 0,8 2–3 · `fallen_branch` 0,2 1–1 · `fern` 0,3 1–2 · `mushrooms` 0,1 1–1 |
| `boreal_deadfall` | `pine` 0,2 1–1 · `log` 0,6 1–2 · `stump` 0,5 1–2 · `fallen_branch` 0,5 1–1 · `fern` 0,2 1–1 · `mushrooms` 0,2 1–1 |
| `hill_grass` | `tall_grass` 0,8 2–4 · `dry_tuft` 0,4 1–2 · `clover` 0,2 1–1 · `yellow_flowers` 0,2 1–1 |
| `stone_moss` | `mossy_rock` 0,3 1–1 · `lichen_rock` 0,5 1–1 · `slab` 0,2 1–1 · `moss` 0,8 2–3 · `fern` 0,1 1–1 |
| `mountain_lichen` | `brown_rock` 0,2 1–1 · `lichen_rock` 0,5 1–1 · `slab` 0,2 1–1 · `moss` 0,4 1–2 |
| `mountain_snowcap` | `snow_rock` 0,5 1–2 · `brown_rock` 0,1 1–1 · `ice_shards` 0,1 1–1 · `snow_tuft` 0,3 1–2 |
| `desert_sandstone` | `sand_rock` 0,6 1–2 · `pebbles` 0,4 1–2 · `dry_tuft` 0,2 1–1 |
| `snow_berries` | `snow_pine` 0,2 1–1 · `winter_berry` 0,8 1–3 · `snow_bush` 0,3 1–1 · `snow_tuft` 0,3 1–2 |
| `beach_rocks` | `beach_rock` 0,8 1–3 · `pebbles` 0,3 1–2 · `shells` 0,2 1–1 · `starfish` 0,1 1–1 |
| `beach_scrub` | `young_palm` 0,05 1–1 · `dune_grass` 0,8 2–3 · `dry_tuft` 0,3 1–2 · `shells` 0,1 1–1 |
| `glacier_cracks` | `ice_crack` 0,8 1–2 · `ice_chips` 0,3 1–2 |
| `glacier_shards` | `ice_shards` 0,6 1–2 · `ice_chips` 0,3 1–2 · `snow_drift` 0,2 1–1 |
| `volcano_vents` | `fumarole` 0,5 1–2 · `ash_patch` 0,4 1–1 · `basalt_pebbles` 0,3 1–2 |
| `volcano_burnt` | `burnt_tree` 0,6 1–2 · `ash_patch` 0,5 1–1 · `basalt_pebbles` 0,2 1–1 |
| `volcano_obsidian` | `obsidian` 0,6 1–2 · `basalt_pebbles` 0,4 1–2 |

Em cada receita, as decorações maiores vêm antes, como nas de hoje.

- **RF-03:** O Pico nevado não vira faixa. Uma função de domínio, `isSnowcap(tile, climate)`, diz se um hexágono é de Montanha com altura 10 (o miolo do maciço) num mapa que não é de clima Quente. Em `assignZones`, esses hexágonos ficam no `mountain_snowcap`, antes das faixas, e as faixas da Montanha dividem o resto. Um mapa sem Montanha, ou de clima Quente, não tem Pico nevado. A zona só entra se existir no catálogo.
- **RF-03b:** O gerador passa a devolver o clima do mapa (`GeneratedMap.climate`), e os três lugares que chamam `assignZones` (a entrada em Explorar, o gerador do F2 e a apresentação do mapa sorteado) o passam para ela.
- **RF-03c:** `placeGiantRocks` usa `isSnowcap`: no Pico nevado, a pedra sorteada é uma das com neve (136 a 138), como na Neve.
- **RF-04:** Com `share` 0, o Pico nevado não entra nas faixas, como o Lago. O `share` dele fica 0 no catálogo, e a parte dele sai da altura.
- **RF-05:** Para cada zona nova, quem implementa lê `species_biomes` do bioma dela e propõe ao dono 1 ou 2 Ecobeasts mais comuns ali (`rate_percent` 150 a 200), só entre os que já nascem no bioma. A migration grava a lista só depois do ok do dono, cada linha só se a espécie existir. Uma zona sem candidato bom fica sem exceção.
- **RF-07:** O Cogumelal ganha o cogumelo gigante (`giant_mushroom`), pedido pelo dono durante a fase e aprovado numa prévia: do tamanho de uma árvore, o talo claro com o bulbo no pé e o chapéu em cúpula com a lamela por baixo, em 4 variantes (vermelho de bolinhas brancas com a saia, sozinho; marrom em dupla; creme em dupla; vermelho em dupla, com a saia). Ele é a linha 79 de `decorations.png`, a primeira do `make_zones.py` (que a fase 02 continua), ocupa 16 px no chão (`KIND_RADIUS`), não balança com o vento e só entra na receita do Cogumelal, com chance 0,2 e 1 por hexágono.
- **RF-06:** A ferramenta Zona do F2 lista as zonas novas sem mudança de código, pelo catálogo, e o F1 (aba Biomas) mostra as receitas delas.

## Critérios de aceite

- [x] `GET /v1/catalog` traz as 16 zonas, e o jogo abre sem erro do `CatalogValidator`.
- [x] Em 5 seeds com Montanha e clima Frio ou Temperado, todo hexágono de Montanha com altura 10 está no Pico nevado, e nenhum outro tem a zona; em seeds de clima Quente, nenhum.
- [x] As pedras gigantes no Pico nevado são as com neve.
- [x] As 7 paisagens da apresentação do mapa sorteado abrem sem erro, e uma foto de cada vai ao dono.
- [x] Em 5 seeds, cada zona com `share` acima de 0 fica com a parte dela no bioma, a até 1 hexágono da conta exata.
- [x] O mapa de uma seed tem o mesmo bioma, a mesma altura, a mesma água e as mesmas pontes de antes, hexágono por hexágono.
- [x] Uma foto com as 16 zonas lado a lado, no chão do bioma de cada uma, mostra cada zona com a cara da receita.
- [x] Nenhum hexágono pintado numa ilha muda de zona.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e a suíte e2e passam, e `godot --headless --path client --quit-after 30` sobe sem erro de script.

## Desenho técnico

- `server/prisma/migrations/<data>_more_zones/migration.sql` à mão, em LF, e `prisma migrate deploy` (ver as migrations da [biome-zones](../biome-zones/)). Atualizar a sequência de `biome_zones` no fim.
- `server/src/domain/exploration/map-zones.ts`: o Pico nevado pela altura, como uma zona especial ao lado de `LAKE_ZONES`; testes em `map-zones.spec.ts`.
- `server/src/domain/exploration/map-generator.ts`: o clima em `GeneratedMap`; `map-rocks.ts`: as pedras com neve no Pico nevado.
- `server/src/exploration/exploration.service.ts`, `explore-intro.service.ts` e `server/src/editor/map-generator.controller.ts`: o clima na chamada.
- `res://ui/components/hex_decorations.gd`: as receitas.
- `.specs/game-data/architecture.md`, se a lista de zonas estiver lá.

## Tarefas

- [x] A migration com as zonas e as Comuns.
- [x] As receitas no `HexDecorations`.
- [x] O Pico nevado no `assignZones`, com os testes.
- [x] A proposta de quem nasce mais em cada zona, o ok do dono e a migration.
- [x] A foto das 16 zonas e a conferência no jogo.

## Resultado da verificação

Em 2026-12-12:

- **Servidor:** `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` passam. Com a suíte inteira em paralelo e a máquina ocupada, 2 ou 3 testes de mapa (`a Colina fica de 5% a 15%`, `separa o Coqueiral`, `divide as águas`) às vezes passam dos 5 s; sozinhos levam cerca de 2 s.
- **O Pico nevado:** em 5 seeds de clima Frio, todo hexágono de Montanha com altura 10 está no Pico nevado e nenhum outro; no clima Quente, nenhum. As pedras gigantes nele são as com neve. A regra mora em `server/src/domain/exploration/map-snowcap.ts` (`isSnowcap`), fora do gerador, porque o `map-rocks.ts` não pode importar o gerador.
- **As impressões de mapa:** 6 impressões de `map-volcano.spec.ts` e `map-glacier.spec.ts` mudaram. Com o Pico nevado desligado nas pedras, as antigas batiam todas: só o tipo das pedras no alto mudou, e o terreno é o mesmo.
- **O clima:** não aparece na resposta de Explorar nem na da apresentação (asserção nos e2e, vista falhar antes).
- **O catálogo:** `GET /v1/catalog` traz as zonas 41 a 56 e as 26 exceções aprovadas pelo dono; o Musgal de pedra ficou sem exceção.
- **As fotos:** as 16 zonas lado a lado, desenhadas pelo `HexMapView` numa cena temporária, cada uma ao lado da Comum do bioma, e as 7 paisagens da apresentação com as zonas novas, mandadas ao dono no chat. A ferramenta Zona do F2 lê as zonas do catálogo (`zone_panel.gd`), então lista as novas sem código novo.
- **Falta o dono:** ver as zonas no jogo, o Pico nevado num mapa com Montanha (ele só muda as decorações, não a cor do chão) e as zonas pintadas pelo F2 numa ilha.
- **O cogumelo gigante (RF-07):** o `make_zones.py` escreve a linha 79, e as linhas 0 a 78 ficaram iguais às de antes, pixel por pixel; rodar duas vezes dá a mesma folha, igual à prévia aprovada. Numa foto do Cogumelal ao lado da Boreal comum, ele aparece só no Cogumelal, no tamanho dos pinheiros.
