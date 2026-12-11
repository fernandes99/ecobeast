# energy — arquitetura

O desenho que as três fases compartilham. As regras moram no servidor. O jogo só mostra o que o servidor devolve e conta o relógio até o próximo ponto.

## Os valores: `energy_rules`

Uma tabela de design no schema `ecobeasts`, com **uma linha só** (`id = 1`, `CHECK (id = 1)`), editável pelo painel do Supabase. Uma tabela de uma linha é o jeito mais simples de deixar esses números editáveis sem publicar o app de novo, como pede a regra dos dados de design ([game-data/architecture.md](../game-data/architecture.md)).

| Coluna | Tipo | Valor inicial | Regra |
| --- | --- | --- | --- |
| `id` | int | 1 | `CHECK (id = 1)` |
| `max_energy` | int | 10 | `CHECK ≥ 1`. O tempo só recarrega até aqui |
| `regen_seconds` | int | 600 | `CHECK ≥ 1`. Quanto tempo leva para voltar 1 ponto |
| `battle_cost` | int | 1 | `CHECK ≥ 1`. Quanto cada luta gasta |
| `level_up_energy` | int | 5 | `CHECK ≥ 0`. Quanto cada nível de Domador ganho dá, sem passar de `max_energy` |
| `refill_energy` | int | 10 | `CHECK ≥ 1`. Quanto uma recarga com Pérolas dá |
| `refill_pearl_price` | int | 20 _(a revisar)_ | `CHECK ≥ 1`. O preço da recarga em Pérolas |
| `energy_cap` | int | 99 _(a revisar)_ | `CHECK ≥ max_energy`. O máximo que a recarga deixa juntar |

Como toda tabela nova do catálogo, ela muda junto o `server/prisma/schema.prisma`, o `server/src/catalog/catalog-tables.ts`, o `res://core/data/catalog_schema.gd`, o `.specs/game-data/architecture.md` e o `server/prisma/seed-data/energy_rules.json`, e entra no `GET /v1/catalog`. O `CatalogValidator` do jogo confere que ela tem uma linha.

## O estado: `players.energy` e `players.energy_at`

| Coluna | Tipo | Regra |
| --- | --- | --- |
| `energy` | int, padrão 10 | `CHECK ≥ 0`. O saldo guardado, sem o tempo que passou desde `energy_at` |
| `energy_at` | timestamptz, padrão agora | A hora a partir da qual o tempo conta |

A migration cria as duas colunas com o padrão, então todo jogador que já existe começa com 10.

## A conta: `domain/energy/energy.ts`

Uma função pura, com testes de unidade:

```ts
currentEnergy(stored: number, at: Date, now: Date, rules: EnergyRules)
  → { energy: number; at: Date; nextAt: Date | null }
```

1. Se `stored ≥ max_energy`, o tempo não conta: devolve `stored`, `at = now` e `nextAt = null`.
2. Senão, `k = floor((now − at) / regen_seconds)` e `energy = min(max_energy, stored + k)`.
3. Se `energy` chegou a `max_energy`, devolve `at = now` e `nextAt = null`. Senão, devolve `at = at + k × regen_seconds` e `nextAt = at + regen_seconds`, o que guarda o pedaço de tempo que já passou para o próximo ponto.

Quem muda o saldo (gasto, nível, recarga ou teste) sempre parte do `currentEnergy` e grava o `energy` e o `energy_at` que ele devolveu, já com a mudança aplicada. Para não perder o pedaço de tempo já passado, a regra é:

- **Ao gastar com o saldo em `max_energy` ou acima,** e a energia cai abaixo do máximo: `energy_at = now`. O primeiro ponto volta em `regen_seconds`.
- **Ao gastar abaixo do máximo:** `energy_at` fica o `at` devolvido. O relógio não volta ao zero.
- **Ao somar (nível ou recarga):** `energy_at` fica o `at` devolvido. Se o saldo chegar a `max_energy` ou passar, o tempo para, como no passo 1.

## Mexer no saldo: o `EnergyService`

Uma função de leitura, `readEnergy(prisma, playerId, rules, now)`, sem gravar nada, serve ao `GET /v1/me`, ao Explorar e à conferência do começo de cada luta.

