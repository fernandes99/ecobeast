# Competitive: arquitetura

As regras moram no servidor, em funções puras com testes em `server/src/domain/ranked/`. O jogo só mostra o que vem pronto. Nada do competitivo entra no catálogo (`GET /v1/catalog`).

## Dados

Tudo é estado do jogador, numa migration `competitive` gerada do `schema.prisma`, como manda o `server/CLAUDE.md` (à mão, só os `CHECK`).

- **`ranked_profiles`**: uma linha por jogador que já abriu a tela de Batalha.
  - `player_id` uuid, chave e FK `players` (cascade).
  - `glory` inteiro ≥ 0, padrão 0.
  - `team_level_sum` inteiro, nulo: a soma dos níveis dos 3 do time; nulo quando o time não está completo.
  - `defenses_seen_at` timestamptz: até quando o jogador já viu as defesas no histórico.
  - Índice em (`glory`, `team_level_sum`).
- **`ranked_team_slots`**: o time de batalha.
  - `player_id` (FK `players`, cascade), `slot` de 1 a 3, `creature_uid` (FK `creature_instances`, cascade).
  - Chave (`player_id`, `slot`); `creature_uid` único.
- **`ranked_matches`**: a luta, do sorteio ao fim. É também o histórico.
  - `id` uuid; `attacker_id` e `defender_id` uuid nulos (FK `players`, set null): o jogador que apagou o progresso some da linha, mas a linha fica no histórico do outro.
  - `is_shadow` booleano: o defensor é o Domador sombra (aí `defender_id` é sempre nulo).
  - `attacker_name` e `defender_name` texto: os nomes na hora do sorteio (o do sombra é o sorteado).
  - `state`: `pending` (sorteado, a luta não começou), `fighting` (a luta começou) ou `done`.
  - `attacker_won` booleano, nulo até o fim.
  - `attacker_glory` e `defender_glory`: a Glória dos dois no sorteio (a do sombra é a do atacante).
  - `attacker_delta` e `defender_delta` inteiros, nulos até o fim (o do defensor é 0 ou negativo).
  - `attacker_team` e `defender_team` jsonb: `[{species_id, level}]`, os 3 na ordem, como estavam no sorteio. O `defender_team` do sombra é o time dele.
  - `created_at`, `finished_at`.
  - Índices em (`attacker_id`, `state`), (`attacker_id`, `finished_at`) e (`defender_id`, `finished_at`).
  - No máximo uma luta aberta (`pending` ou `fighting`) por atacante. Quem garante é o serviço: a busca trava a linha do `ranked_profiles` do atacante (`SELECT ... FOR UPDATE`) dentro da transação antes de olhar e criar.

### A soma dos níveis

`RankedTeamLevel.refresh(tx, playerId)` refaz `ranked_profiles.team_level_sum` (nula com menos de 3 linhas no time). O `server/CLAUDE.md` não deixa gatilho no banco, então ela é chamada, na mesma transação, em todo caminho que muda o `level` de um `creature_instances` ou apaga um: o fim da luta que dá XP (`battle-records.service.ts`), a Evolução (`progression.service.ts`), o `PUT /v1/me/ranked/team` e quem mais mudar nível ou apagar Ecobeast (a fase 01 lista os caminhos com `grep` e um teste confere cada um). A apagada de um Ecobeast tira a linha do time pela FK em cascade, e o `refresh` deixa a soma nula.

## Regras puras (`server/src/domain/ranked/`)

### `gloryStake(attacker, defender)`

`{ win, loss }`: `win = clamp(round(30 + (defender − attacker) / 20), 5, 60)` e `loss = clamp(round(30 + (attacker − defender) / 20), 5, 60)`.

### `gloryResult(attacker, defender, attackerWon, shadow)`

`{ attackerDelta, defenderDelta }`:

- vitória: `attackerDelta = win`; `defenderDelta = −floor(win / 2)`, ou 0 com o sombra;
- derrota: `attackerDelta = −loss`; `defenderDelta = 0`.

Quem aplica não deixa a Glória ficar abaixo de 0 (`GREATEST(glory + delta, 0)`), e o delta gravado no histórico é o que de fato mudou.

### `matchBands`

As faixas da busca, da mais estreita à mais larga, em Glória e em soma de níveis (3 vezes a diferença da média):

| Etapa | Glória | Soma dos níveis |
| --- | --- | --- |
| 1 | ±100 | ±9 |
| 2 | ±250 | ±18 |
| 3 | ±500 | ±30 |
| 4 | qualquer | qualquer |

### `pickOpponent(candidates, random)`

