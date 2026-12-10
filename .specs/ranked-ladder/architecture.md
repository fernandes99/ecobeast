# ranked-ladder: arquitetura

As regras continuam no servidor, em funções puras com testes em `server/src/domain/ranked/`. O jogo lê os nomes e as cores das divisões no catálogo, mas a divisão de cada jogador e a Glória vêm prontas do servidor.

## O catálogo: `ranked_divisions`

Uma tabela de referência, na migration `ranked_divisions`, com as 5 linhas inseridas pela própria migration e pelo `seed-data/ranked_divisions.json`, como as outras tabelas do catálogo ([game-data/architecture.md](../game-data/architecture.md)). Entra no `GET /v1/catalog` pelo `catalog-tables.ts`.

| Coluna | Tipo | Observação |
| --- | --- | --- |
| id | int | 1 a 5, na ordem |
| slug | string | `bronze`, `silver`, `gold`, `platinum`, `diamond` |
| name | string | Bronze, Prata, Ouro, Platina, Diamante |
| min_glory | int | O começo da divisão: 0, 300, 600, 900, 1.200. Único e crescente com o id; o da primeira é 0 |
| step_glory | int | O tamanho de cada degrau: 100 em todas |
| loss_percent | int | Quanto da perda normal uma derrota tira: 40, 60, 80, 100, 125 |
| color_hex | string | A cor do escudo: `#C07A45`, `#A9B6C4`, `#E8B830`, `#4FC3B8`, `#7FA8FF` |

`CHECK` à mão no SQL: `min_glory >= 0`, `step_glory >= 1`, `loss_percent` de 1 a 300.

Cada divisão tem 3 degraus (a constante `DIVISION_STEPS = 3`), contados do III (o primeiro) ao I. O último degrau da última divisão não tem fim.

## Regras puras (`server/src/domain/ranked/`)

### `divisionOf(glory, divisions)`

`divisions` vem do catálogo, ordenada por `min_glory`. A divisão é a última com `min_glory <= glory`. O degrau é `3 − min(floor((glory − min_glory) / step_glory), 2)`, então 3 é o III e 1 é o I. Devolve:

- `divisionId` e `step` (3, 2 ou 1);
- `stepMin`: a Glória em que o degrau começa;
- `nextGlory`: a Glória do próximo degrau (o I sobe para o III da divisão seguinte), ou nulo no Diamante I.

### `scaledLoss(loss, lossPercent)`

`max(1, round(loss × lossPercent / 100))`.

### `gloryResult` (muda)

```
gloryResult(attacker, defender, attackerWon, shadow, percents: { attacker, defender })
```

- vitória: `attackerDelta = win`; `defenderDelta = −scaledLoss(floor(win / 2), percents.defender)`, ou 0 com o sombra;
- derrota: `attackerDelta = −scaledLoss(loss, percents.attacker)`; `defenderDelta = 0`.

`win` e `loss` continuam saindo do `gloryStake(attacker, defender)`. O `applyGlory` continua não deixando a Glória abaixo de 0.

### `matchStake(attackerGlory, defenderGlory, attackerPercent)`

`{ win, loss }` para o VS: `win` do `gloryStake` e `loss = scaledLoss(gloryStake.loss, attackerPercent)`. É o que `gloryResult` dá ao atacante com as mesmas Glórias.

## O servidor

- **Ler as divisões:** o `RankedService` lê `ranked_divisions` uma vez por pedido (são 5 linhas), ordenadas por `min_glory`.
- **A busca** (`POST /v1/me/ranked/match`) devolve também `stake: { win, loss }`, calculado pelo `matchStake` com a `attacker_glory` e a `defender_glory` gravadas na luta e a porcentagem da divisão da `attacker_glory`.
- **O fim** (`close`): `win` e `loss` saem da `attacker_glory` e da `defender_glory` gravadas na busca, não da Glória de agora. A porcentagem do atacante vem da divisão da `attacker_glory` gravada, e a do defensor da divisão da Glória dele agora (é a Glória que ele vai perder). O `applyGlory` continua sobre a Glória de agora dos dois.
- **O perfil** (`GET /v1/me/ranked` e o `PUT` do time) devolve `division: { division_id, step, step_min, next_glory }`.
- **O resultado** da luta (`ranked` na resposta do tabuleiro e o `POST /v1/me/ranked/forfeit`) devolve `division_before` e `division`, cada um `{ division_id, step }`, pela Glória antes e depois.
- **O ranking:** `GET /v1/me/ranked/leaderboard` ([02](02-leaderboard-route.md)).

### O ranking

Entram os perfis com o time completo (`team_level_sum` não nulo), em ordem de Glória decrescente e, no empate, pelo `player_id`. A posição é `1 + quantos têm mais Glória`, então empates dividem a posição. Duas consultas no índice de (`glory`, `team_level_sum`):

1. Os 50 primeiros, com o nome do jogador e o time (`ranked_team_slots` com o `species_id` e o `level` de cada `creature_instances`).
2. Para quem pede, se tem o time completo: a posição (`count` de quem tem mais Glória) e quem está logo à frente (o de menor Glória acima da sua, e no empate o primeiro pelo `player_id`).

## O jogo

- `Catalog`/`GameData` ganham `ranked_divisions()` e `ranked_division(id)`.
- Os modelos `RankedProfile`, `RankedMatch` (o cartão do adversário) e o resultado ganham a divisão e o `stake`; um modelo novo para o ranking.
- O escudo da divisão é o componente `DivisionBadge` (`DivisionBadge.make(division_id, step, side)`, em `screens/ranked/`), desenhado pelo código: o escudo na `color_hex`, o aro mais escuro e o numeral romano no meio.
- A tela nova do Ranking em `res://screens/ranked/`, aberta pelo rodapé da tela de Batalha e pelo toque no cartão da Glória.
