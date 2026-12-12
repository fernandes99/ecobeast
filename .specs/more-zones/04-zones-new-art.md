# 04. As zonas com as decorações novas

- **Status:** concluída em 2026-12-12 (falta o dono conferir no jogo e as fotos das 7 paisagens, depois de reiniciar o servidor)
- **Depende de:** [01-zones-current-art](01-zones-current-art.md), [03-decoration-art](03-decoration-art.md), [map-realism](../map-realism/), [coast-rivers](../coast-rivers/)

## Contexto

Ver o [README](README.md#contexto). Com as decorações aprovadas no jogo, entram as 12 zonas que as usam: o Pomar silvestre, o Brejo, o Musgal, o Urzal, as Tocas, os Cristais, as Fendas, o Ninhal, a Ossada, as Bétulas nevadas, o Recife e o Recife fundo.

## Escopo

- As 12 zonas no catálogo e as receitas delas.
- O Brejo na beira dos lagos e rios.
- O Recife fora dos mapas de clima Frio.
- Quem nasce mais em cada zona, com a lista aprovada pelo dono.

## Fora do escopo

- O Naufrágio (fase 05), as pedras do mar e os Nenúfares (fase 06).

## Requisitos

- **RF-01:** A migration `more_zones_art` insere as zonas da fase 04 da [tabela do README](README.md#as-zonas), com os ids seguintes ao maior de hoje.
- **RF-02:** `HexDecorations.RECIPES` ganha a receita de cada zona, feita na prévia da [fase 02](02-decoration-preview.md) e aprovada pelo dono junto com a cena da zona. Uma receita leva os tipos novos da zona e tipos de hoje do bioma, com as decorações maiores antes.
- **RF-03:** O Brejo não vira faixa. Em `assignZones`, os hexágonos de Planície a até 2 hexágonos de um lago ou de um rio (`inland`) são os candidatos, e os de ruído mais baixo entre eles, até a metade, ficam no `temperate_marsh` (_a revisar_), antes das faixas. Um mapa sem lago nem rio não tem Brejo.
- **RF-04:** O Recife e o Recife fundo não entram nas faixas de um mapa de clima Frio. O clima chega a `assignZones` pelo RF-03b da [fase 01](01-zones-current-art.md), e as faixas do bioma se dividem entre as outras zonas.
- **RF-05:** As zonas de água (Recife e Recife fundo) só entram nas faixas do mar. A água doce continua toda no Lago, como hoje.
- **RF-06:** Para cada zona nova, quem nasce mais nela segue o RF-05 da [fase 01](01-zones-current-art.md): a proposta, o ok do dono e só então a migration.

## Decisões da implementação

- **As migrations:** `more_zones_art` (as zonas 57 a 68) e `more_zones_art_spawns` (quem nasce mais), separadas como na fase 01.
- **O Brejo:** `MARSH_ZONE` em `map-zones.ts`, com os hexágonos de Planície a até `MARSH_REACH` (2) da água de `inland` e a parte `MARSH_SHARE` (0,5) de ruído mais baixo, antes das faixas; as faixas da Planície dividem o resto.
- **Os recifes:** `WARM_ONLY_ZONES` tira o Recife e o Recife fundo das faixas quando o clima é Frio; as outras zonas da água dividem o mar.
- **Quem nasce mais**, aprovado pelo dono em 2026-12-12 (200% e 150%): Pomar silvestre, Puffcoo e Bumbit; Brejo, Nectoad e Nilu; Musgal, Seedlet e Nectoad; Urzal, Hopling e Budflit; Tocas, Clod e Snekit; Cristais, Glimshell e Kidzen; Fendas, Snelt e Crag; Ninhal, Galecrest; Ossada, Sandlurk e Snekit; Bétulas nevadas, Hushling e Fuzzap; Recife, Tidebud e Nilu; Recife fundo, Kelpcoil e Nilgar.
- **As fotos:** as 12 zonas lado a lado, desenhadas pelo `HexMapView` numa cena temporária, foram ao dono. As paisagens da apresentação ficam para depois de o servidor no ar recarregar o `map-zones.ts`; rodando o gerador direto, o Brejo aparece em todas as paisagens com rio ou lago e o Recife some nas duas de clima Frio.
- **As tocas grandes** (`big_burrow` e `big_burrow_mound`) não tinham fase; foram para a [fase 05](05-shipwreck.md), com o `placeZoneProps` do casco.

## Critérios de aceite

- [x] `GET /v1/catalog` traz as 12 zonas, e o jogo abre sem erro do `CatalogValidator`.
- [x] Em 5 seeds com lago ou rio, todo hexágono de Brejo é de Planície e fica a até 2 hexágonos de água doce.
- [x] Em 5 seeds de clima Frio, nenhum hexágono tem o Recife nem o Recife fundo, e em 5 de clima Quente ou Úmido com mar, os dois aparecem.
- [x] Nenhum lago nem rio tem o Recife.
- [x] O mapa de uma seed tem o mesmo terreno de antes, hexágono por hexágono.
- [x] Uma foto das 12 zonas lado a lado bate com as cenas aprovadas na fase 02.
- [ ] As 7 paisagens da apresentação do mapa sorteado abrem sem erro, e uma foto de cada vai ao dono.
- [ ] `npm run lint`, `npm run typecheck`, `npm test` e a suíte e2e passam, e `godot --headless --path client --quit-after 30` sobe sem erro de script.

## Desenho técnico

- `server/prisma/migrations/<data>_more_zones_art/migration.sql`.
- `server/src/domain/exploration/map-zones.ts`: o Brejo pela distância à água doce e o clima nas faixas; testes em `map-zones.spec.ts`. O clima já chega a `assignZones` pela fase 01.
- `res://ui/components/hex_decorations.gd`: as receitas.

## Tarefas

- [x] A migration com as zonas.
- [x] As receitas aprovadas no `HexDecorations`.
- [x] O Brejo e o clima no `assignZones`, com os testes.
- [x] A proposta de quem nasce mais em cada zona, o ok do dono e a migration.
- [ ] A foto das 12 zonas e a conferência no jogo.
