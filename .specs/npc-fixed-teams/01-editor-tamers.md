# 01. O Domador pelo F2

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [auralis/04](../auralis/04-island-tamers.md), [island-npcs](../island-npcs/), [dialogue-voices](../dialogue-voices/)

## Contexto

Ver o [README](README.md). Esta fase traz as rotas do editor que leem e gravam `tamers` e `tamer_creatures`, e a janela Domador da ferramenta NPC do F2.

## Requisitos

### Servidor

- **RF-01:** a regra pura `tamerTeamError(input, speciesIds)` (`server/src/domain/tamers/tamer-team.ts`) devolve a primeira mensagem de erro ou nulo:
  - o formato fora de 1 a 3: "O formato precisa ser 1×1, 2×2 ou 3×3.";
  - a equipe com 0 ou mais de 6: "A equipe precisa ter de 1 a 6 Ecobeasts.";
  - uma espécie fora do catálogo: "Esse Ecobeast não existe.";
  - um nível fora de 1 a 100: "O nível precisa ser de 1 a 100.";
  - a equipe menor que o formato: "Um Domador N×N precisa de pelo menos N Ecobeasts.".
- **RF-02:** `GET /v1/editor/islands/:id/tamers` devolve `{tamers: [{npc_id, tamer_id}]}`, os Domadores da ilha.
- **RF-03:** `GET /v1/editor/tamers/:npcId` devolve `{tamer}`, nulo quando o NPC não é Domador. O Domador traz:
  - `id`, `npc_id`, `island_id` e `island_name`;
  - `size` e `counts_for_unlock`;
  - `arena_name`, o nome da Arena de que ele é Mestre, ou nulo;
  - `winners`, quantos jogadores já o venceram;
  - `creatures`: `[{species_id, level}]` na ordem da posição.
  
  Um NPC que não existe dá 404 "NPC não encontrado.".
- **RF-04:** `PUT /v1/editor/tamers/:npcId` com `{island_id, size, counts_for_unlock, creatures}` cria ou troca o Domador e a equipe inteira numa transação, mantendo o id dele, e devolve o mesmo corpo do RF-03.
  - Dá 404 quando o NPC não existe.
  - Dá 400 quando a ilha não existe ("Essa ilha não existe.") ou com as mensagens do RF-01.
  - Dá 409 quando o NPC já é Domador de outra ilha ("Esse NPC já é Domador de <ilha>.") ou é Mestre de Arena ("Esse Domador é o Mestre da Arena <nome>: edite pelo painel do Supabase.").
- **RF-05:** `DELETE /v1/editor/tamers/:npcId` apaga o Domador, a equipe e as vitórias dele, e devolve `{npc_id}`.
  - Dá 404 "Esse NPC não é Domador." quando não há Domador.
  - Dá 409 com a mensagem de Mestre de Arena do RF-04.
  - Dá 409 quando uma missão "Derrote X" pede para derrotar este Domador ("Uma missão pede para derrotar este Domador: mude-a antes de tirá-lo.", ou "N missões pedem..."): sem o Domador, a missão nunca se cumpriria e poderia travar a ilha seguinte.
- **RF-06:** as rotas exigem o login e o `MAP_EDITOR_USER_IDS`, como as outras do editor (403 para quem não edita).

### No F2

- **RF-07:** o painel do NPC escolhido ganha o botão **Domador**, embaixo da Voz. Numa ilha ainda não salva (sem id), ele fica desligado, com a dica "Salve a ilha antes de pôr um Domador.".
- **RF-08:** o botão abre a janela "Domador de <nome>" com:
  - "Este NPC é um Domador";
  - o formato (1×1, 2×2 ou 3×3);
  - "Conta para abrir a ilha seguinte";
  - a equipe: até 6 linhas, cada uma com a espécie, o nível (de 1 a 100), subir, descer e tirar;
  - "+ Ecobeast", que acrescenta uma linha com a primeira espécie, no nível 5;
  - Cancelar e Salvar.
  
  Um NPC novo abre desligado, no 1×1, contando, com a equipe vazia. Com "Este NPC é um Domador" desligado, o resto fica desligado.
