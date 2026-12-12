# more-zones 01: plano de implementação

> **Para quem executa:** use superpowers:subagent-driven-development ou superpowers:executing-plans, tarefa por tarefa. Os passos usam caixas (`- [ ]`).

**Objetivo:** as 16 zonas que usam a arte de hoje, com o Pico nevado no miolo da Montanha.

**Arquitetura:** o clima sai do gerador (`GeneratedMap.climate`) e chega a `assignZones` e a `placeGiantRocks`. Uma regra de domínio, `isSnowcap`, decide o Pico nevado nos dois. As zonas entram no banco por uma migration à mão, e as receitas de plantas no cliente.

**Stack:** NestJS, Prisma e vitest no servidor; Godot 4.7 e GDScript no cliente.

**Spec:** [01-zones-current-art.md](01-zones-current-art.md) e o [README](README.md).

## Restrições globais

- Textos do jogador em pt-BR, sem termos do Pokémon.
- O terreno de uma seed não muda: o bioma, a altura, a variante e as pontes são os mesmos hexágono por hexágono.
- Migration escrita à mão, em LF, aplicada com `npx prisma migrate deploy` (nunca `migrate dev`). `seed-data/` não é editado.
- GDScript tipado; código sem comentário, a não ser o porquê que evita um bug, em uma linha.
- Os ids são estáveis: as zonas novas vão do 41 ao 56.

## O que conferir na revisão

1. **Clima Quente com Montanha:** nenhum Pico nevado, e as pedras da Montanha seguem pelo bioma, como hoje. Teste na Tarefa 2.
2. **O catálogo sem a zona `mountain_snowcap`** (ou um banco sem a migration): o miolo fica na Comum, e nada quebra. Teste na Tarefa 2.
3. **O clima vazando para a resposta:** `climate` não pode aparecer no JSON de Explorar, do F2 nem da apresentação. Conferência na Tarefa 3.
4. **Uma Montanha fina, sem hexágono de altura 10:** fica sem Pico nevado, sem erro. Coberto pelo teste da Tarefa 2.
5. **Uma zona nova sem receita no cliente:** o `HexDecorations` cai na receita do bioma com um aviso. Conferência na Tarefa 5: nenhum aviso `não tem receita` no console.

---

### Tarefa 1: o clima no mapa e a regra do Pico nevado

**Arquivos:**
- Modificar: `server/src/domain/exploration/map-generator.ts` (`ShapedMap`, `GeneratedMap`, `generateShapedMap`, `generateMap` e os outros lugares que montam um `ShapedMap`)
- Teste: `server/src/domain/exploration/map-generator.spec.ts`

**Interfaces:**
- Produz: `export type ClimateSlug = Climate['slug']`; `ShapedMap.climate: ClimateSlug`; `GeneratedMap.climate: ClimateSlug`; `export function isSnowcap(height: number, climate: ClimateSlug): boolean` (verdadeiro com `height >= MAX_HEIGHT` e `climate !== 'hot'`; quem chama confere que o hexágono é de Montanha).

- [ ] **Passo 1:** os testes `isSnowcap` (`isSnowcap(10, 'cold')` verdadeiro, `isSnowcap(10, 'hot')` falso, `isSnowcap(9, 'temperate')` falso) e `generateMap devolve o clima` (`generateMap(seed, { ...DEFAULT_MAP_CONFIG, climate: 2 }).climate === 'cold'`, com o índice de `CLIMATES` + 1, como em `climateOf`).
- [ ] **Passo 2:** `npx vitest run src/domain/exploration/map-generator.spec.ts`: falha, porque `isSnowcap` não existe.
- [ ] **Passo 3:** `isSnowcap`, o `ClimateSlug` e o `climate` guardado no `ShapedMap` e passado em `generateMap`.
- [ ] **Passo 4:** a mesma linha passa, e `npm run typecheck` acusa os lugares que montam um `ShapedMap` ou um `GeneratedMap` sem `climate`; complete cada um (incluindo os testes e o `map-showcase.ts`, se montarem um).

### Tarefa 2: o Pico nevado nas zonas e nas pedras

**Arquivos:**
- Modificar: `server/src/domain/exploration/map-zones.ts`, `server/src/domain/exploration/map-rocks.ts`, a chamada de `placeGiantRocks` em `map-generator.ts`
- Teste: `server/src/domain/exploration/map-zones.spec.ts`, `server/src/domain/exploration/map-rocks.spec.ts`

