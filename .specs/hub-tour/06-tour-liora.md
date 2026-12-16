# 06. Os trechos 2 e 3 do tour: o Explorar, o Arquipélago e Liora

- **Status:** concluída em 2026-12-16; falta o dono conferir no jogo
- **Depende de:** [05-tour-hub](05-tour-hub.md) (o trecho 1 e o começo pela Home), [02-archipelago-progress](02-archipelago-progress.md) (o que falta na ilha da vez, alvo do passo 14), [auralis](../auralis/) (as missões das ilhas e a conversa de missão), [README](README.md) e [arquitetura](architecture.md) desta iniciativa

> **Para quem implementa:** siga as tarefas na ordem, marcando cada `- [ ]`. O cliente não tem framework de testes: cada tarefa confere pela cena temporária sem janela (`client/zz_tmp_check/`, apagada no fim), vista falhando antes do código. **Um commit só, no fim da fase**, com o tipo `feat`.

**Meta:** o tour fica inteiro. No fim do trecho 1, a Lupa leva o jogador ao Explorar e ao Arquipélago (passos 9 a 16) e explica como as ilhas abrem. Em Liora, ela aponta o morador com "!", espera a missão aceita e convida o jogador a explorar a ilha (passos 17 a 20).

**Arquitetura:** o `Tour` encadeia os trechos 1 e 2 pela Home (`play_from_hub`). O trecho 3 começa pela tela de Explorar, quando ela abre em Liora com o `tour_liora` faltando. O `Tour` ganha a âncora, que fecha o trecho sem Marco se a tela de Explorar for embora, e o foco, que leva a câmera até o NPC e a traz de volta. A recusa da missão vira o evento `quest_declined`, e a Lupa pede de novo.

**Stack:** Godot 4.7, GDScript tipado. Sem servidor.

## Escopo

- `client/core/autoload/tour.gd`: o `play_from_hub`, o treino dos 3 trechos, o aviso de energia, a âncora, o foco, o `quest_accepted` e a recusa com a fala de novo.
- `client/core/autoload/session.gd`: os sinais `quest_accepted(quest_id)` e `quest_declined(quest_id)`.
- `client/screens/exploration/quest_conversation.gd`: o sinal `declined(quest_id)`.
- `client/screens/explore_menu/explore_menu_screen.gd`: os alvos `banner:wild` e `banner:archipelago`.
- `client/screens/archipelago/archipelago_screen.gd`: os alvos `island:open:first`, `island:progress` e `island:next`.
- `client/screens/exploration/exploration_screen.gd`: o começo do trecho 3, o alvo `npc:offer`, o `no_offer`, o foco da câmera e a recusa repassada ao `Session`.
- `client/screens/hub/hub_screen.gd`: o começo pela Home passa a ser o `Tour.play_from_hub`, e o F5 toca os 3 trechos.

## Fora do escopo

- Montar Liora (os NPCs, as missões e as Arenas): é conteúdo do dono no F2.
- A fase 02 da [auralis](../auralis/).

## Global Constraints

- Tudo de verdade: a entrada em Liora e a missão aceita passam pelas rotas de sempre.
- O tour não trava: sem NPC com "!", os passos 17 e 18 são pulados; sem energia, o trecho 2 fica para a próxima abertura da Home; sair de Liora fecha o trecho 3 sem o Marco, e ele volta na próxima entrada em Liora.
- As telas não conhecem o `Tour`: elas só respondem `tutorial_target_rect`, `tutorial_skip`, `tutorial_focus` e `tutorial_unfocus`.
- GDScript tipado, sem cor fixa, poucos comentários, textos em pt-BR.

## Review Focus