- **RF-09:** Salvar chama o `PUT`, ou, com "Este NPC é um Domador" desligado num Domador que existe, o `DELETE`.
  - Quando `winners` é maior que 0, o `DELETE` pede confirmação antes: "<N> jogador(es) já venceram <nome>. Tirar o Domador apaga essas vitórias; as ilhas que elas abriram continuam abertas.".
  - Um erro do servidor aparece na janela, que continua aberta.
  - O sucesso fecha a janela e mostra a mensagem na barra de baixo.
- **RF-10:** o Mestre de Arena e o Domador de outra ilha abrem a janela só para ler, sem Salvar, com a linha "Mestre da Arena <nome>: edite pelo painel do Supabase." ou "Domador de <ilha>: abra aquela ilha para editar.".
- **RF-11:** na lista do painel, o NPC que é Domador da ilha aberta ganha o selo "Domador", ao lado dos selos "No mapa" e das missões. A lista é lida ao abrir a ilha e atualizada depois de cada Salvar.

## Critérios de aceite

- [x] O teste de unidade do `tamerTeamError` cobre cada mensagem e a equipe válida.
- [x] O e2e cria o Domador pelo `PUT`, troca a equipe mantendo o id, lê pelos dois `GET`, recusa a outra ilha, o Mestre de Arena, a equipe inválida e a ilha que não existe, apaga pelo `DELETE` com as vitórias e recusa tirar o Domador de uma missão "Derrote X".
- [x] Uma cena sem janela confere que a janela monta o corpo do `PUT` (o formato, a ordem e os níveis) e que o NPC com Domador mostra o selo "Domador".
- [ ] O dono põe um Domador num NPC de uma ilha pelo F2, publica, e a luta no jogo usa a equipe montada.

## Verificação

Em 2026-11-28:

- o `tamer-team.spec.ts` passou nos 7 testes, e o `tamers-editor.e2e-spec.ts`, nos 6;
- a suíte de unidade do servidor passou inteira (1325), e o typecheck e o lint ficaram limpos;
- uma cena sem janela montou a janela com um Domador de mentira e conferiu:
  - o corpo do `PUT` depois de subir uma linha, acrescentar um Ecobeast e trocar o formato;
  - o tirar;
  - o limite de 6;
  - o "só para ler" do Mestre de Arena e da outra ilha;
  - o selo da lista e o `NpcPanel` compilando.

## Notas da implementação

- O selo "Domador" é vermelho (`UiPalette.DANGER`), como os outros selos da linha, no lugar do "· Domador" do desenho.
- O setter do formato se chama `select_size`, porque `set_size` é o do tamanho da `Window`.
- A revisão de 2026-11-28 pediu e entrou:
  - o 409 da missão "Derrote X";
  - a checagem da ilha e da Arena dentro da transação do `PUT`;
  - o `DELETE` que só apaga sem Arena (`bossOf: {is: null}`);
  - o limite de 6 antes de consultar as espécies;
  - na janela, o Cancelar e o fechar travados durante o Salvar;
  - o painel conferindo a ilha e o NPC depois da leitura;
  - o Salvar travado quando a equipe traz uma espécie que o catálogo do jogo não tem.
- Limite que já existia: a ilha seguinte só é reconferida na primeira vitória contra um Domador e na entrega de uma missão. Tirar o último Domador que faltava, ou desligar o "Conta para abrir" dele, não abre a ilha para quem já venceu os outros até uma dessas duas coisas acontecer.
- Tirar um Domador no meio de uma luta contra ele faz a vitória dar erro 500 no fim, porque a vitória aponta para um Domador que não existe mais. Só acontece no desenvolvimento.

## Desenho técnico

- **Criar:**
  - `server/src/domain/tamers/tamer-team.ts` e o spec dele;
  - `server/src/editor/tamers-editor.controller.ts`, `tamers-editor.service.ts` e `tamers-editor.dto.ts`;
  - `server/test/tamers-editor.e2e-spec.ts`, no grupo `e2e-catalog-writers`;
  - `client/tools/map_editor/tamer_window.gd`.
- **Alterar:**
  - `server/src/editor/editor.module.ts` e `server/vitest.config.e2e.ts`;
  - `client/tools/map_editor/editor_api.gd`, `npc_panel.gd` e `npc_list_row.gd`.

## Tarefas

- [x] A regra pura da equipe.
- [x] As rotas e o e2e.
- [x] A janela Domador, o botão e o selo na lista.
