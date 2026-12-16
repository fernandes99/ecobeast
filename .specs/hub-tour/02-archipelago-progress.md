# 02. O que falta na ilha e o Arquipélago azul

- **Status:** concluída (aprovada pelo dono em 2026-12-15: "Pode aplicar, barras"); falta o dono conferir no jogo
- **Depende de:** [auralis](../auralis/) (o Arquipélago, a ilha completa), [hub-start/28](../hub-start/28-quest-screen.md) e [hub-start/29](../hub-start/29-explore-hub.md) (as telas azuis), [README](README.md) e [arquitetura](architecture.md) desta iniciativa
- **Prévia:** [mockups/archipelago-screen.png](mockups/archipelago-screen.png). A da esquerda, com barras, é a proposta; a do meio troca as barras por pílulas; a da direita mostra o meio do jogo, com Liora completa e Brisa a da vez.

> **Para quem implementa:** siga as tarefas na ordem, marcando cada `- [ ]`. No servidor, os testes do Jest (`npm test` e o e2e do Arquipélago); no cliente, a cena temporária sem janela (`client/zz_tmp_check/`, apagada no fim). **Um commit só, no fim da fase**, com o tipo `feat`.

**Meta:** o `GET /v1/me/archipelago` manda o que falta na ilha da vez, e a tela do Arquipélago passa para o padrão azul do Hub, com esse progresso no cartão da ilha da vez. É o cartão que a Lupa aponta no passo 14 do tour.

**Arquitetura:** o domínio ganha uma função pura `islandProgress`, que usa as mesmas contas do `islandComplete`. O `IslandCompletionService` passa a juntar as condições de uma ilha num método só, e esse método serve às duas contas: a de abrir a próxima e a do progresso. O `ArchipelagoController` cola o progresso na ilha da vez. Ele não pode morar no `ArchipelagoService`, porque o `IslandCompletionService` já depende dele. No cliente, o `ArchipelagoIsland` ganha o progresso, e a tela é refeita por código com as peças azuis.

**Stack:** NestJS e Prisma (servidor), Godot 4.7 com GDScript tipado (cliente).

## Contexto

A tela do Arquipélago (`client/screens/archipelago/`) é a última aberta pelo Hub que ainda está no tema escuro antigo. Ela mostra só "Complete a ilha anterior para abrir", sem dizer o que falta. O servidor já sabe o que falta, porque decide a abertura (`server/src/domain/islands/archipelago.ts` e `server/src/islands/island-completion.service.ts`), mas não manda essa informação.

## Escopo

- `server/src/domain/islands/archipelago.ts` e o `.spec.ts`: o `islandProgress`.
- `server/src/islands/island-completion.service.ts`: as condições juntadas num método, e o `progress`.
- `server/src/islands/archipelago.controller.ts` e `archipelago.dto.ts`: o `progress` na resposta e nos docs.
- `server/test/archipelago.e2e-spec.ts`: o progresso na rota.
- `client/domain/models/archipelago_island.gd`: o progresso.
- `client/screens/archipelago/`: a tela azul, com um `island_card.gd` novo (`ArchipelagoCard`).

## Fora do escopo

- Os alvos do tour nesta tela (`island:open:first`, `island:progress`, `island:next`), que são da fase 06. Mas o cartão da ilha da vez e o bloco do progresso ficam guardados em variáveis da tela, prontos para os alvos.
- A ilustração de cada ilha. O disco usa o ícone do mapa (`map.png`), como as missões de lugar.
- Mudar a regra da abertura. Ela continua igual, e o progresso só a mostra.

## Global Constraints

- O progresso sai **das mesmas contas** que decidem a abertura. Um Domador que é Mestre de Arena, ou que não está posto no mapa publicado, não conta; uma missão de NPC fora do mapa também não.
- `required` é o que a ilha pede, `min(required_tamer_wins ?? total, total)` nos Domadores e `min(required_quests ?? total, total)` nas missões; todas as Arenas da ilha. `done` vai até `required`, não passa.
- Uma condição que a ilha não tem (`required` 0) não vem na resposta.
- O `progress` vem só na **ilha da vez**: a aberta logo antes da `next`. Sem `next` (tudo aberto, ou uma ilha só), nenhuma ilha traz `progress`.
- GDScript tipado, sem cor fixa (as cores de `UiPalette.HUD_*`), poucos comentários, textos em pt-BR.

## Review Focus

