# 01. As rotas da Arena e da Liga no editor

- **Status:** concluída
- **Depende de:** [arenas-league](../arenas-league/), [npc-fixed-teams](../npc-fixed-teams/)

## Contexto

Ver o [README](README.md). Esta fase dá ao F2 as rotas que leem e gravam a Arena ou a Liga de uma sala, numa ilha, e deixa a janela Domador editar o Mestre e os 5 da Liga.

## Requisitos

As rotas ficam sob `/v1/editor`, só para quem está em `MAP_EDITOR_USER_IDS`, como as outras do editor. "O local" é a sala `:interiorId` na ilha `:islandId`.

- **RF-01:** `GET /v1/editor/islands/:islandId/venues/:interiorId` devolve:
  - `kind`: `'none'`, `'arena'` ou `'league'`. É `'arena'` se a ilha tem uma Arena com essa sala, `'league'` se a Liga é dessa sala, e `'none'` nos outros casos;
  - `arena`, ou nulo:
    - `name`, `position`, `badge_slug`, `badge_color`, `level_cap` e `marks` (`ground_effect_id` e `count`);
    - `boss_npc_id`;
    - `winners`, quantos jogadores têm a insígnia;
  - `league`, ou nulo:
    - `name`, `required_badges` e `members` (os `npc_id` das posições 1 a 5);
    - `winners`, quantas linhas há no Hall da Fama;
    - `runs`, quantas tentativas estão em andamento;
  - `other_league`: o nome da Liga de outra sala, se existir (nulo se não);
  - `other_arena`: a Arena de outra ilha com esta sala, com `name` e `island_name` (nulo se não há);
  - `positions`: as ordens já usadas pelas outras Arenas da ilha, cada uma com o `id` e o nome;
  - `orphans`: as Arenas da ilha sem prédio, as de uma sala que nenhuma peça do rascunho salvo nem do mapa publicado da ilha abre, cada uma com os campos inteiros de `arena`, para a janela preencher o formulário ao mover;
  - `npcs`: os NPCs postos na sala (`interior_npcs`), na ordem da sala. Cada um traz:
    - `npc_id` e `name`;
    - `tamer`: nulo, ou `{island_id, island_name, creatures}`, com o número de Ecobeasts da equipe.
- **RF-02:** `PUT /v1/editor/islands/:islandId/venues/:interiorId` grava o local numa transação. O corpo traz `kind`, `arena` (com `kind: 'arena'`), `league` (com `kind: 'league'`) e `confirm_loss` (opcional, falso por padrão).
  - **Com `kind: 'arena'`**, cria ou atualiza a Arena da ilha com essa sala e troca as marcas.
    - Com `move_arena_id`, uma das `orphans`, essa Arena passa para esta sala (o mesmo id, as insígnias ficam) e recebe o resto do corpo. A sala não pode ter já uma Arena da ilha nem ser a da Liga.
    - O `arena` traz `name`, `position`, `badge_slug`, `badge_color`, `level_cap` (nulo ou de 1 a 100), `marks` e `boss_npc_id`.
    - Se a sala era a da Liga, a Liga sai.
  - **Com `kind: 'league'`**, cria ou atualiza a Liga dessa sala e troca os 5 membros.
    - O `league` traz `name`, `required_badges` (1 ou mais) e `members`, os 5 `npc_id` na ordem.
    - Se a ilha tinha uma Arena com essa sala, a Arena sai.
  - **Com `kind: 'none'`**, a Arena e a Liga do local saem.
  - Responde o mesmo corpo do GET, já gravado.
