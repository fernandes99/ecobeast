# 02. Os selvagens em grupos

- **Status:** concluída (aprovada pelo dono em 2026-12-11)
- **Depende de:** [01-herd-data](01-herd-data.md)

## Contexto

Com o tamanho do bando no catálogo ([01](01-herd-data.md)), esta fase troca os dois sorteios de selvagens (`rollSpawns` no mapa sorteado e `rollAreaSpawns` nas ilhas) por um sorteio em grupos. Ele põe menos selvagens no mapa sorteado, afasta os grupos uns dos outros e deixa livre a área em volta do ponto de partida. As regras e os números estão no [README](README.md#decisões).

## Escopo

- As constantes novas em `spawn-config.ts`.
- O sorteio em grupos, puro e compartilhado pelo mapa sorteado e pelas ilhas.
- A leitura do tamanho do bando em `spawn-data.ts` e a passagem do ponto de partida pelo `ExplorationService`.

## Fora do escopo

- A luta, a perseguição dos hostis, o passeio dos sprites e qualquer outra mudança no jogo: o jogo continua recebendo a mesma lista de selvagens, `creatures`, só que menor e agrupada.
- Os Domadores NPC, o Ecobeast do debug (F4, Spawn) e o mapa de vitrine (`map-showcase.ts`).
- O texto do editor de ilhas: o "Ecobeasts nesta área" continua certo.

## Requisitos

- **RF-01:** `SpawnConfig` perde `count` e ganha `hexesPerCreature` (30), `groupSpacing` (4) e `startClearRadius` (8), com os valores no `DEFAULT_SPAWN_CONFIG`.
- **RF-02:** `SpawnSpecies` ganha `herd: { min: number; max: number }`, já com o teto da raridade (`herdRange`, da 01). `loadSpawnSpecies` lê `herdMin`, `herdMax` e o `maxHerd` da raridade de cada espécie. Uma função nova, `loadHerdRanges(prisma)`, devolve um `Map<speciesId, { min, max }>` para as ilhas. Quem monta `SpawnSpecies` à mão (testes, `map-showcase.ts`, Domadores NPC) passa `{ min: 1, max: 1 }` ou o lê do banco; as equipes dos Domadores NPC ignoram o campo.
- **RF-03:** Um grupo é uma espécie e um tamanho sorteado de `herd.min` a `herd.max`. O primeiro membro fica no hexágono sorteado, e os outros nos hexágonos livres mais próximos dele, um por hexágono, ligados por vizinhança e dentro da mesma zona (no mapa sorteado) ou da mesma área (na ilha). Se não houver hexágonos bastantes, o grupo fica menor.
- **RF-04:** Nenhum selvagem nasce a uma distância menor ou igual a `startClearRadius` do ponto de partida (`hexDistance`): `map.start` no mapa sorteado e `draft.start` na ilha.
- **RF-05:** Todo membro de um grupo fica a uma distância de pelo menos `groupSpacing` de qualquer membro de outro grupo. Os membros do mesmo grupo podem ser vizinhos.
- **RF-06:** No mapa sorteado, o alvo é `round(<hexágonos das zonas com algum candidato, fora da área livre do início> ÷ hexesPerCreature)` selvagens. `rollSpawns` sorteia grupos até chegar no alvo: escolhe a zona pelo peso e a espécie pela taxa, como hoje, e um hexágono da zona. O último grupo é cortado no que falta para o alvo.
- **RF-07:** Na ilha, cada área sorteia grupos até chegar no `spawn_count` dela, com a espécie pelo peso da lista da área e o tamanho do bando de `loadHerdRanges`. O último grupo é cortado no que falta. O afastamento entre grupos vale também entre áreas diferentes.
- **RF-08:** Um hexágono sorteado que quebre a RF-04 ou a RF-05 é descartado, e o sorteio tenta de novo. Depois de 50 tentativas seguidas sem pôr nenhum grupo, o sorteio daquele mapa (ou daquela área) para com o que já pôs.
- **RF-09:** Cada membro sorteia o próprio nível como hoje: `wildLevel` no mapa sorteado e de `minLevel` a `maxLevel` da área na ilha. Os ids continuam de 1 em diante, sem repetir, e o `markHostile` continua marcando pela espécie.
- **RF-10:** `ExplorationService.start` passa `map.start` para `rollSpawns`, e `startIsland` passa `draft.start` e o resultado de `loadHerdRanges` para `rollAreaSpawns`. O `bornIn` e o `areasBornIn` continuam filtrando pela parte do dia antes do sorteio.

## Critérios de aceite

- [x] Os testes de `spawns.spec.ts` mostram, com um `Random` de semente fixa:
  - nenhum selvagem a 8 hexágonos ou menos do início;
  - membros de grupos diferentes sempre a 4 hexágonos ou mais;
  - os membros de um grupo da mesma espécie, ligados por vizinhança e na mesma zona;
  - o tamanho de cada grupo dentro do `herd` da espécie, e uma espécie com `herd` 1–1 sempre sozinha;
  - o total igual ao alvo da RF-06 num mapa com espaço, e menor, sem travar, num mapa sem espaço.
- [x] Os testes de `area-spawns.spec.ts` mostram o total de cada área igual ao `spawn_count` quando cabe, o último bando cortado, a área livre no início e o afastamento entre áreas.
- [x] Os testes que dependiam de `count` (os de `spawns.spec.ts` e os e2e da exploração que contam selvagens) passam a usar o alvo novo.
- [x] Num mapa sorteado de 10.000 hexágonos, nascem por volta de 330 selvagens (uns 210 em terra), contra 500 hoje.
- [x] No jogo, ao entrar num mapa sorteado, a primeira tela abre sem selvagens. Andando, aparecem Puffcoos, Bumbits ou Budflits em bandos de hexágonos vizinhos, Snekits e Praylings sozinhos e Veilmoths em par, com trechos vazios entre eles. Encostar num membro do bando abre a luta 1 contra 1 só com ele.
- [x] Numa ilha com área configurada, o número de selvagens da área continua o do editor, agora em grupos, e nenhum perto do início.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e os e2e tocados passam, e a suíte inteira antes do commit.

## Desenho técnico

- **Servidor:**
  - `src/domain/exploration/spawn-config.ts`: as constantes da RF-01.
  - `src/domain/exploration/herds.ts` (da 01): o sorteio de grupos, compartilhado. Uma função que recebe os hexágonos candidatos de um sorteio, o conjunto de hexágonos ocupados e os proibidos, o início, o tamanho e o `Random` e devolve os hexágonos do grupo (ou nada, se o hexágono sorteado for descartado). Os proibidos são a área livre do início mais, para cada membro posto, os hexágonos a menos de `groupSpacing` dele, marcados só depois que o grupo inteiro foi posto.
  - `src/domain/exploration/spawns.ts`: `rollSpawns(tiles, species, teamAverage, start, random, config)`, com o alvo da RF-06 e o `biomeRolls` de hoje para a zona e a espécie.
  - `src/domain/islands/area-spawns.ts`: `rollAreaSpawns(areas, herds, start, random, config)`.
  - `src/exploration/spawn-data.ts`: `loadSpawnSpecies` com o `herd` e `loadHerdRanges`.
  - `src/exploration/exploration.service.ts`: o início e os bandos nas duas chamadas.
  - `src/domain/exploration/map-showcase.ts` e os testes que montam `SpawnSpecies`: o `herd` novo.
  - Os e2e da exploração que contam ou procuram selvagens perto do início.
- **Reutilizar:** `hexDistance`, `hexNeighbors` e `hexKey` de `src/domain/exploration/hex.ts`, `pickWeighted` e `wildLevel` de `spawns.ts` e o `seededRandom` dos testes de hoje.

## Verificação

- `npm run lint`, `npm run typecheck`, `npm test` e os e2e tocados, em `server/`; a suíte inteira antes do commit.
- Um script temporário (`server/zz_tmp`, apagado no fim) que gera 3 mapas sorteados e imprime o total de selvagens, o número de grupos, o tamanho médio e a menor distância ao início e entre grupos.
- O jogo aberto pelo editor do Godot, com o servidor no ar, no mapa sorteado e na ilha casa. O passo final de olhar no celular fica com o dono.

## Tarefas

- [x] As constantes e o sorteio de grupos em `herds.ts`, com os testes.
- [x] `rollSpawns` em grupos, com os testes de hoje adaptados.
- [x] `rollAreaSpawns` em grupos, com os testes.
- [x] `spawn-data.ts`, `exploration.service.ts` e os e2e.
- [x] O script dos 3 mapas e o catálogo no jogo.

## Resultado da verificação

Em 2026-12-11:

- **`placeGroups`** (`herds.ts`) tem 11 testes: a área livre, o afastamento, os membros ligados e dentro dos hexágonos do sorteio, o tamanho e o corte no alvo, o bando 1, a zona sem espaço, o fim sem travar, o `taken` compartilhado, o sorteio sem afastamento e o sorteio sem candidatos.
- **`rollSpawns`**: os testes de taxa de antes rodam por um `roll` que pede o mesmo número de selvagens, sem afastamento e sem área livre. Os 4 novos usam um `generateMap` de verdade com o `DEFAULT_SPAWN_CONFIG`.
- **`rollAreaSpawns`**: os testes de antes rodam pelo mesmo tipo de `roll`, e os 4 novos cobrem o `spawn_count` com o último bando cortado, a área livre, o afastamento entre áreas e a espécie sem bando.
- **Desvio da spec:** `SpawnSpecies.herd` ficou opcional (sem ele, 1–1), no lugar de obrigatório. A decisão está no README.
- **E2e:** a ilha do `islands.e2e-spec.ts` tem as áreas a até 2 hexágonos da chegada, então agora nasce vazia, e o teste passou a conferir isso. Uma ilha nova no mesmo arquivo, `herdDraft` (raio 12, área só na borda), confere os 7 Ecobeasts da área em bandos longe da chegada e o Procurar, com o Domador posto no hexágono de um deles pela memória da exploração. O `exploration.e2e-spec.ts` confere a área livre no lugar dos 500.
- **Os 3 mapas** de um script temporário, com as espécies do banco e equipe no nível 12: 326, 326 e 329 selvagens, em 177, 154 e 162 grupos (média de 1,8 a 2,1 por grupo, bandos de até 5, como Puffcoo e Bumbit); o mais perto do início a 9, 15 e 10 hexágonos; a menor distância entre grupos, 4.
- **Conferido pelo dono** no jogo em 2026-12-11: "eu testei aqui e ta ok". Ele também decidiu manter as solitárias com a mesma chance de grupo, mesmo aparecendo menos que as espécies de bando (achado da revisão: a taxa decide quantos grupos nascem, e não quantos Ecobeasts).
