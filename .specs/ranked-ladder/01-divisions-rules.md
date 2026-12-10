# 01. As divisões e a derrota pesando pela divisão

- **Status:** concluída
- **Depende de:** [README](README.md), [architecture.md](architecture.md), [competitive/02](../competitive/02-ranked-battle.md)

## Contexto

A Glória já sobe e desce, mas não tem divisões, e a derrota tira o mesmo em qualquer Glória. Esta fase põe as divisões no catálogo, faz a derrota pesar pela divisão e devolve a divisão e o que a luta vale nas rotas que o jogo já usa.

## Escopo

- `server/prisma/schema.prisma`, a migration `ranked_divisions` e o `seed-data/ranked_divisions.json`.
- `server/src/catalog/catalog-tables.ts` (a tabela no `GET /v1/catalog`).
- `server/src/domain/ranked/glory.ts` e o teste dele.
- `server/src/ranked/` (o serviço e os DTOs) e o `board-battle.dto.ts` (o `ranked` do resultado).
- `client/core/data/catalog.gd` e `client/core/autoload/game_data.gd` (só a leitura da tabela).

## Fora do escopo

- O ranking ([02](02-leaderboard-route.md)).
- As telas ([03](03-division-screens.md) e [04](04-ranking-screen.md)).

## Requisitos

**O catálogo**

- **RF-01:** a tabela `ranked_divisions` (modelo `RankedDivision`), com as colunas e os `CHECK` da [arquitetura](architecture.md#o-catálogo-ranked_divisions). A migration cria a tabela e insere as 5 linhas; o `seed-data/ranked_divisions.json` tem as mesmas.
- **RF-02:** a tabela entra no `GET /v1/catalog` (`catalog-tables.ts`) e o teste do catálogo confere as 5 linhas.
- **RF-03:** o jogo lê a tabela: `GameData.ranked_divisions()` (ordenada por `min_glory`) e `GameData.ranked_division(id)`.

**As regras puras**

- **RF-04:** `divisionOf(glory, divisions)` e `DIVISION_STEPS = 3`, como na arquitetura.
- **RF-05:** `scaledLoss(loss, lossPercent)`.
- **RF-06:** `gloryResult` ganha as porcentagens do atacante e do defensor.
- **RF-07:** `matchStake(attackerGlory, defenderGlory, attackerPercent)`.

**As rotas**

- **RF-08:** a busca devolve `stake: { win, loss }` (números positivos), também quando devolve de novo uma luta `pending`.
- **RF-09:** o fim (`close`) calcula `win` e `loss` pela `attacker_glory` e pela `defender_glory` gravadas na busca, com a porcentagem do atacante pela divisão da Glória gravada dele e a do defensor pela divisão da Glória dele agora.
- **RF-10:** o perfil devolve `division: { division_id, step, step_min, next_glory }`.
- **RF-11:** o resultado (`ranked` da luta e o `forfeit`) devolve `division_before` e `division`, cada um `{ division_id, step }`. A luta largada, fechada na busca seguinte, não devolve nada novo.
- **RF-12:** os DTOs novos têm a documentação do OpenAPI em pt-BR, como os outros.

## Critérios de aceite

- [x] `divisionOf(0)` dá o Bronze III, com `stepMin` 0 e `nextGlory` 100; `divisionOf(299)` dá o Bronze I, com `nextGlory` 300; `divisionOf(300)` dá a Prata III.
- [x] `divisionOf(1450)` e `divisionOf(5000)` dão o Diamante I, com `nextGlory` nulo; `divisionOf(1250)` dá o Diamante III.
- [x] `scaledLoss(30, 40)` dá 12; `scaledLoss(30, 125)` dá 38; `scaledLoss(2, 40)` dá 1.
- [x] `gloryResult(100, 100, false, false, { attacker: 40, defender: 40 })` dá `{ attackerDelta: -12, defenderDelta: 0 }`.
- [x] `gloryResult(1300, 1300, true, false, { attacker: 125, defender: 125 })` dá `{ attackerDelta: 30, defenderDelta: -19 }`.
- [x] `gloryResult(100, 100, true, false, { attacker: 40, defender: 40 })` dá `defenderDelta: -6`; com o sombra, 0.
- [x] `matchStake(1000, 1000, 100)` dá `{ win: 30, loss: 30 }`; `matchStake(100, 100, 40)` dá `{ win: 30, loss: 12 }`.
- [x] Na e2e, a busca devolve o `stake` e a derrota tira o `stake.loss`, com a porcentagem lida do catálogo (os e2e não conferem os valores de balanceamento, que o dono muda no painel).
- [x] Na e2e, se a Glória do defensor muda entre a busca e o fim, o atacante ganha o `stake.win` que a busca devolveu.
- [x] O perfil de um jogador novo devolve o primeiro degrau da primeira divisão, com o `next_glory` do tamanho do degrau; o resultado devolve a divisão antes e depois pela Glória antes e depois da luta.
- [x] O `GET /v1/catalog` traz as 5 divisões, e o jogo abre sem erro lendo o catálogo.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e as e2e do competitivo passam; a suíte inteira antes do commit.

## Como ficou

- As regras da divisão moram num arquivo novo, `server/src/domain/ranked/division.ts` (`divisionOf`, `DIVISION_STEPS`), e o `scaledLoss`, o `matchStake` e o `gloryResult` com as porcentagens no `glory.ts`.
- O `RankedService` lê as 5 divisões a cada pedido que precisa delas (`divisions()`) e as passa ao `close`. O resultado sai do `resultDto`, que calcula a divisão antes pela Glória menos o delta, também quando a luta já estava fechada.
- Os DTOs novos (`RankedDivisionDto`, `RankedDivisionPlaceDto` e `RankedStakeDto`) ficam no começo do `ranked.dto.ts`: o metadado dos decoradores lê a classe na hora, e uma classe usada antes de ser declarada quebra o boot.
- A e2e do competitivo lê as divisões do banco e calcula as perdas pela do topo, porque os jogadores de teste têm 900.000 de Glória. Ela também muda a Glória do defensor entre a busca e o fim, e confere que o atacante ganha o que a busca prometeu.
- No jogo, só a leitura: `GameData.ranked_divisions()` (pela `min_glory`) e `GameData.ranked_division(id)`, conferidas numa cena temporária contra uma cópia do servidor na porta 3101.
