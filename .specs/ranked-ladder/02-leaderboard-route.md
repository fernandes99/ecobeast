# 02. A rota do Ranking

- **Status:** concluída
- **Depende de:** [01-divisions-rules](01-divisions-rules.md)

## Contexto

O jogo precisa de uma rota que diga quem são os melhores em Glória, em que posição o jogador está e quem está logo à frente dele.

## Escopo

- `server/src/ranked/` (o controller, o serviço e os DTOs).

## Fora do escopo

- A tela do Ranking ([04](04-ranking-screen.md)).

## Requisitos

- **RF-01:** `GET /v1/me/ranked/leaderboard`, com login, devolve:
  - `entries`: os 50 primeiros, cada um com `position`, `name`, `glory`, `division_id`, `step`, `team` (`[{ species_id, level }]`, os 3 na ordem dos lugares) e `is_me`;
  - `me`: a sua `position`, `glory`, `division_id`, `step` e `ahead` (`{ name, glory }` de quem está logo à frente, ou nulo em 1º); ou `me` nulo sem perfil ou sem o time completo.
- **RF-02:** entram só os perfis com o time completo, na ordem e com as posições da [arquitetura](architecture.md#o-ranking). O nome vazio vira o nome padrão, como na busca.
- **RF-03:** a rota não cria o perfil (quem nunca abriu a tela de Batalha recebe `me` nulo) e não muda nada no banco.
- **RF-04:** a resposta tem a documentação do OpenAPI em pt-BR.

## Critérios de aceite

- [x] Com 3 jogadores de 500, 500 e 300 de Glória, as posições são 1, 1 e 3, e o de 300 tem `ahead` com 500 de Glória.
- [x] Um jogador com o time incompleto não aparece em `entries` e recebe `me` nulo.
- [x] Com mais de 50 perfis, `entries` tem 50 e o 60º recebe a sua posição em `me` (pela leitura do código: criar 60 jogadores na e2e passaria do tempo; o `LIMIT 50` e o `count` são independentes).
- [x] O 1º recebe `ahead` nulo.
- [x] `npm run lint`, `npm run typecheck`, `npm test` e as e2e do competitivo passam; a suíte inteira antes do commit.

## Como ficou

- A rota mora no `RankedController` e o `RankedService.leaderboard` faz uma consulta para os 50 primeiros (com o nome do jogador), uma para os times deles e, para quem pede, a contagem de quem tem mais Glória e quem está logo à frente.
- A posição de cada linha é a da primeira linha com a mesma Glória mais 1, o que dá a mesma posição da contagem porque a lista vem do topo.
- A e2e do competitivo cria 4 jogadores com 950.000 de Glória, acima dos outros testes e de quem joga de verdade: dois empatados em 1º, um em 3º e um sem o time completo, que não aparece e recebe `me` nulo.