- **Ilha da vez sem nenhuma condição** (nenhum Domador, Arena ou missão posta): o `progress` vem vazio (`{}`), e o cartão diz que a ilha ainda não tem desafios, sem barras (tarefa 1 e tarefa 4).
- **Um número pedido maior que o de Domadores postos** (`required_tamer_wins` 5 com 3 postos): pede 3, como a abertura (tarefa 1).
- **O jogador que ganhou de um Domador de outra ilha:** não soma aqui (tarefa 1).
- **Uma resposta antiga, sem `progress`:** o cliente mostra a ilha sem o bloco, sem erro (tarefa 3).
- **O carregamento ou o erro de rede:** a mensagem no lugar da lista, e o Voltar no rodapé travado enquanto carrega, como hoje (tarefa 4).

## Requisitos

- **RF-01:** o `GET /v1/me/archipelago` traz, na ilha da vez, `progress: { tamers?: { done, required }, arenas?: { done, required }, quests?: { done, required } }`.
- **RF-02:** a tela do Arquipélago fica no padrão azul (o fundo e o título das telas azuis, o `HudFooter` com o Voltar) e mostra um cartão por ilha: a aberta completa (aro verde, "✓ Completa"), a da vez (aro azul claro, "Toque para explorar" e o bloco "PARA ABRIR A PRÓXIMA ILHA" com uma barra por condição), a próxima (cadeado, o nome e "Abre quando <anterior> estiver completa") e as escondidas ("???", apagadas).
- **RF-03:** tocar numa ilha aberta entra nela, como hoje (`Router.go_to(&"exploration", {"island_id": id})`). O "Abrir (depuração)" continua na próxima, só nas builds de depuração.

## Desenho técnico

### Servidor

- `islandProgress(conditions: IslandConditions): IslandProgress`, no `archipelago.ts`, com `IslandProgress = Partial<Record<'tamers' | 'arenas' | 'quests', { done: number; required: number }>>`. Ele reusa a regra do `tamersComplete` (o `min` e os ids que contam) para os Domadores e as missões.
- `IslandCompletionService.conditions(userId, islandId, just: JustDone = {}): Promise<IslandConditions | null>`: as consultas que hoje estão no `unlockedBy`, devolvendo as condições (nulo se a ilha não existe). O `unlockedBy` passa a chamá-lo e continua com a mesma saída.
- `IslandCompletionService.progress(userId, islandId): Promise<IslandProgress>`.
- O `ArchipelagoController.list` acha a ilha da vez (a `open` logo antes da `next`), pede o `progress` dela e o põe só nela. O `ArchipelagoIslandDto` ganha o `progress` opcional, com um `IslandProgressDto` e um `ConditionProgressDto` nos docs.

### Cliente

- `ArchipelagoIsland` ganha `tamers`, `arenas` e `quests` (`Vector2i(done, required)`, zero quando a condição não vem) e `has_progress: bool` (verdadeiro quando o `progress` veio, mesmo vazio). O `from_dict` ignora uma condição com `required` menor que 1 ou `done` negativo.
- `ArchipelagoCard` (`client/screens/archipelago/island_card.gd`, `extends PanelContainer`, com o sinal `pressed`): `static func make(island: ArchipelagoIsland, number: int, previous_name: String) -> ArchipelagoCard`. As medidas e as cores são as da prévia (raio 26, passo 7, disco 92, nome 30, texto 21, cabeçalho 18 em `HUD_GOLD`, barra 14 com o `QuestStyle.progress_bar`, verde `HUD_UP` na condição cumprida com "✓ 3/3"). Guarda `progress_block: Control` para o alvo do tour.
- `archipelago_screen.gd` vira por código, no jeito do `explore_menu_screen.gd`: o fundo, o título "Arquipélago Auralis", o subtítulo "Abra as ilhas uma a uma.", a lista rolável, a mensagem e o `HudFooter`. A `.tscn` fica só com o nó raiz e o script. Ganha `show_islands(islands: Array[ArchipelagoIsland])`, que monta a lista sem o servidor (a prévia e a checagem usam). Os ícones das condições: `swords.png` (Domadores), `arenas.svg` em `HUD_GOLD` (Arenas) e `scroll.png` (Missões).
- Ilha da vez sem condição: "Esta ilha ainda não tem desafios." no lugar das barras.

## Tarefas

### Tarefa 1: o `islandProgress` no domínio

- [x] Escrever no `archipelago.spec.ts` os casos: sem condição devolve `{}`; só Domadores, com e sem número pedido, com número maior que o total, e com vitória de quem não conta; só Arenas; só missões com o número pedido; as três juntas, com `done` parando no `required`. Rodar e ver falhar (`islandProgress` não existe).
- [x] Escrever o `islandProgress` e o tipo. Rodar o arquivo e ver passar.

### Tarefa 2: as condições juntadas e o `progress` na rota

