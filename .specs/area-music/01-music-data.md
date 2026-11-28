# 01. As músicas nos dados

- **Status:** concluída
- **Depende de:** [islands](../islands/) (as áreas e o rascunho), [dialogue-voices/01](../dialogue-voices/01-voice-catalog.md) (o jeito de um catálogo de sons)

## Contexto

As listas de música moram no banco, com a ilha. O jogo recebe já resolvida a lista de cada hexágono ([architecture](architecture.md#o-mapa-de-explorar-numa-ilha)).

## Escopo

- A migration `area_music`: as tabelas e a carga inicial da [architecture](architecture.md#as-tabelas).
- O rascunho e a ilha publicada com `tracks`, `sound` e `soundAreas`.
- O `music` no mapa de Explorar numa ilha.
- `music_tracks` no `GET /v1/catalog` e no `CatalogValidator`.

## Requisitos

- **RF-01:** A migration segue o jeito do projeto (SQL à mão e `prisma migrate deploy`), com os `CHECK` da architecture. `seed-data/music_tracks.json` tem as 7 músicas.
- **RF-02:** O `PUT /v1/editor/islands/:id/draft` aceita `tracks` nas áreas, `sound` nos hexágonos e `soundAreas`, e devolve os mesmos campos na leitura. Os erros, em pt-BR, como os das áreas: música que não existe, música repetida na lista, mais de 20 músicas, área de música sem nenhuma música, nome ou cor fora da regra, mais de 100 áreas de música e hexágono apontando para uma área de música que não existe.
- **RF-03:** Uma ilha sem música tem o mesmo `content_hash` de antes.
- **RF-04:** Publicar copia as listas e as áreas de música, como as áreas de Ecobeasts.
- **RF-05:** O `GET` do mapa de Explorar numa ilha manda `map.music` e o `music` de cada hexágono pela regra da architecture. O mapa sorteado não muda.
- **RF-06:** O `CatalogValidator` confere que existe a música `explore`. No jogo, `GameData.music_track(id)` e `GameData.music_tracks()`.

## Critérios de aceite

- [ ] Um rascunho com uma área de música e uma área de Ecobeasts com lista salva, volta igual na leitura e publica.
- [ ] No mapa de Explorar, o hexágono com as duas recebe a lista da área de música, o só com a área de Ecobeasts recebe a dela, e o resto vem sem `music`.
- [ ] Os erros do RF-02 dão 400 com a mensagem.
- [ ] Os testes e a suíte e2e do servidor passam (os unitários passam; os e2e esperam a migration).

## Verificação

Em 2026-11-28, `npm run typecheck`, `npm run lint` e `npm test` passaram (1318 testes), com os testes novos do rascunho (`island-draft.spec.ts`, as músicas das áreas), da lista de cada hexágono (`area-music.spec.ts`) e da carga inicial (`catalog-tables.spec.ts`). Os e2e novos (`islands-editor.e2e-spec.ts`, as músicas das áreas, e `islands.e2e-spec.ts`, a lista de cada hexágono) e a contagem de 105 tabelas do `database.e2e-spec.ts` rodam depois da migration.

## Notas da implementação

- Ao ler, o rascunho sempre traz `sound_areas` e o `tracks` de cada área, vazios quando não há; ao salvar, os dois são opcionais.
- A lista de cada hexágono mora em `src/domain/islands/area-music.ts` (`musicOfTiles`), com os ids na ordem dos hexágonos, por linha e coluna.

## Desenho técnico

- **Criar:** a migration, `seed-data/music_tracks.json` e os testes.
- **Alterar:** `schema.prisma`, `catalog-tables.ts` (e o teste), `domain/islands/island-draft.ts`, `editor/islands-editor.dto.ts` e `.service.ts`, `islands/islands.service.ts`, `exploration/exploration.service.ts` e `.dto.ts`, o `GameData`, o `catalog_schema.gd` e o `CatalogValidator`, e a `game-data/architecture.md`.

## Tarefas

- [x] A migration, o schema e a carga inicial.
- [x] O rascunho, a validação e o hash.
- [x] A publicação e o mapa de Explorar.
- [x] O catálogo no jogo.
