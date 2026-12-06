# 01. Os dados, as regras e o time de batalha no servidor

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [README](README.md), [architecture.md](architecture.md)

## Contexto

Antes da busca e da luta, o servidor precisa guardar a Glória, o time de batalha e as lutas, saber fazer as contas da Glória e das faixas da busca, e deixar o jogo ler e trocar o time.

## Escopo

- `server/prisma/schema.prisma` e a migration `competitive`.
- `server/src/domain/ranked/` (novo): as regras puras.
- `server/src/ranked/` (novo): `RankedModule`, `RankedController`, `RankedService`, `refreshTeamLevelSum` e os DTOs.
- Os caminhos que mudam o `level` de um `creature_instances` ou apagam um (o `refresh` da soma).

## Fora do escopo

- A busca, a luta e o histórico ([02](02-ranked-battle.md)).
- O jogo ([03](03-battle-screen.md)).

## Requisitos

**Os dados**

- **RF-01:** o `schema.prisma` ganha `RankedProfile` (`ranked_profiles`), `RankedTeamSlot` (`ranked_team_slots`) e `RankedMatch` (`ranked_matches`), com as colunas, chaves e índices de [architecture.md](architecture.md#dados), e o enum `RankedMatchState` (`pending`, `fighting`, `done`). Os `CHECK` (`glory >= 0`, `slot` de 1 a 3) vão à mão no SQL da migration, comentados no campo (`/// CHECK ... (migration competitive)`).

**As regras puras**

- **RF-02:** `gloryStake(attacker: number, defender: number): { win: number; loss: number }`, com a conta da arquitetura.
- **RF-03:** `gloryResult(attacker: number, defender: number, attackerWon: boolean, shadow: boolean): { attackerDelta: number; defenderDelta: number }`.
- **RF-04:** `applyGlory(glory: number, delta: number): number` devolve `max(glory + delta, 0)`; o delta gravado é `novo − antigo`.
- **RF-05:** `MATCH_BANDS: readonly { glory: number; levelSum: number }[]` com as 4 etapas (a última com `Infinity`).
- **RF-06:** `pickOpponent<T>(candidates: T[], random: Random): T | null`, sorteando entre os até 10 primeiros (a lista já vem ordenada pela distância da Glória).
- **RF-07:** `shadowTeam(levels: number[], speciesIds: number[], random: Random): { speciesId: number; level: number }[]`: 3 espécies distintas (ou repetidas, só se houver menos de 3), na ordem dos níveis.
- **RF-08:** `defaultTeam(creatures: { uid: string; location: 'party' | 'storage'; partySlot: number | null; caughtAt: Date }[]): string[] | null`: os 3 primeiros da equipe pela ordem e depois do Santuário pela captura; nulo com menos de 3.

**O time e o perfil**

- **RF-09:** `GET /v1/me/ranked` devolve `{ glory, team: [{ slot, creature_uid }], team_level_average, team_complete, unseen_defenses }`. Sem perfil, cria o perfil (Glória 0, `defenses_seen_at` agora) e o time pelo `defaultTeam`; com menos de 3 Ecobeasts, 409 "Precisa de 3 Ecobeasts." e nada é criado. `team_level_average` é a soma dividida por 3, com uma casa, ou nulo com o time incompleto.
- **RF-10:** `PUT /v1/me/ranked/team` `{ creature_uids: string[] }`: exatamente 3 uids distintos do jogador; 400 "Escolha 3 Ecobeasts seus." fora disso, 409 "Abra a tela de Batalha antes." sem perfil e 409 "Termine a batalha antes." com uma luta `pending` ou `fighting`. Troca as 3 linhas numa transação, refaz a soma e devolve o mesmo corpo do GET.
- **RF-11:** `refreshTeamLevelSum(tx, playerId)` grava em `ranked_profiles.team_level_sum` a soma dos níveis dos 3 do time, ou nulo com menos de 3 linhas; sem perfil, não faz nada.
- **RF-12:** o `refresh` é chamado, na mesma transação, em todo caminho do servidor que muda o `level` de um `creature_instances` ou apaga um. A implementação lista os caminhos com `grep -rn "creatureInstance\.\(update\|updateMany\|delete\|deleteMany\|create\)"` (o fim da luta com XP em `battle-records.service.ts`, a Evolução em `progression.service.ts`, o modo deus e o que mais aparecer) e anota a lista em "Como ficou".
- **RF-13:** as rotas pedem login (`AuthGuard`) e têm a documentação do OpenAPI em pt-BR, como as outras.

## Critérios de aceite

- [x] `gloryStake(1000, 1000)` dá `{ win: 30, loss: 30 }`; `gloryStake(1000, 1600)` dá `{ win: 60, loss: 5 }`; `gloryStake(1000, 0)` dá `{ win: 5, loss: 60 }`.
- [x] `gloryResult(1000, 1000, true, false)` dá `{ attackerDelta: 30, defenderDelta: -15 }`; com o sombra, `defenderDelta: 0`; na derrota, `{ attackerDelta: -30, defenderDelta: 0 }`.
- [x] `gloryResult(1000, 1010, true, false)` dá `defenderDelta: -15` (o ganho é 31 e a metade arredonda para baixo).
- [x] `applyGlory(10, -30)` dá 0.
- [x] `pickOpponent` com 15 candidatos nunca devolve um depois do 10º; com a lista vazia, nulo.
- [x] `shadowTeam([30, 31, 32], [1, 2, 3, 4], random)` dá 3 espécies distintas nos níveis 30, 31 e 32.
- [x] `defaultTeam` põe a equipe primeiro, pela ordem, e completa com o Santuário pela captura mais velha.
- [x] O primeiro `GET /v1/me/ranked` de um jogador com 3 Ecobeasts cria o perfil com Glória 0 e o time; o segundo devolve o mesmo.
- [x] Com 2 Ecobeasts, o GET dá 409 "Precisa de 3 Ecobeasts.".
- [x] O `PUT` com 2 uids, com um repetido ou com um de outro jogador dá 400; com uma luta aberta, 409.
- [x] Subir de nível um Ecobeast do time (pelo fim da luta e pela Evolução) muda a `team_level_sum`; apagar o progresso apaga o perfil e o time.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` passam.

## Desenho técnico

- Testes: as regras em `server/src/domain/ranked/*.spec.ts`; as rotas em `server/test/ranked.e2e-spec.ts`, desfazendo o que gravam.
- `RankedTeamLevel` é um `@Injectable` exportado pelo `RankedModule`, importado por quem muda nível; ou uma função `refreshTeamLevelSum(tx, playerId)` em `server/src/ranked/team-level.ts`, sem injeção, se isso evitar ciclos de módulo.

## Como ficou

- A soma é uma consulta só (`refreshTeamLevelSum`, em `server/src/ranked/team-level.ts`, um `UPDATE` com a soma dos 3 numa subconsulta), sem injeção, porque o fim da luta grava numa transação em lista (`$transaction([...])`), onde uma leitura seguida de escrita não cabe.
- Os caminhos que mudam o nível ou apagam um Ecobeast, pelo `grep`: só o fim da luta com XP (`battle-records.service.ts`), que chama o `refresh` quando alguém do time ganhou XP. A Evolução troca a espécie, não o nível; a cura, o apelido, os itens, a equipe e o Santuário não mudam o nível; e nenhum caminho apaga um Ecobeast sozinho (o "Apagar progresso" apaga o jogador, e o perfil e o time vão junto pela FK).
- O `GET` e o `PUT` devolvem no time também a `species_id` e o `level` de cada um, para o jogo mostrar os rostos sem ler o Santuário.
- `team_level_average` é a soma dividida por 3, arredondada a uma casa.
- Testes: `server/src/domain/ranked/glory.spec.ts` (15) e `server/test/ranked.e2e-spec.ts` (3, com Glória perto de 900.000 para não cruzar com jogador de verdade).