**Interfaces:**
- Consome: `isSnowcap`, `ClimateSlug`, `GeneratedMap.climate` (Tarefa 1).
- Produz: `assignZones(tiles, seed, zones, config?, inland?, iceLake?, climate: ClimateSlug = 'temperate')`, com a constante `SNOWCAP_ZONE = 'mountain_snowcap'`; `placeGiantRocks(tiles, start, bridges, random, climate: ClimateSlug)`.

- [ ] **Passo 1:** os testes, com `SEED_ZONES` mais as zonas da Montanha da spec (`mountain` 50, `mountain_lichen` 30, `mountain_snowcap` 0):
  - `põe o miolo da Montanha no Pico nevado`: em 5 seeds com `climate: 2` (Frio), todo hexágono `mountain` com `height === 10` tem `zone === 'mountain_snowcap'`, e nenhum outro tem;
  - `sem Pico nevado no clima Quente` (`climate: 3`): nenhum hexágono com a zona;
  - `sem a zona no catálogo, o miolo fica nas faixas`: com `SEED_ZONES` puro, nenhum `mountain_snowcap`;
  - `as faixas da Montanha dividem o resto`: a Encosta de líquen fica com 30/80 dos hexágonos de Montanha fora do Pico, a até 1;
  - em `map-rocks.spec.ts`, troque `as de neve só ficam na Montanha de Neve` por: uma pedra com tipo de `SNOWY_ROCK_TYPES` fica na Montanha de Neve ou num hexágono com `isSnowcap`, e as outras, fora dos dois.
- [ ] **Passo 2:** `npx vitest run src/domain/exploration/map-zones.spec.ts src/domain/exploration/map-rocks.spec.ts`: as novas falham.
- [ ] **Passo 3:** em `assignZones`, quando `SNOWCAP_ZONE` está nas zonas, os hexágonos `mountain` com `isSnowcap(height, climate)` recebem a zona antes das faixas e saem da lista ordenada do bioma; a zona de `share` 0 já não vira faixa. Em `placeRocks` de `placeGiantRocks`, `kindsOf` devolve `ROCKS_BY_BIOME.snow` quando `isSnowcap(tile.height, climate)`; `generateShapedMap` passa o clima dele.
- [ ] **Passo 4:** `npx vitest run src/domain/exploration`: tudo passa, incluindo `não muda o terreno e dá as mesmas zonas na mesma seed`.

### Tarefa 3: o clima nos três lugares que chamam `assignZones`

**Arquivos:**
- Modificar: `server/src/exploration/exploration.service.ts:~150`, `server/src/exploration/explore-intro.service.ts:~85`, `server/src/editor/map-generator.controller.ts:~114`

**Interfaces:**
- Consome: `GeneratedMap.climate` (Tarefa 1) e o 7º parâmetro de `assignZones` (Tarefa 2).

- [ ] **Passo 1:** passe `generated.climate` (ou `map.climate`) a `assignZones` nos três, e tire `climate` do que vai para a resposta (`const { inland, iceLake, climate, ...shown } = generated`).
- [ ] **Passo 2:** `npm run lint && npm run typecheck && npm test`: passam.
- [ ] **Passo 3:** com o servidor no ar, `POST /v1/me/exploration` (pela suíte e2e de exploração) e `GET /v1/explore-intro` respondem sem o campo `climate`.

### Tarefa 4: as zonas no banco

**Arquivos:**
- Criar: `server/prisma/migrations/20270407000000_more_zones/migration.sql`

- [ ] **Passo 1:** a migration insere em `"ecobeasts"."biome_zones"` (`id`, `slug`, `biome_id`, `name`, `share`, `sort_order`):

