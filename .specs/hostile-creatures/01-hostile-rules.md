# 01. Os hostis no servidor

- **Status:** concluída
- **Depende de:** [wild-battle](../wild-battle/README.md) (o mapa e os spawns), [board-battle](../board-battle/README.md) (`POST /v1/me/board-battle/wild`) e [islands](../islands/README.md) (os spawns das áreas)

## Contexto

Ver o [README](README.md). Esta fase põe no servidor tudo o que a perseguição precisa: quem é hostil e a luta com um hostil que saiu do hexágono dele.

## Escopo

- A coluna `species.hostile`.
- O `hostile` em cada spawn guardado na exploração e mandado ao jogo.
- O `hostile` opcional no spawn de depuração.
- O `spawn_id` opcional em `POST /v1/me/board-battle/wild`, com a conferência da coleira.

## Fora do escopo

- Tudo o que é do jogo: os ícones ([02](02-hostile-icons.md)) e a perseguição ([03](03-hostile-chase.md)).
- Marcar alguma espécie como hostil. Quem marca é o dono, pelo painel.

## Requisitos

**Catálogo**

- **RF-01:** A coluna `species.hostile` (`hostile Boolean @default(false)`), na migration `hostile_species`, sem marcar nenhuma espécie.

**Exploração**

- **RF-02:** O `MapSpawn` ganha `hostile?: boolean`. Ao criar a exploração, no mapa sorteado (`rollSpawns`) e na ilha (`rollAreaSpawns`), cada spawn recebe `hostile: true` quando a espécie dele tem `species.hostile`. As espécies hostis são lidas uma vez por exploração, junto do `loadSpawnSpecies`.
- **RF-03:** O `MapCreatureDto` ganha `hostile: boolean` (`true` só com `hostile === true` no spawn). Ele vai nas respostas da exploração, no spawn de depuração e na apresentação do mapa sorteado (`GET /v1/explore-intro`, sempre `false`, porque os spawns dela não passam pelo RF-02).
- **RF-04:** O `DebugSpawnBodyDto` (`POST /v1/me/exploration/spawns`) ganha `hostile?: boolean`. Com ele, o spawn usa esse valor. Sem ele, usa o `species.hostile` da espécie.

**Luta**

- **RF-05:** O `StartWildBodyDto` ganha `spawn_id?: number` (inteiro, ≥ 1, com a mensagem `INVALID_POSITION` no erro). `q` e `r` continuam sendo a posição do Domador.
- **RF-06:** Com `spawn_id`, o `startWild` confere o passo (`confirmPosition`, como hoje) e tira o spawn pelo id, num método novo do `BattleRecordsService`, `takeHostile(userId, position, spawnId)`, sem `await` entre a leitura e a remoção. Ele não olha os Domadores NPC (sem `TAMER_WAITING`). As recusas, na ordem, sem mudar nada:

| Situação | Recusa |
| --- | --- |
| Sem exploração | `NO_EXPLORATION` (404), como hoje |
| Longe demais para o tempo que passou | `UNREACHABLE` (409), como hoje |
| O spawn não existe na exploração | `NOTHING_HERE` (409), como hoje |
| O spawn não é hostil | "Esse Ecobeast não persegue ninguém." (`NOT_HOSTILE`, 409) |
| O Domador está a mais de `HOSTILE_REACH` hexágonos do hexágono do spawn | "Esse Ecobeast está longe demais." (`HOSTILE_TOO_FAR`, 409) |

- **RF-07:** Aceito o spawn, a luta é a mesma do `startWild` de hoje (o inimigo pelo `createEnemy`, o tempo de Explorar, o `spawn_id` na resposta).
- **RF-08:** Sem `spawn_id`, a rota não muda, também contra um hostil parado no hexágono dele.
- **RF-09:** As regras moram em `server/src/domain/exploration/hostile.ts`: `HOSTILE_LEASH = 6`, `HOSTILE_REACH = HOSTILE_LEASH + 1` (_a revisar_) e as funções puras `markHostile(spawns: MapSpawn[], hostileIds: ReadonlySet<number>): MapSpawn[]` (devolve cópias com `hostile` marcado) e `canReachHostile(home: HexCoord, position: HexCoord): boolean` (`hexDistance ≤ HOSTILE_REACH`).

## Critérios de aceite