Entre até 10 candidatos da etapa, os de Glória mais perto, sorteia um.

### `shadowTeam(levels, speciesIds, random)`

3 espécies distintas sorteadas entre `speciesIds`, cada uma num dos 3 níveis do time do atacante.

## A busca

`POST /v1/me/ranked/match`:

1. Sem o time completo: 409 "Monte o seu time de batalha.".
2. Com uma luta `pending`: devolve ela de novo.
3. Com uma luta `fighting` (largada): fecha como derrota (`gloryResult` com `attackerWon = false`) e segue.
4. Para cada etapa de `matchBands`, procura em `ranked_profiles` com o time completo, fora o próprio jogador e os defensores dos 3 últimos ataques dele, ordenado pela distância da Glória, até 10. Na primeira etapa com algum, `pickOpponent`.
5. Sem ninguém nem na etapa 4: o Domador sombra, com `shadowTeam` sobre as espécies liberadas (as do catálogo com `species_biomes`) e um nome sorteado dos Domadores NPC.
6. Grava a luta `pending` e devolve o cartão: `match_id`, o nome, a Glória, se é sombra e o time (`species_id`, `level`).

## A luta

`POST /v1/me/board-battle/ranked` começa a luta da `pending` do jogador (409 "Busque uma batalha antes." sem ela) e a passa a `fighting`:

- **O lado do jogador:** os 3 do time de batalha dele, pelo `toCombatant`, com o HP e o PP cheios, sem estado. A Mochila vai vazia.
- **O lado inimigo:** os 3 do time de batalha do defensor agora, do mesmo jeito. Se o time dele ficou incompleto depois do sorteio, ou é o sombra, os 3 saem do `defender_team` gravado, criados como os Domadores NPC (`createEnemy`).
- `begin` com `slots: 3`, `opponent: 'tamer'`, o nome do adversário e a opção nova `ranked: { matchId }`, que o `BattleStore` guarda. Não usa o `sandbox`, que liga o `freeSkills` (Técnica sem PP nem countdown) e encerra a luta sem o fim. O `ranked` liga só o `noRewards` e pula a gravação nos Ecobeasts (HP, PP, estado, XP, Bestiário e contadores); PP e countdown valem normalmente.
- Sem Fugir e sem Esfera, como contra Domador.
- Começar a luta competitiva encerra a tentativa na Liga, como qualquer outra luta (`arenas-league/04`), e o `LeagueGuard` do jogo pergunta antes, como no Desafiar.

No fim (vitória ou derrota), numa transação: aplica `gloryResult` ao atacante e ao defensor, fecha a luta como `done` com os deltas e o `finished_at`. A resposta da luta traz `ranked: { won, glory_delta, glory }`.

`POST /v1/me/ranked/forfeit` fecha a luta `fighting` como derrota e descarta a luta do `BattleStore`.

## As outras rotas

- `GET /v1/me/ranked`: a Glória, o time (`slot`, `creature_uid`), a média de nível, se o time está completo e `unseen_defenses` (quantas lutas como defensor com `finished_at` depois de `defenses_seen_at`). Na primeira vez, cria o perfil e o time com os 3 primeiros (a equipe na ordem, depois o Santuário pela captura). Com menos de 3 Ecobeasts, 409 "Precisa de 3 Ecobeasts.".
- `PUT /v1/me/ranked/team` `{ creature_uids: [3] }`: 3 Ecobeasts distintos do jogador, em ordem. 400 fora disso. Com uma luta aberta (`pending` ou `fighting`), 409 "Termine a batalha antes.": ninguém troca o time depois de ver o adversário.
- `GET /v1/me/ranked/history`: as últimas 30 lutas `done` como atacante ou defensor, da mais nova para a mais velha: o lado (`attack` ou `defense`), o nome do outro, se é sombra, se o jogador venceu, o delta dele, os dois times e a data. Grava `defenses_seen_at = now()`.

## O jogo

- O botão **Batalha** fica na coluna da Home, junto do Explorar, no `GameButtonStyle`, e abre a tela `ranked`.
- `res://screens/ranked/`: a tela de Batalha (o esboço C), o painel de troca do time (todos os Ecobeasts do jogador em grade de `CreatureFace`, escolhendo 3 em ordem), o histórico e o cartão do adversário.
- A tela `board_battle` ganha o modo `ranked`: começa pela rota nova, tem o Desistir (com confirmação) e o fim mostra "+N Glória" ou "−N Glória"; a saída volta à tela de Batalha.
- `Session` ganha as chamadas das rotas; os modelos novos em `res://domain/models/`.