Uma função de gasto, que abre uma transação curta só dela (a luta mora na memória do servidor, no `BattleStore`, e não no banco):

```ts
spendEnergy(prisma, playerId, rules, now) → { energy, nextAt }
```

1. Lê `energy` e `energy_at` travando a linha (`SELECT … FOR UPDATE` pelo `$queryRaw`), para que dois pedidos ao mesmo tempo não gastem o mesmo ponto.
2. Calcula o `currentEnergy`. Se ele for menor que `battle_cost`, lança `NO_ENERGY` (409, "Sem energia.").
3. Grava o saldo novo, soma `battle_cost` ao contador `energy_spent` e devolve o saldo e o `nextAt`.

## Onde a energia é gasta

Nas quatro rotas que começam uma luta do jogador, o `BoardBattleService` faz assim:

1. **Primeiro,** o `readEnergy`. Com menos de `battle_cost`, lança `NO_ENERGY` antes de qualquer outra conferência e antes de tirar o Ecobeast ou o Domador do mapa (`takeSpawn`, `takeHostile`, a saída do Domador NPC).
2. **Depois,** as conferências de hoje (equipe, posição, nada no hexágono, Domador esperando, Arena trancada). Se a luta for recusada por qualquer uma delas, nada é gasto.
3. **Por último,** o `spendEnergy`, logo antes do `begin`. Ele só falha se dois pedidos da mesma conta chegarem juntos com 1 ponto. Nesse caso, o segundo recebe "Sem energia." e o Ecobeast que ele já tinha tirado do mapa se perde, o que é aceitável para um caso tão raro.

| Rota | Gasta? |
| --- | --- |
| `POST /v1/me/board-battle/wild` (selvagem e hostil) | Sim |
| `POST /v1/me/board-battle/tamer` (Domador NPC do mapa sorteado) | Sim |
| `POST /v1/me/board-battle/island-tamer` (Domador fixo da ilha) | Sim |
| `POST /v1/me/board-battle/challenge` (Desafiar) | Sim |
| As três primeiras com `god: true` (modo deus do F4, que só existe com `ENABLE_TEST_BATTLE`) | Não |
| `board-battle` e `skill-test` (lutas de teste), `ranked` (Glória), `league/fight` (Liga) | Não |

O `409 NO_ENERGY` vem **antes** dos outros `409` de cada rota, para o jogo saber que o problema é a energia.

A resposta das quatro rotas (`BoardBattleResponseDto`) ganha `energy` e `energy_next_at` (ISO ou `null`), para a pílula ficar certa sem pedir o perfil de novo.

## Explorar fechado com 0

`POST /v1/me/exploration` lê a energia sem gastar. Com menos de `battle_cost`, ele responde `409 NO_ENERGY` e não gera o mapa, para o mapa sorteado e para a ilha fixa. A conta é feita antes de gerar o mapa, porque gerar o mapa é o pedido mais pesado do servidor.

## Os pontos do nível

No `TamerLevelService.award`, quando o Domador ganha `n ≥ 1` níveis, a energia sobe `n × level_up_energy`, sem passar de `max_energy`. Se o saldo já estiver em `max_energy` ou acima (por recarga), ele não muda. O `award` passa a ler `energy` e `energy_at` junto com `xp` e `level`, e grava os dois no mesmo `update` do jogador. O resultado (`progress`) ganha `energy_gained` (0 quando nada mudou) para a tela de resultado mostrar "+5 de energia".

O fim da luta devolve `energy` e `energy_next_at` já com esses pontos. É com eles que o jogo decide se volta ao Hub.

## A recarga com Pérolas

`POST /v1/me/energy/refill`, sem corpo, numa transação:

1. Calcula o `currentEnergy`. Se `energia + refill_energy > energy_cap`, responde `409` "A energia já está no máximo." e nada muda.
2. Chama o `changePearls(tx, playerId, −refill_pearl_price, { reason: 'energy' })`. Com saldo curto, ele lança o `409` "Pérolas insuficientes." de sempre.
3. Soma `refill_energy` ao saldo, que pode passar de `max_energy` até `energy_cap`, e soma `refill_energy` ao contador `energy_bought`.
4. Devolve o `player`.