- [x] Escrever no `archipelago.e2e-spec.ts`: a ilha da vez traz o `progress` com os Domadores, as Arenas e as missões que o teste cria, contando uma vitória; as outras ilhas não trazem; sem `next`, nenhuma traz. Rodar e ver falhar.
- [x] Mover as consultas do `unlockedBy` para o `conditions`, escrever o `progress`, colar no controller e documentar o DTO. Rodar o e2e do Arquipélago e os das missões e Arenas (`island-quests`, `arenas`, `island-tamers`), que usam o `unlockedBy`. Todos passam.

### Tarefa 3: o progresso no modelo do cliente

- [x] Checagem sem janela: o `from_dict` com o `progress` completo, sem o `progress`, com `{}` e com uma condição de `required` 0. Ver falhar, escrever, ver passar.

### Tarefa 4: a tela azul

- [x] Checagem sem janela: o `show_islands` com Liora da vez (1/3, 0/2, 0/4), Brisa próxima e 2 escondidas monta 4 cartões, o da vez com 3 barras e o `progress_block`; a da vez sem condição mostra o texto sem barras; tocar em Liora chama a entrada; a próxima não entra. Ver falhar.
- [x] Escrever o `ArchipelagoCard` e refazer a tela. Ver passar.
- [x] Renderizar a tela de verdade com janela, com os dados da prévia, e comparar com `mockups/archipelago-screen.png`.

### Tarefa 5: conferir tudo e commitar

- [x] `npm test` e `npm run lint` no servidor; o boot do cliente com `-d` sem aviso novo; apagar `client/zz_tmp_check/`.
- [x] A seção "Como ficou", o status no README, o parágrafo no `.specs/history.md` e o Arquipélago na seção "Hub" do `client/SYSTEMS.md`.
- [x] Commit: `feat: o que falta na ilha da vez e o Arquipélago azul (hub-tour 02)`.

## Critérios de aceite

- [x] O `GET /v1/me/archipelago` traz o `progress` só na ilha da vez, com as mesmas contas da abertura.
- [x] A tela fica como a prévia aprovada.
- [x] Entrar numa ilha aberta e o "Abrir (depuração)" funcionam como antes.
- [ ] **Pelo dono, no jogo:** abrir o Arquipélago pelo Explorar e ver o que falta em Liora.

## Verificação

- **Servidor:** o `archipelago.spec.ts` e o `archipelago.e2e-spec.ts`; os e2e que passam pelo `unlockedBy` continuam verdes.
- **Cliente, sem janela:** o modelo e a tela com dados falsos; o boot com `-d`.
- **Com janela:** a captura da tela comparada com a prévia.

## Como ficou

- **Arquivos:** no servidor, o `islandProgress` e o `ConditionProgress` no `archipelago.ts` (o `tamersComplete` passou a usar a mesma conta, `countProgress`), o `conditions` e o `progress` no `IslandCompletionService`, o `progress` no `ArchipelagoController.list` e o `IslandProgressDto` e o `ConditionProgressDto` nos docs; no cliente, o progresso no `ArchipelagoIsland`, o `ArchipelagoCard` novo e a `archipelago_screen` refeita por código (a `.tscn` ficou só com a raiz).
- **O que divergiu, e por quê:**
  - O `conditions` devolve sempre as condições, e não nulo quando a ilha não existe: a ilha sem linha conta como uma sem número pedido, igual ao `unlockedBy` de antes.
  - O cartão de uma ilha aberta só fica verde, com "✓ Completa", quando outra ilha depois dela já abriu. A última aberta, sem próxima, mostra "Toque para explorar", porque o servidor não diz se ela está completa.
  - A tela descarta uma carga em andamento quando o `show_islands` monta a lista, para a prévia e a checagem não serem sobrescritas pela resposta do servidor.
- **Conferido:** o `archipelago.spec.ts` (5 casos novos, falhando antes), o `archipelago.e2e-spec.ts` (a ilha da vez com 1/3 Domadores, 0/1 Arena e 1/2 missões, as outras sem `progress`, e nenhuma sem próxima), os e2e da abertura (missões, Arenas, Domadores e emblemas, 17 testes) e o `npm test` inteiro (1687); no cliente, sem janela, o modelo (completo, sem, vazio e com valores estranhos) e a tela (4 cartões, as 3 barras, a da vez sem desafios, a próxima sem toque e a completa só com outra aberta depois); com janela, a tela de verdade nos dois cenários da prévia, igual a ela; o boot com `-d` sem aviso novo.
- **Para depois:** o "Abrir (depuração)" usa o botão escuro antigo (`OutlineButton`), que só aparece nas builds de depuração.
