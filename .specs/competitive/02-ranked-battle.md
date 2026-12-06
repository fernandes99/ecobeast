# 02. A busca, a luta competitiva e o histórico no servidor

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-ranked-data](01-ranked-data.md), [architecture.md](architecture.md)

## Contexto

Com o time e a Glória guardados ([01](01-ranked-data.md)), falta achar o adversário, jogar a luta 3×3 sem mexer nos Ecobeasts, gravar a Glória dos dois lados no fim e mostrar o histórico.

## Escopo

- `server/src/ranked/`: a busca, o Domador sombra, o histórico e o Desistir.
- `server/src/board-battle/`: a rota da luta competitiva, a opção `ranked` do `begin` e o fim dela.
- `server/src/battle/battle.store.ts`: o `ranked` na luta guardada e a origem `'ranked'` do `BattleTamer`.

## Fora do escopo

- O jogo ([03](03-battle-screen.md) e [04](04-ranked-flow.md)).

## Requisitos

**A busca**

- **RF-01:** `POST /v1/me/ranked/match` segue os passos de [architecture.md](architecture.md#a-busca), numa transação que trava a linha do `ranked_profiles` do atacante (`SELECT ... FOR UPDATE`). Sem perfil ou com o time incompleto: 409 "Monte o seu time de batalha.".
- **RF-02:** a luta `fighting` que sobra (largada) fecha como derrota antes da busca nova, com `gloryResult(..., false, ...)` e `finished_at` agora, e a luta guardada no `BattleStore`, se ainda houver, é descartada.
- **RF-03:** os candidatos de cada etapa saem de uma consulta só ao `ranked_profiles` (com o nome em `players`), com `team_level_sum` não nulo, `|glory − G| ≤ faixa`, `|team_level_sum − S| ≤ faixa`, fora o atacante e os `defender_id` das 3 últimas lutas `done` dele, ordenados por `|glory − G|` e limitados a 10.
- **RF-04:** sem candidato em nenhuma etapa, entra o Domador sombra: `shadowTeam` com os 3 níveis do time do atacante, sobre as espécies que nascem em algum bioma (`loadSpawnSpecies`), e um nome sorteado dos textos dos Domadores NPC (`loadTamerTexts`).
- **RF-05:** a luta é gravada `pending` com os nomes, a Glória dos dois, o `is_shadow` e os dois times (`[{species_id, level}]`, na ordem dos slots). A resposta: `{ match_id, opponent: { name, glory, is_shadow, team: [{ species_id, level }] } }`. Com uma `pending` já aberta, devolve ela, sem sortear.

**A luta**

- **RF-06:** `POST /v1/me/board-battle/ranked` começa a luta da `pending` (409 "Busque uma batalha antes." sem ela) e a passa a `fighting`, como em [architecture.md](architecture.md#a-luta). O corpo de resposta é o de toda luta do tabuleiro.
- **RF-07:** o lado do jogador sai dos 3 do time de batalha, lidos com o mesmo `include` da luta (`BATTLE_PLAYER_INCLUDE`), pelo `toCombatant`, com `currentHp` no HP máximo, cada Técnica com o PP máximo do catálogo da luta, sem estado nem contadores de estado. A Mochila vai vazia e as moedas valem 0.
- **RF-08:** o lado inimigo sai do time do defensor agora, do mesmo jeito. Os `creatureUid` do inimigo vão nulos, para nada gravar neles. Com o sombra, ou com o time do defensor incompleto, os 3 saem do `defender_team` pelo `createEnemies`.
- **RF-09:** o `Enemy` do defensor vivo não tem `creature` nem `statIds` (não há captura): o `begin` aceita isso e põe em `wilds` só os inimigos que os têm.
- **RF-10:** o `begin` ganha a opção `ranked?: { matchId: string }`, guardada no `StoredBattle`. Com ela: `noRewards` ligado, `freeSkills` desligado, `partyFree` 0, sem `recordSeen` e sem `records.finish`; o fim (também o da abertura, quando os inimigos acabam a luta antes) chama `RankedService.finish(userId, matchId, won)`. A origem do `BattleTamer` é `'ranked'`, com o `name` do adversário.
- **RF-11:** começar a luta competitiva apaga a tentativa na Liga (`player_league_runs`), como as outras lutas fora da Liga.
- **RF-12:** `RankedService.finish(userId, matchId, won)`: numa transação, relê a Glória dos dois, aplica `gloryResult` com `applyGlory` (o defensor só se existe e não é sombra), grava a luta `done` com os deltas de fato e o `finished_at`. Uma luta que não está `fighting` não muda nada. Devolve `{ won, glory_delta, glory }`, que a resposta da luta traz em `ranked`.
- **RF-13:** `POST /v1/me/ranked/forfeit`: a luta `fighting` fecha como derrota, a do `BattleStore` é descartada, e a resposta é `{ won: false, glory_delta, glory }`. Sem luta `fighting`, 409 "Nenhuma batalha em andamento.".

**O histórico**

- **RF-14:** `GET /v1/me/ranked/history` devolve até 30 lutas `done` em que o jogador é atacante ou defensor, da mais nova para a mais velha: `{ id, side: 'attack' | 'defense', opponent_name, is_shadow, won, glory_delta, my_team, opponent_team, finished_at }`, com o lado e o delta do ponto de vista de quem pede. Depois de ler, grava `defenses_seen_at = now()`.

## Critérios de aceite

- [x] Dois jogadores de teste com Glória 1.000 e 1.050 e médias de nível 30 e 31 se acham na etapa 1.
- [x] Um jogador sozinho na base (ou com todos os outros nos 3 últimos ataques) recebe o Domador sombra com os níveis do time dele.
- [x] Buscar de novo com a `pending` aberta devolve o mesmo `match_id` e adversário.
- [x] Na luta competitiva, a Técnica gasta PP e espera o countdown; o HP, o PP, o XP e o estado dos Ecobeasts de verdade dos dois jogadores não mudam depois da luta.
- [x] Vencer um defensor de mesma Glória dá +30 ao atacante e −15 ao defensor; perder dá −30 e não muda o defensor.
- [x] Um defensor com 5 de Glória vencido fica com 0, e o histórico dele mostra −5.
- [x] Buscar com uma luta `fighting` largada fecha ela como derrota e sorteia outra.
- [x] O `forfeit` fecha a luta como derrota; depois dele, `POST /v1/me/board-battle/action` dá 404.
- [x] O histórico mostra o ataque para o atacante e a defesa para o defensor, e o `unseen_defenses` do defensor zera depois de ler.
- [x] Apagar o progresso do defensor deixa a luta no histórico do atacante, com o nome e sem virar sombra.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` passam.

## Desenho técnico

- `RankedService` guarda a busca, o `finish`, o `forfeit` e o histórico; o `BoardBattleService` só monta a luta e chama o `finish`. Para evitar ciclo de módulo, o `RankedModule` não importa o `BoardBattleModule`: quem lê a luta guardada no `forfeit` e no RF-02 é o `BattleStore`, que já é compartilhado.
- O Domador sombra nasce do mesmo jeito que o adversário do Desafiar (`rollChallenger` usa `loadSpawnSpecies` e `loadTamerTexts`), mas com os níveis exatos do time.

## Como ficou

- O `RankedService` (`server/src/ranked/ranked.service.ts`) faz a busca, o `startBattle` (que monta os dois lados e passa a luta a `fighting`), o `cancelStart` (se o `begin` falhar, a luta volta a `pending` e não vira derrota), o `finish`, o `forfeit` e o histórico. O `BoardBattleService.startRanked` só chama o `begin`, e o `BoardBattleModule` importa o `RankedModule`.
- A busca é uma consulta SQL por etapa (`$queryRaw`), ordenada por `abs(glory − G)` e limitada a 10, dentro da transação que trava o perfil do atacante (`FOR UPDATE`).
- O `begin` aceita inimigos sem `creature` (o `BeginEnemy`): eles entram na luta, mas não em `wilds`. Com `ranked`, liga o `noRewards`, deixa o `freeSkills` e o `partyFree` em 0, pula o Bestiário e, no fim, chama o `RankedService.finish` no lugar do `records.finish`.
- O `finish` confere que a luta é do atacante, relê a Glória dos dois e grava o delta que de fato mudou (a Glória não fica abaixo de 0).