- **RF-03:** o PUT recusa com 400 ou 409, sem gravar nada:
  - **A ilha:** a ilha não existe (404 "Ilha não encontrada.").
  - **A sala de outra ilha:** com `kind` `'arena'` ou `'league'`, a sala já é a Arena de outra ilha (409 "Esta sala já é a Arena <nome>, da ilha <ilha>."), porque a placa da porta acha a Arena pela sala.
  - **A sala:**
    - a sala não existe (404 "Interior não encontrado.");
    - nenhuma peça do rascunho salvo nem do mapa publicado da ilha abre essa sala (409 "Salve a ilha com um prédio nesta sala antes.").
  - **O nome** fica fora de 1 a 40 letras depois de tirar os espaços das pontas.
  - **A ordem** é menor que 1, ou já é de outra Arena da ilha (409 "A ilha já tem a Arena 2: <nome>.").
  - **O símbolo** foge do formato `^[a-z0-9_]{1,40}$`.
  - **A cor** não é `#RRGGBB`.
  - **As marcas:**
    - uma marca que não existe;
    - uma marca repetida;
    - um `count` fora de 1 a 12.
  - **O Mestre:**
    - ele não é um NPC da sala (409 "O Mestre tem de estar nesta sala.");
    - ele não é Domador desta ilha com pelo menos um Ecobeast (409 "Faça <nome> Domador antes, com a equipe.");
    - ele já é Mestre de outra Arena (409 "<nome> já é Mestre da Arena <outra>.").
  - **A Liga:**
    - já existe uma Liga de outra sala (409 "Já existe a Liga <nome>: só pode haver uma.");
    - `required_badges` é menor que 1;
    - os membros não são 5 NPCs diferentes da sala, todos Domadores (de qualquer ilha) com equipe (409 "Faça <nome> Domador antes, com a equipe.").
  - **Um membro de duas coisas:** um membro da Liga que já é Mestre de uma Arena, ou o contrário (409 "<nome> já é Mestre da Arena <outra>.").
  - **O que se perde:**
    - a gravação apagaria uma Arena com `winners` maior que 0, ou uma Liga com `winners` ou `runs` maior que 0;
    - e o `confirm_loss` não veio verdadeiro;
    - então responde 409 "Isso apaga a insígnia de N jogadores." ou "Isso apaga N vitórias do Hall da Fama e M tentativas.". A janela pede confirmação e manda de novo com `confirm_loss`.
- **RF-04:** a janela Domador:
  - **O que muda:** o `PUT /v1/editor/tamers/:npcId` passa a aceitar o Mestre de uma Arena e um membro da Liga. Muda o formato, a equipe e o "conta para abrir"; a ilha não muda, como hoje.
  - **O que continua recusado:** o `DELETE` recusa os dois, com 409 "<nome> é Mestre da Arena <nome>: tire pela janela Arena / Liga." e "<nome> é da Liga <nome>: tire pela janela Arena / Liga.".
  - **O DTO:** o `TamerDto` ganha `league_name` (nulo se não é da Liga).

## Critérios de aceite

- [x] Testes de unidade das regras puras novas: a conferência dos 5 membros e a mensagem do que se perde.
- [x] Um e2e `test/venues-editor.e2e-spec.ts` (no grupo próprio `e2e-league-writer`, que roda depois dos que gravam no catálogo, porque cria a Liga pela rota, que recusa uma segunda) cobre:
  - o GET de uma sala sem nada;
  - criar uma Arena com marcas e o Mestre, e editar o símbolo e a ordem;
  - a ordem repetida;
  - o Mestre que não é Domador;
  - mover uma Arena sem prédio para outra sala, com as insígnias ficando;
  - mudar para Liga com a confirmação: uma Arena com insígnia dá 409 sem `confirm_loss` e grava com ele;
  - os 5 membros;
  - a segunda Liga recusada;
  - `kind: 'none'`;
  - a sala que não está na ilha;
  - a janela Domador editando o Mestre e recusando apagá-lo.
- [x] Rotas no OpenAPI com a descrição em pt-BR.

## Tarefas

- [x] O `VenuesEditorController` e o `VenuesEditorService` em `server/src/editor/`, com os DTOs.
- [x] As regras puras em `server/src/domain/` (a conferência do corpo e o texto do que se perde).
- [x] O `TamersEditorService`: o `checkEditable` sem barrar o Mestre, o `remove` barrando o membro da Liga e o `league_name`.
- [x] O e2e.
