# 04. A Liga no prédio

- **Status:** concluída (falta o dono montar a Liga e conferir)
- **Depende de:** [03-milestones](03-milestones.md), [npc-fixed-teams](../npc-fixed-teams/)

## Contexto

Ver o [README](README.md) e a [arquitetura](architecture.md). Esta fase traz a maratona: 4 Guardiões e o Campeão, 5 lutas seguidas, sem cura no meio e com a Mochila valendo, com a tentativa guardada no servidor.

## Requisitos

- **RF-01:** a migration `league` cria:
  - `leagues` (o nome, a sala, `required_badges` com padrão 12);
  - `league_members` (`position` de 1 a 5, `tamer_id` único);
  - `player_league_runs` (a tentativa, uma por Domador, com o `fighting` da luta da vez em andamento);
  - `player_league_wins` (o Hall da Fama, com a equipe em jsonb);
  - a fonte de XP `league_champion` (3.000).
- **RF-02:** a regra pura `leagueStep(position, result)`: a vitória passa ao próximo, a vitória contra o 5 é Campeão, e a derrota termina.
- **RF-03:** `POST /v1/me/league/fight` começa a luta do membro da vez, criando a tentativa. Dá 409 "A Liga ainda está trancada." com menos insígnias que o pedido, e "Monte a Liga no painel antes." sem a Liga ou sem os 5. `POST /v1/me/league/abandon` apaga a tentativa.
- **RF-04:** no fim da luta da Liga:
  - a vitória sobe a posição;
  - a vitória contra o Campeão grava a linha do Hall da Fama com a equipe, toda vez, e paga o `league_champion` só na primeira;
  - a derrota apaga a tentativa e encerra a exploração;
  - o XP de Domador de cada luta é o `island_tamer_win` na primeira vitória contra o membro e o `island_tamer_rematch` depois;
  - a resposta traz `league: {next_position, champion}`.
- **RF-05:** encerram a tentativa:
  - a cura (`POST /v1/me/heal`, que é também a da máquina);
  - trazer e guardar no Santuário;
  - começar qualquer outra luta, menos a de teste de Técnica.
  
  Entrar num mapa e mudar a ordem da equipe não encerram.
- **RF-05b:** a luta da Liga largada no meio (o app fechou, a luta expirou ou o Desafiar foi pedido de novo) conta como derrota: a próxima começa do 1. A luta que sobra depois do Desistir, da cura ou de outra luta não vale, nem grava o Hall da Fama. O `/v1/me` traz a tentativa (`league_run`).
- **RF-06:** o NPC da Liga pela rota da ilha dá 409 "Desafie a Liga pela placa.".
- **RF-07:** a placa (`GET /v1/me/interiors/:id/gate`) da sala da Liga traz `kind: 'league'`, os membros, a tentativa, as insígnias e a avaliação contra o Campeão.
- **RF-08:** no jogo:
  - a sala da Liga tem a placa "Luta N de 5" e o botão Mochila;
  - só o membro da vez luta depois da fala, e os outros só falam;
  - antes de curar, trazer ou guardar um Ecobeast ou começar outra luta (também a de um Domador numa sala e o Desafiar da Viagem) com a tentativa em andamento, o jogo pergunta "Isso encerra a sua tentativa na Liga. Continuar?";
  - a placa da porta da Liga mostra as insígnias que faltam, a regra das 5 lutas, a luta da vez e a avaliação, e "A Liga ainda está trancada.";
  - o Desistir pergunta antes;
  - o fim da luta mostra "Guardião N de 4 vencido", "Você é Campeão da Liga!" ou "A sua tentativa na Liga acabou.", e a derrota volta ao Hub.

## Critérios de aceite

- [x] Os testes de unidade do `leagueStep` e do XP de Campeão.
- [x] O e2e `league.e2e-spec.ts`: a Liga trancada, a tentativa, a cura que encerra, a ordem e o mapa que não encerram, a placa, a rota da ilha recusada, o Campeão com o XP, a revanche sem o XP, a derrota e o Desistir, a luta largada no meio, a luta que sobra sem tentativa, trazer, guardar e outra luta.
- [x] Uma cena sem janela confere o aviso sem tentativa, a leitura da resposta da Liga e que as telas compilam.
- [ ] O dono monta a Liga (a sala, os 5 Domadores e a linha em `leagues` e `league_members`) e a joga.

## Notas da implementação

- Uma Liga só por enquanto: a rota pega a de menor id. O e2e cria a dele com o id negativo, para vir antes da do dono.
- No modo deus, a tentativa avança, para testar, mas não paga XP de Domador.
- O servidor não devolve `league_run_ended`: o jogo zera a tentativa sozinho depois do aviso aceito.
- Para montar a Liga:
  1. Monte a sala no modo Interiores do F2, com os 5 NPCs.
  2. Ponha o prédio com essa sala numa ilha e publique.
  3. Crie os 5 Domadores em `tamers` (com `counts_for_unlock` falso).
  4. Crie a linha em `leagues` (o nome e a sala) e as 5 em `league_members`, pelo painel.