- [x] Unidade (`hostile.spec.ts`): `markHostile` marca só os spawns de espécies do conjunto e não muda os outros campos; `canReachHostile` aceita a 0 e a 7 hexágonos e recusa a 8.
- [x] E2e (`hostile-creatures.e2e-spec.ts`): com um spawn hostil posto na exploração guardada a 3 hexágonos do Domador, `POST /v1/me/board-battle/wild` com o `spawn_id` abre a luta, traz o `spawn_id` e tira o spawn da exploração.
- [x] E2e: as recusas `NOT_HOSTILE` (spawn sem `hostile`), `HOSTILE_TOO_FAR` (a 8 hexágonos) e `NOTHING_HERE` (id que não existe), sem tirar nenhum spawn.
- [x] E2e: um Domador NPC no hexágono do Domador não impede a luta com o hostil.
- [x] E2e: o spawn de depuração com `hostile: true` responde `hostile: true` e guarda o spawn hostil; sem o campo, segue a espécie.
- [x] E2e: as criaturas de `POST /v1/me/exploration` trazem `hostile` booleano em todas.
- [x] O `GET /v1/catalog` traz `hostile` em `species`, porque o catálogo exporta todas as colunas da tabela; o `catalog_schema.gd` do jogo e o `.specs/game-data/architecture.md` ganham a coluna, ou o `CatalogValidator` recusaria o catálogo. Mesmo assim, o jogo lê o `hostile` do spawn, que vale pela hora em que ele nasceu.
- [x] O OpenAPI documenta o `spawn_id`, o `hostile` dos dois DTOs e as duas recusas novas.
- [x] Lint, typecheck, `npm test` e os e2e tocados passam. A suíte e2e inteira roda uma vez no fim.

## Desenho técnico

- `server/prisma/schema.prisma`: `hostile` no `Species`.
- `server/prisma/migrations/<data>_hostile_species/migration.sql`: o `ALTER TABLE "ecobeasts"."species" ADD COLUMN "hostile" BOOLEAN NOT NULL DEFAULT false;`, escrito à mão e aplicado com `migrate deploy` (o `migrate dev` trava).
- `server/src/domain/exploration/hostile.ts` e `hostile.spec.ts`: o RF-09.
- `server/src/domain/exploration/spawns.ts`: `hostile?: boolean` no `MapSpawn`.
- `server/src/exploration/spawn-data.ts`: `loadHostileSpeciesIds(prisma): Promise<Set<number>>`.
- `server/src/exploration/exploration.service.ts`: o `markHostile` depois do `rollSpawns` e do `rollAreaSpawns`, antes de guardar e responder; o `hostile` no `debugSpawn`.
- `server/src/exploration/exploration.dto.ts`: `hostile` no `MapCreatureDto`, no `toMapCreatureDto` e no `DebugSpawnBodyDto`.
- `server/src/battle/battle.dto.ts`: `spawn_id` no `StartWildBodyDto` e as mensagens `NOT_HOSTILE` e `HOSTILE_TOO_FAR`.
- `server/src/battle/battle-records.service.ts`: `takeHostile`.
- `server/src/board-battle/board-battle.service.ts` e `board-battle.controller.ts`: o `startWild` escolhe entre o `takeSpawn` e o `takeHostile`; as recusas novas no `@ApiConflictResponse`.
- `client/core/data/catalog_schema.gd` e `.specs/game-data/architecture.md`: a coluna `hostile` em `species` (desvio do desenho, que dizia que o catálogo não mudava).
- `server/test/hostile-creatures.e2e-spec.ts`: põe o spawn direto no `ExplorationStore`, como o `board-battle.e2e-spec.ts`, para não gravar no catálogo.

## Verificação

```powershell
npm run lint; npm run typecheck; npm test
```

```powershell
npx vitest run --config vitest.config.e2e.ts test/hostile-creatures.e2e-spec.ts test/exploration.e2e-spec.ts test/board-battle.e2e-spec.ts
```

No fim, a suíte e2e inteira (`npm run test:e2e`).

## Tarefas

- [x] A migration e o `hostile` no `schema.prisma` (aplicada no banco com `migrate deploy`; cliente do Prisma regenerado).
- [x] O `hostile.ts` com os testes de unidade.
- [x] O `hostile` nos spawns, no DTO e no spawn de depuração.
- [x] O `spawn_id`, o `takeHostile` e as recusas.
- [x] O e2e e a suíte inteira.