| id | slug | biome_id | name | share | sort_order |
| ---: | --- | ---: | --- | ---: | ---: |
| 41 | `boreal_mushrooms` | 2 | Cogumelal | 12 | 4 |
| 42 | `boreal_birches` | 2 | Bosque de bétulas | 12 | 5 |
| 43 | `boreal_deadfall` | 2 | Tronqueira | 12 | 6 |
| 44 | `hill_grass` | 4 | Capinzal | 20 | 4 |
| 45 | `stone_moss` | 3 | Musgal de pedra | 25 | 3 |
| 46 | `mountain_lichen` | 5 | Encosta de líquen | 30 | 2 |
| 47 | `mountain_snowcap` | 5 | Pico nevado | 0 | 3 |
| 48 | `desert_sandstone` | 8 | Pedras de arenito | 25 | 4 |
| 49 | `snow_berries` | 9 | Bosque de Frutas | 20 | 4 |
| 50 | `beach_rocks` | 10 | Costão | 20 | 3 |
| 51 | `beach_scrub` | 10 | Restinga | 25 | 4 |
| 52 | `glacier_cracks` | 12 | Campo de fendas | 30 | 2 |
| 53 | `glacier_shards` | 12 | Cristais de gelo | 20 | 3 |
| 54 | `volcano_vents` | 13 | Campo de fumarolas | 25 | 2 |
| 55 | `volcano_burnt` | 13 | Mata queimada | 25 | 3 |
| 56 | `volcano_obsidian` | 13 | Obsidiana | 15 | 4 |

  Depois: `UPDATE ... SET "share" = 50 WHERE "id" IN (5, 10, 35, 38)` e o `setval` da sequência, como na `20270202000001_volcano`.
- [ ] **Passo 2:** `npx prisma migrate deploy`: aplica sem erro.
- [ ] **Passo 3:** `npm run test:e2e`: passa (as falhas conhecidas do `seed.e2e`, de espécies só do banco, são anteriores; anote se aparecerem).

### Tarefa 5: as receitas no cliente

**Arquivos:**
- Modificar: `client/ui/components/hex_decorations.gd` (`RECIPES`, depois das zonas do Vulcão)

- [ ] **Passo 1:** as 16 receitas da tabela do RF-02 da spec, com o slug como chave e as entradas `[tipo, chance, mínimo, máximo]` na ordem da tabela. A `mountain_snowcap` também, mesmo sem faixa, porque a zona chega pela altura.
- [ ] **Passo 2:** com o servidor no ar, `C:\Godot\<console>.exe --headless --path client --quit-after 30`: sobe sem erro de script, sem erro do `CatalogValidator` e sem o aviso `não tem receita`.

### Tarefa 6: quem nasce mais em cada zona (espera o dono)

**Arquivos:**
- Criar: `server/prisma/migrations/20270407000001_more_zones_spawns/migration.sql`

- [ ] **Passo 1:** leia do banco `species_biomes` com o nome da espécie, para os biomas 2, 3, 4, 5, 8, 9, 10, 12 e 13, e monte a tabela: zona, 1 ou 2 Ecobeasts que já nascem no bioma e combinam com ela, e o `rate_percent` (150 a 200).
- [ ] **Passo 2:** mande a tabela ao dono e **pare** até o ok. Uma zona sem candidato bom fica sem linha.
- [ ] **Passo 3:** a migration insere as linhas aprovadas em `species_biome_zones`, cada uma com `WHERE EXISTS` da espécie, como na `20270119000000_sea_zones`; `npx prisma migrate deploy`.

### Tarefa 7: conferência, documentos e commit

**Arquivos:**
- Criar e apagar: uma cena temporária em `client/zz_tmp_check/` (ver a memória "Conferir o cliente sem janela": `-s` não carrega autoloads)
- Modificar: `.specs/more-zones/01-zones-current-art.md`, `.specs/more-zones/README.md`, `.specs/history.md`, `client/SYSTEMS.md` (a seção do terreno, se citar as zonas)

- [ ] **Passo 1:** a foto das 16 zonas lado a lado, cada uma em 7 hexágonos do chão do bioma pela receita, gerada pela cena temporária; mande ao dono no chat.
- [ ] **Passo 1b:** na mesma cena, a lista da ferramenta Zona do F2 para a Montanha, a Praia e o Vulcão traz as zonas novas (RF-06), e o F1 (aba Biomas) mostra as receitas delas.
- [ ] **Passo 2:** a foto de cada uma das 7 paisagens da apresentação do mapa sorteado; mande ao dono.
- [ ] **Passo 3:** a suíte inteira: `npm run lint && npm run typecheck && npm test && npm run test:e2e`, e o jogo sem janela. Apague `client/zz_tmp_check/`.
- [ ] **Passo 4:** marque os critérios e as tarefas da spec, o status da fase 01 como `concluída` no README, e o parágrafo da iniciativa no fim do `history.md`, com o que falta o dono conferir.
- [ ] **Passo 5:** commit só com os arquivos desta fase (a pasta é compartilhada com outras sessões): `git add` dos arquivos, um por um, e `git commit -m "feat: as 16 zonas com a arte de hoje (more-zones 01) ..."`, com a spec da iniciativa no mesmo commit.
