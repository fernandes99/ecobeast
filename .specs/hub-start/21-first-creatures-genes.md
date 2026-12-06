# 21. Os 3 primeiros Ecobeasts com 3 estrelas ou mais

- **Status:** concluída
- **Depende de:** [20-ecobeasts-screen](20-ecobeasts-screen.md) (as estrelas pela faixa dos Genes) e [hidden-traits/01](../hidden-traits/01-hidden-trait-chance.md) (a ordem dos sorteios da fábrica)

## Contexto

As estrelas da tela Ecobeasts seguem a faixa dos Genes: a soma dos 6 Genes (0 a 31 cada) cai em Comum (1 estrela), Incomum (2), Raro (3, a partir de 130), Épico (4) ou Excepcional (5). Com o sorteio de hoje, 76% dos Ecobeasts nascem Comuns e só 5,4% nascem Raros ou melhores.

Em 2026-12-05, o dono pediu: "Para os primeiros 3 ecos, eu devo conseguir pelo menos 3 estrelas para cima."

O Domador ganha Ecobeasts de dois jeitos: o inicial (`PlayerService.chooseStarter`) e a captura na luta selvagem. O selvagem nasce no começo da luta (`BattleRecordsService.createEnemy`), e o capturado é gravado com os Genes dele. Nenhum Ecobeast é apagado, então a quantidade que o Domador tem é a quantidade que ele já ganhou.

## Requisitos

- **RF-01:** Enquanto o Domador tiver menos de 3 Ecobeasts (somando a equipe e o Santuário), todo Ecobeast novo que ele pode ganhar nasce com a soma dos Genes de pelo menos 130, a faixa Rara: o inicial e o selvagem de cada luta selvagem.
- **RF-02:** Dentro da garantia, os Genes saem do mesmo sorteio de antes, repetido até a soma chegar a 130. Assim, a chance entre Raro, Épico e Excepcional fica a de hoje entre eles (cerca de 81%, 17% e 1,6%).
- **RF-03:** Se o sorteio repetido não chegar lá em 200 tentativas, o menor Gene sobe de 1 em 1 até a soma chegar a 130. Isso quase nunca acontece, e evita um laço sem fim.
- **RF-04:** A partir do 3º Ecobeast, o sorteio é o de antes, sem garantia.
- **RF-05:** Os Domadores NPC, as Arenas, a Liga, o competitivo e as lutas de teste não mudam: só o inicial e o selvagem recebem a garantia.
- **RF-06:** A regra mora em `src/domain/`: o mínimo pela quantidade (`minGenesTotal`) em `genes.ts` e o sorteio repetido em `createCreature`.

## Critérios de aceite

- [x] O inicial sempre nasce com 3 estrelas ou mais.
- [x] Com 1 ou 2 Ecobeasts, o selvagem da luta nasce com 3 estrelas ou mais, e o capturado fica com elas.
- [x] Com 3 ou mais, o sorteio é o de antes.
- [x] Sem a garantia, a fábrica sorteia como antes, e os testes de antes passam sem mudar.

## Desenho técnico

- `server/src/domain/rules/genes.ts`: `GUARANTEED_CREATURES = 3` e `minGenesTotal(owned)`, que devolve o mínimo da faixa Rara abaixo de 3 e 0 a partir dele.
- `server/src/domain/rules/creature-factory.ts`: `minGenesTotal?: number` em `CreateCreatureParams`. Os 6 Genes são sorteados de novo, na ordem de `STAT_SLUGS`, enquanto a soma ficar abaixo dele, até 200 vezes, antes do Temperamento.
- `server/src/player/player.service.ts`: o inicial nasce com `minGenesTotal(0)`.
- `server/src/battle/battle-records.service.ts`: `createEnemy` recebe o mínimo (0 por padrão).
- `server/src/board-battle/board-battle.service.ts`: `startWild` conta os Ecobeasts do Domador e passa `minGenesTotal(quantidade)`.

## Fora do escopo

- Mudar as faixas dos Genes para todos os Ecobeasts.
- Mostrar a garantia no jogo.

## Verificação

- `npm run lint`, `npm run typecheck`, `npm test` e `npm run test:e2e` em `server/`.

## Tarefas

- [x] Testes da regra e da fábrica, vendo falhar.
- [x] `minGenesTotal`, `createCreature`, o inicial e o selvagem.
- [x] Suíte do servidor.
