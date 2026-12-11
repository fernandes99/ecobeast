# 01. O tamanho do bando no catálogo

- **Status:** concluída (aprovada pelo dono em 2026-12-11)
- **Depende de:** [game-data/02-core-tables](../game-data/02-core-tables.md)

## Contexto

O dono quer que cada Ecobeast apareça sozinho ou em bando, pela personalidade e pela raridade ([README](README.md#decisões)). Esta fase só guarda os dados: o tamanho do bando de cada espécie e o teto de cada raridade. O sorteio não muda até a [02](02-herd-spawns.md).

## Escopo

- As colunas `species.herd_min`, `species.herd_max` e `rarities.max_herd` no banco, com os valores do [README](README.md#o-bando-de-cada-espécie).
- A carga inicial e o espelho do catálogo no jogo.
- A função pura que dá o tamanho final do bando de uma espécie.

## Fora do escopo

- O sorteio em grupos (fase 02).
- Ler as colunas no jogo: o jogo só as aceita no catálogo.

## Requisitos

- **RF-01:** A migração `<data>_wild_herds` (SQL escrito à mão, aplicado com `prisma migrate deploy`; ver a memória sobre migrations do Prisma) adiciona:
  - `ecobeasts.rarities.max_herd` int, `NOT NULL DEFAULT 1`, `CHECK (max_herd >= 1)`, e grava Comum 5, Incomum 4, Raro 3, Épico 2 e Ancestral 1, pelo `slug`.
  - `ecobeasts.species.herd_min` e `herd_max` int, `NOT NULL DEFAULT 1`, com `CHECK (herd_min >= 1 AND herd_max >= herd_min)`, e grava os valores da tabela do README pelo `slug`. Uma espécie do banco que não esteja na tabela fica em 1 e 1.
- **RF-02:** O `schema.prisma` ganha `maxHerd` (`@map("max_herd")`) em `Rarity`, e `herdMin` e `herdMax` em `Species`, com o comentário `/// CHECK ... (migration wild_herds)` como as outras colunas.
- **RF-03:** `server/prisma/seed-data/rarities.json` ganha `max_herd`, e cada linha de `species.json` ganha `herd_min` e `herd_max` (os valores do README para os slugs que estão lá; 1 e 1 para os outros). A carga inicial grava tudo sem mudar o `seed.ts`, se ele já copia as colunas do JSON.
- **RF-04:** `GET /v1/catalog` traz as colunas novas nas linhas de `species` e `rarities`. `client/core/data/catalog_schema.gd` ganha `max_herd` (`{"type": "int", "min": 1}`) em `rarities` e `herd_min` e `herd_max` (`{"type": "int", "min": 1}`) em `species`, e o jogo baixa o catálogo sem erro do `CatalogValidator`.
- **RF-05:** `herdRange(herdMin, herdMax, maxHerd)` (função pura, em `server/src/domain/exploration/herds.ts`) devolve `{ min, max }` com `max = min(herdMax, maxHerd)` e `min = min(herdMin, max)`, nunca abaixo de 1. Ex.: 3–5 num Raro (teto 3) dá 3–3; 2–4 num Ancestral dá 1–1.
- **RF-06:** O [game-data/architecture.md](../game-data/architecture.md) documenta as três colunas: na tabela de `species` e na linha de `rarities`.

## Critérios de aceite

- [x] Depois da migração, o Puffcoo tem 3–5, o Veilmoth 2–2, a Snekit 1–1, e o `max_herd` das cinco raridades é 5, 4, 3, 2 e 1.
- [x] O banco recusa `herd_min` 0, `herd_max` menor que `herd_min` e `max_herd` 0.
- [x] Os testes de `herds.spec.ts` cobrem o teto cortando o máximo, o teto abaixo do mínimo e o caso sem corte.
- [x] O mapa sorteado e as ilhas continuam com os mesmos selvagens de antes: nada lê as colunas ainda.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e os e2e tocados passam (`database.e2e-spec.ts`, se ele conferir as colunas ou os CHECKs), e o jogo abre com o servidor no ar sem erro do `CatalogValidator`.

## Desenho técnico

- **Servidor:**
  - `prisma/migrations/<data>_wild_herds/migration.sql` e `schema.prisma`
  - `prisma/seed-data/rarities.json` e `species.json`
  - `src/domain/exploration/herds.ts` e `herds.spec.ts`
  - `test/database.e2e-spec.ts`, se ele conferir as colunas ou os CHECKs do catálogo
- **Jogo:** `core/data/catalog_schema.gd` (regra do `client/CLAUDE.md`: coluna nova muda o schema do jogo, o do servidor e o `game-data/architecture.md` juntos).

## Verificação

- `npm run lint`, `npm run typecheck`, `npm test` e os e2e tocados, em `server/`.
- Uma consulta ao banco depois da migração, com o `herd_min`, o `herd_max` e a raridade de cada espécie.
- O jogo aberto sem janela, com o catálogo baixado (cena temporária em `client/zz_tmp_check`, apagada no fim).

## Tarefas

- [x] Migração, modelo e carga inicial.
- [x] `herdRange` com os testes.
- [x] O espelho no jogo e o `game-data/architecture.md`.
- [x] Os comandos e o catálogo baixado no jogo.

## Resultado da verificação

Em 2026-12-11:

- **A migração** `20270405000000_wild_herds` rodou no banco: Puffcoo 3–5, Veilmoth 2–2, Snekit 1–1 e os tetos 5, 4, 3, 2 e 1. Uma consulta confirmou que o banco recusa `herd_min` 0, `herd_min` maior que `herd_max` e `max_herd` 0.
- **`herdRange`** mora em `server/src/domain/exploration/herds.ts`, com 3 testes em `herds.spec.ts`.
- **O catálogo** baixado de uma cópia do servidor na porta 3101 traz as colunas, e o `CatalogValidator` do jogo o aceita sem erro. Com uma coluna trocada de nome de propósito, ele acusa a diferença.
- `species.json` e `rarities.json` têm as colunas; as espécies da carga inicial que não estão na tabela do README (Elu, Eluvin e Eluvara) ficam em 1–1.