O enum `pearl_reason` ganha o valor `energy`, com `item_id` e `quantity` vazios. A [premium-currency/architecture.md](../premium-currency/architecture.md) ganha uma linha dizendo isso.

## O perfil

`PlayerDto` (e o `GET /v1/me`) ganha:

- `energy`: o saldo calculado agora, com o tempo que passou.
- `energy_next_at`: a hora do próximo ponto (ISO), ou `null` com o saldo em `max_energy` ou acima.

O `Player` do jogo (`client/domain/models/player.gd`) lê os dois.

## Os contadores

Duas linhas novas em `counters`, nos próximos ids livres, com `subject` `none`:

| Slug | Nome | Conta |
| --- | --- | --- |
| `energy_spent` | Energia gasta | Os pontos gastos em lutas |
| `energy_bought` | Energia comprada | Os pontos ganhos por recarga com Pérolas |

Elas servem para o dono validar o jogo pelo painel do Supabase. O Perfil não precisa mostrá-las.

## A rota de teste

`POST /v1/me/debug/energy` com `energy` de 0 a `energy_cap` grava o saldo com `energy_at = now` e devolve o `player`. Como a `debug/coins`, ela só existe com `ENABLE_TEST_BATTLE` e não conta nos contadores.

## No jogo

- **O relógio:** o jogo guarda o `energy_next_at` que recebeu e conta para baixo pela hora do aparelho. Ao chegar a zero, ele pede o `GET /v1/me` de novo. Não soma o ponto sozinho, porque quem decide é o servidor.
- **O erro `NO_ENERGY`:** qualquer rota que o devolva abre o aviso "Sem energia", com o relógio e o botão de recarga (fase 3).
- **Fim da luta com 0:** se a luta veio de Explorar (selvagem, Domador do mapa ou da ilha) e o fim traz `energy` menor que `battle_cost`, o `_exits_to_hub()` da `board_battle_screen.gd` passa a valer `true`, e o resultado mostra "Sem energia." acima do botão.
- **O ícone** é novo (`res://assets/ui/hud_icons/energy.png`) e não pode lembrar o ícone do Elemento Volt, para ninguém achar que é um Elemento. Ele sai da prévia da fase 2.

## O que mudou na implementação

- **O serviço:** a leitura e o gasto moram no `EnergyService` (`server/src/energy/energy.service.ts`, no `EnergyModule`), e não em funções soltas num `energy.ts`. O `readEnergy` virou `read` e `requireBattle` (que lança o `NO_ENERGY`), o `spendEnergy` virou `spendBattle`, e a recarga e a rota de teste são o `refill` e o `set`. A conta pura continua em `server/src/domain/energy/energy.ts` (`currentEnergy`, `changeEnergy` e `levelUpGain`).
- **As rotas** da recarga (`POST /v1/me/energy/refill`) e de teste (`POST /v1/me/debug/energy`) ficam no `PlayerController`, junto das outras de `/v1/me`. A rota de teste recusa com `400` "Energia fora do limite." um saldo acima de `energy_cap`.
- **O Explorar sem equipe:** o `POST /v1/me/exploration` de quem ainda não tem equipe (a introdução) não confere a energia, porque ali não há luta.
- **O fim da luta** devolve a energia lida na hora (com os pontos do nível), e o começo devolve a do gasto. As lutas que não gastam devolvem `energy: null`.
- **Um painel só:** o aviso "Sem energia" e a recarga são o mesmo `EnergyPanel` (`client/ui/components/energy_panel.gd`), aberto com o título "Sem energia" quando o jogador tentou lutar ou explorar. A pílula da Home é a `HubEnergy` (`client/screens/hub/hub_energy.gd`), logo abaixo da pílula das moedas, com o relógio embaixo. O botão Explorar fica apagado mas tocável, para abrir o aviso. A pílula não tem um "+" à parte: tocar nela inteira abre o painel, com o Recarregar (o `EnergyRefillPanel` e o `NoEnergyDialog` da spec viraram esse painel). O botão do painel diz "Recarregar ◌ 20", e o "+10" fica no texto de cima, porque os dois juntos não cabiam.
- **O ícone** é o raio em pixel art que o dono mandou (`hud_icons/energy.png`), e não um desenho novo.
