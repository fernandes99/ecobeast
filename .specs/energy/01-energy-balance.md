# 01. A energia no servidor

- **Status:** concluída (conferida pelo dono no jogo em 2026-12-11)
- **Depende de:** [README](README.md), [architecture.md](architecture.md), [tamer-level](../tamer-level/README.md)

## Contexto

Antes de qualquer tela, o servidor precisa guardar a energia, recarregá-la com o tempo, gastá-la nas lutas, fechar o Explorar com 0 e dar os pontos do nível. Esta fase faz tudo isso, mais a rota de teste que a fase 2 usa no F5.

## Escopo

- `server/prisma/schema.prisma` e a migration `energy`, escrita à mão e aplicada com `migrate deploy`: a tabela `energy_rules` com a linha 1, `players.energy` e `players.energy_at`, e os contadores `energy_spent` e `energy_bought`.
- `server/prisma/seed-data/energy_rules.json` e `counters.json`, com os mesmos valores da migration.
- `server/src/domain/energy/energy.ts` (o `currentEnergy`, puro) e os testes de unidade dele.
- `server/src/energy/energy.ts` (o `spendEnergy` e o `readEnergy`).
- `server/src/board-battle/`: o gasto nas rotas `wild`, `tamer`, `island-tamer` e `challenge`, e `energy` e `energy_next_at` na resposta.
- `server/src/exploration/`: o `409 NO_ENERGY` no `POST /v1/me/exploration`.
- `server/src/tamer-level/tamer-level.service.ts`: os pontos do nível e o `energy_gained`.
- `server/src/player/`: `energy` e `energy_next_at` no `PlayerDto`, e a rota `debug/energy`.
- `server/src/catalog/catalog-tables.ts` (o `energy_rules` no catálogo).
- No jogo, só os dados, sem tela: `catalog_schema.gd`, o `CatalogValidator`, o `Player` com `energy` e `energy_next_at`, e o `debug_set_energy` no `GameService`, no `ApiGameService` e na `Session`.
- `.specs/glossary.md` (a Energia) e `.specs/game-data/architecture.md` (o `energy_rules`).

## Fora do escopo

- A pílula, o aviso "Sem energia", a volta ao Hub e o F5 ([02](02-energy-hud.md)).
- A recarga com Pérolas ([03](03-energy-refill.md)).

## Requisitos

- **RF-01:** a tabela `energy_rules`, as colunas do `players` e os contadores, com os `CHECK` e os valores da [arquitetura](architecture.md). Todo jogador que já existe fica com 10.
- **RF-02:** o `currentEnergy` segue os três passos da [arquitetura](architecture.md#a-conta-domainenergyenergyts), com testes para: saldo cheio, um ponto voltando, vários pontos voltando, o teto de `max_energy`, o pedaço de tempo guardado, e o saldo acima do máximo que não recarrega.
- **RF-03:** as rotas `wild`, `tamer`, `island-tamer` e `challenge` seguem os três passos da [arquitetura](architecture.md#onde-a-energia-é-gasta): conferem a energia primeiro, depois o resto, e gastam `battle_cost` logo antes do `begin`. Com saldo curto, respondem `409` "Sem energia." antes dos outros `409`, sem tirar nada do mapa. Com `god: true`, não gastam.
- **RF-04:** uma luta recusada por outro motivo (posição, sem equipe, nada no hexágono, Domador esperando) não gasta energia.
- **RF-05:** dois pedidos de luta ao mesmo tempo, com 1 ponto, deixam um passar e o outro receber "Sem energia.".
- **RF-06:** a resposta das quatro rotas traz `energy` e `energy_next_at`.
- **RF-07:** `POST /v1/me/exploration` com saldo curto responde `409` "Sem energia." sem gerar o mapa, tanto o sorteado quanto a ilha.
- **RF-08:** ganhar `n` níveis de Domador soma `n × level_up_energy`, sem passar de `max_energy`, e não muda um saldo que já está no máximo ou acima. O `progress` traz `energy_gained`, e o fim da luta traz `energy` e `energy_next_at` já com eles.
- **RF-09:** o `PlayerDto` e o `GET /v1/me` trazem `energy` (calculada agora) e `energy_next_at`.
- **RF-10:** `POST /v1/me/debug/energy` com `energy` de 0 a `energy_cap` grava o saldo e devolve o `player`. Fora desse intervalo, dá 400. Sem `ENABLE_TEST_BATTLE`, dá 404.
- **RF-11:** o `GET /v1/catalog` traz `energy_rules`, e o jogo o lê.

## Critérios de aceite

- [x] Os testes de unidade do `currentEnergy` passam.
- [x] Um Domador novo, e um que já jogava, têm 10 de energia.
- [x] Com 10, uma luta selvagem deixa 9 e `energy_next_at` daqui a 10 minutos. Com o relógio adiantado 25 minutos no teste, o perfil mostra 10.
- [x] Com 3, uma luta deixa 2 e mantém o tempo que já tinha passado para o próximo ponto.
- [x] Com 0, as quatro rotas e o `POST /v1/me/exploration` dão "Sem energia." e não mudam nada.
- [x] Uma luta selvagem recusada por "Nada por aqui." não gasta energia.
- [x] Subir 1 nível com 2 de energia deixa 7, e com 8 deixa 10. Com 15, continua 15.
- [x] A Glória, a Liga, as lutas de teste e o modo deus não gastam energia.
- [x] O contador `energy_spent` soma 1 a cada luta.
- [x] Os e2e das quatro rotas, da exploração, do nível, do perfil e do catálogo passam, e a suíte e2e inteira também. _(Em 2026-12-11, os da energia passaram; na suíte inteira, as 16 falhas foram do banco compartilhado com as outras sessões, com o limite de 200 conexões e as 4 tabelas que elas criaram, e passaram ao rodar de novo com menos testes ao mesmo tempo.)_