- **Fechar o jogo no trecho 2:** na próxima Home, ele recomeça do passo 9, e o trecho 1 não volta (tarefa 1).
- **Uma luta ou uma sala no meio do passo 17:** a Lupa some e volta com o mapa de Liora; a tela de Explorar indo embora fecha o trecho sem o Marco (tarefa 3).
- **A cena da chegada em Liora:** o trecho 3 espera ela acabar (tarefa 3).
- **A lista das missões ainda chegando:** o `no_offer` só é decidido depois do `load_quests` (tarefa 3).
- **Recusar a missão duas vezes:** a Lupa pede de novo a cada recusa, sem empilhar falas (tarefa 3).

## Requisitos

- **RF-01:** o `Tour.play_from_hub(practice)` toca o trecho 1, se ele falta (ou sempre, no treino), e emenda o trecho 2. Sem energia para uma luta (`Session.has_battle_energy`), no lugar do trecho 2 a Lupa diz "Sua energia acabou! Quando ela encher, a gente continua." (explaining), sem Marco. A Home chama o `play_from_hub` quando o `Tour.pending()` é o `tour_hub` ou o `tour_arquipelago`, e o F5 o chama em treino.
- **RF-02:** o Explorar responde `banner:wild` e `banner:archipelago`, levados para a área visível. O Arquipélago responde `island:open:first` (o cartão da primeira ilha, aberta), `island:progress` (o bloco do que falta no cartão da ilha da vez) e `island:next` (o cartão da próxima).
- **RF-03:** a tela de Explorar, numa ilha, começa o trecho 3 quando o `Tour.liora_due()` é verdadeiro e a ilha é a primeira do Arquipélago (pelo `Session.load_archipelago`). Antes, ela espera a cena da chegada acabar e a lista das missões ser relida. O trecho 3 do treino vem do trecho 2 do treino, sem Marco.
- **RF-04:** o alvo `npc:offer` é o NPC com "!" mais perto do Domador, falável e sem cena própria da história; o `tutorial_skip("no_offer")` é verdadeiro sem nenhum. O `tutorial_focus("npc:offer")` leva a câmera até ele, e o `tutorial_unfocus()` a traz de volta ao Domador.
- **RF-05:** o `Session.accept_quest` com sucesso emite `quest_accepted(quest_id)`. A `QuestConversation` emite `declined(quest_id)` na recusa, e a tela de Explorar repassa ao `Session.quest_declined`. O `Tour` ouve os dois.
- **RF-06:** no passo que espera o `quest_accepted`, a recusa faz a Lupa dizer "Dá uma chance para ele! Toca nele de novo." (curious) com o NPC aceso, e o passo recomeça.
- **RF-07:** o `Tour` toca um trecho preso a uma âncora (a tela de Explorar no trecho 3): a âncora liberada fecha o trecho sem gravar o Marco.

## Tarefas

### Tarefa 1: o trecho 2 pela Home

- [x] Checagem sem janela: o `play_from_hub` toca o 1 e o 2 com o `tutorial_concluido`; só o 2 com o `tour_hub`; o aviso de energia sem energia, sem Marco; o treino toca os dois sem Marco e deixa o trecho 3 pedido. Ver falhar, escrever, ver passar.

### Tarefa 2: os alvos do Explorar e do Arquipélago

- [x] Checagem sem janela: os dois banners e os três alvos do Arquipélago (pelo `show_islands`) dão retângulos dentro da tela, e `Rect2()` sem o alvo. Ver falhar, escrever, ver passar.

### Tarefa 3: o trecho 3 em Liora

- [x] Checagem sem janela, com um serviço falso e um mapa de teste: o `npc:offer` escolhe o NPC certo (o mais perto, com "!", sem cena), o `no_offer` sem NPC; o trecho começa só em Liora e só depois da cena; o `quest_accepted` termina o passo 17; a recusa traz a fala de novo; a âncora liberada fecha sem Marco. Ver falhar, escrever, ver passar.

### Tarefa 4: conferir tudo e commitar

- [x] O conferidor aceita o roteiro; o boot com `-d` sem aviso novo; apagar `client/zz_tmp_check/`.
- [x] A seção "Como ficou", o status no README, o parágrafo no `.specs/history.md` e o tour no `client/SYSTEMS.md`.
- [x] Commit: `feat: os trechos 2 e 3 do tour, com o Arquipélago e Liora (hub-tour 06)`.

## Critérios de aceite

- [x] O tour inteiro, da Home até a missão aceita em Liora, sem travar.
- [ ] **Pelo dono, no jogo:** uma conta nova da criação até o fim do tour; fechar o jogo em cada trecho e reabrir; o Pular em cada trecho; recusar a missão; Liora sem NPC com "!".

## Verificação

- **Cliente, sem janela:** o encadeamento, os alvos, o trecho 3 com um serviço falso; o conferidor; o boot com `-d`.

## Como ficou

- **O encadeamento:** o `Tour.play_from_hub` toca o trecho 1, se ele falta, e emenda o 2; a Home o chama quando falta o `tour_hub` ou o `tour_arquipelago`, então fechar o jogo no trecho 2 o recomeça do passo 9 na próxima Home. O `Tour.start` passou a devolver se o trecho chegou ao fim, e o `Tour.current_mark` diz qual trecho toca.
- **O Marco do trecho 2** é gravado no toque na Liora (o passo 16), um instante antes de o mapa abrir, e não na abertura do mapa, como dizia o README. Se a entrada falhar (sem energia ou sem rede), o trecho 3 começa na próxima entrada em Liora. Para não decidir com o Marco ainda a caminho, a tela de Explorar espera o `Tour.is_busy()`, que também cobre a gravação.
- **A primeira ilha** é a de menor `order` no `Session.load_archipelago`, que a tela de Explorar só chama quando o trecho 3 está pedido.
- **A tela ocupada:** o `Tour` pergunta à tela da vez o `tutorial_busy()` antes de cada passo e some enquanto ele é verdadeiro. Na tela de Explorar, isso cobre a cena da chegada, a conversa e o carregamento. Assim o passo 18 só aparece depois das falas do aceite, e a fala da recusa só depois de a conversa fechar.
- **O `no_offer`** é decidido uma vez por entrada em Liora, no passo 17: depois do aceite, o NPC já não tem "!", e o passo 18 ainda toca. O NPC precisa estar fora da névoa, como para falar com ele.
- **O foco:** o `tutorial_focus("npc:offer")` para o NPC e leva a câmera até ele (0,6 s, a câmera das cenas da história); o `tutorial_unfocus()` o solta e volta ao Domador, no "seguir" do passo livre e no fim do passo.
- **A recusa** não passa pelo servidor: a `QuestConversation` emite o `declined`, e a tela de Explorar chama o `Session.decline_quest`, que emite o `quest_declined`.
- **O treino do F5** toca os 3 trechos sem Marco: o fim do trecho 2 em treino deixa o 3 pedido (`_liora_practice`) para a Liora que abrir, e o Pular apaga o pedido.
- **Conferido sem janela** (`client/zz_tmp_check`, apagada), cada checagem vista falhando antes do código: o encadeamento (o 1 e o 2 com o `tutorial_concluido`, só o 2 com o `tour_hub`, o aviso de energia sem Marco, nada com os 3 Marcos); os alvos do Explorar e do Arquipélago, com `Rect2()` sem a ilha da vez e sem a próxima; o trecho 3 com um mapa falso (o NPC com "!" mais perto, a recusa trazendo a Lupa e a câmera de volta, o aceite terminando o passo 17, o passo 18 depois do aceite, o `no_offer` gravando o Marco, sair de Liora sem Marco, nada fora da primeira ilha e sem o trecho 2, a espera da cena e o treino); e o trecho 2 de ponta a ponta por toques, com os 7 alvos na ordem, o `tour_arquipelago` gravado e o trecho 3 começando em Liora. O NPC com cena própria da história ficou fora da checagem. O conferidor aceita o roteiro, e o boot com `-d` não tem aviso novo.
