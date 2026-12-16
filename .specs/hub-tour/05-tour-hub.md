# 05. O trecho 1 do tour: a Home, a Loja e a Batalha

- **Status:** concluída em 2026-12-16; falta o dono conferir no jogo
- **Depende de:** [01-tour-overlay](01-tour-overlay.md) (o `Tour`, o roteiro e o overlay), [04-first-steps-screen](04-first-steps-screen.md) (o cartão dos Primeiros passos, alvo do passo 8), [README](README.md) (as falas e as Decisões) e [arquitetura](architecture.md) desta iniciativa

> **Para quem implementa:** siga as tarefas na ordem, marcando cada `- [ ]`. O cliente não tem framework de testes: cada tarefa confere pela cena temporária sem janela (`client/zz_tmp_check/`, apagada no fim), vista falhando antes do código. **Um commit só, no fim da fase**, com o tipo `feat`.

**Meta:** o jogador novo sai da luta do tutorial, cai na Home e a Lupa o leva pelos passos 1 a 8 do README: a Loja, onde ele compra 3 Sementes de Vínculo com as moedas dele, a Batalha e o cartão dos Primeiros passos. No fim, o Marco `tour_hub` fica gravado.

**Arquitetura:** a Home e a Loja respondem os alvos do roteiro (`tutorial_target_rect`). O `Tour` ganha o `quantity` e o `skip_if` do passo. O `Session` avisa a compra (`item_bought`), e o `Tour` a transforma no evento `bought`. A Home começa o trecho quando abre com o `tutorial_concluido` e sem o `tour_hub`. O servidor ganha só a migration de dados `tour_done`.

**Stack:** Godot 4.7 com GDScript tipado; uma migration SQL à mão no Prisma.

## Escopo

- `client/screens/hub/hub_screen.gd`: os alvos `tile:shop`, `button:battle`, `button:explore` e `card:first_steps`, e o começo do trecho.
- `client/screens/shop/shop_screen.gd` e `shop_item_panel.gd`: os alvos `shop:item:<slug>`, `shop:buy` e `button:back`, o `tutorial_set_quantity(n)` e o `tutorial_skip("no_coins")`.
- `client/core/autoload/session.gd`: o sinal `item_bought(item_id, quantity)`.
- `client/core/autoload/tour.gd`: o evento `bought`, o `quantity` e o `skip_if`.
- `client/ui/tutorial/tour_script.gd` e `client/tutorial/tour.json`: o `skip_if` `no_coins` nos passos 4 e 5.
- `client/screens/board_battle/tutorial_director.gd`: a última fala da despedida.
- `client/screens/hub/hub_debug_panel.gd`: o botão "Tour do Hub" no F5.
- `server/prisma/migrations/20270423000000_tour_done/migration.sql`.

## Fora do escopo

- Os trechos 2 e 3 e o encadeamento do trecho 2 no fim do 1 (fase 06). O alvo `button:explore` da Home entra agora porque é da mesma tela.
- Abrir a tela da Batalha: ela só é apontada (Decisões do README).

## Global Constraints

- Tudo de verdade: a compra passa pelo `Session.buy_item` e desconta as moedas do jogador. O tour não dá nada.
- O tour não trava: um alvo que não aparece pula o passo (fase 01), uma compra que falha pela rede deixa o jogador tentar de novo, e sem moedas para uma Semente os passos da compra são pulados.
- As telas não conhecem o `Tour`: elas só respondem `tutorial_target_rect`, `tutorial_set_quantity` e `tutorial_skip`.
- GDScript tipado, sem cor fixa, poucos comentários, textos em pt-BR.

## Review Focus

- **Fechar o jogo no meio do trecho 1:** na próxima abertura da Home, ele recomeça do passo 1, e a compra é feita de novo (tarefa 3).
- **Uma compra que falha** (sem rede ou o servidor recusando): o passo continua no Comprar, sem evento, e o jogador pode tentar de novo (tarefa 2).
- **Sem moedas para uma Semente** (no F5, com a conta gasta): os passos 4 e 5 são pulados e o trecho segue (tarefa 2).
- **O voltar do aparelho com o painel da compra aberto:** abre o Pular, e só passa no passo do Voltar (tarefa 2).
- **A Home aberta de novo durante o trecho** (a volta da Loja): o trecho não começa outra vez (tarefa 3).

## Requisitos

- **RF-01:** a Home responde `tile:shop` (o ladrilho da Loja), `button:battle` (o disco da Batalha junto com a pílula da Glória), `button:explore` e `card:first_steps` (o cartão visível, ou `Rect2()` sem ele).
- **RF-02:** a Loja responde `shop:item:<slug>` (o cartão do item na grade, levado para a área visível), `shop:buy` (o Comprar do painel aberto) e `button:back` (o Fechar do painel aberto, ou o Voltar do rodapé sem painel). O `tutorial_set_quantity(n)` põe `n` no contador do painel aberto, dentro do que o saldo paga. O `tutorial_skip("no_coins")` é verdadeiro com o painel aberto num item que o saldo não paga.
- **RF-03:** o `Session.buy_item` com sucesso emite `item_bought(item_id, quantity)`, e o `Tour` chama o `notify(&"bought")`.
- **RF-04:** o `Tour` pula o passo cujo `skip_if` a tela da vez confirma pelo `tutorial_skip(condição)`; uma tela sem o método não pula. Num passo com `quantity`, o `Tour` chama o `tutorial_set_quantity` da tela antes de acender o alvo.
- **RF-05:** a Home, fora da chegada, começa o `tour_hub` quando o `Tour.pending()` é `tour_hub` e nenhum trecho está rodando.
- **RF-06:** a última fala da despedida da luta do tutorial passa a ser "Mas ainda não acabou: vem comigo, que eu te mostro o resto!" (happy).
- **RF-07:** o F5 do Hub ganha "Tour do Hub", que toca o `tour_hub` em treino, sem gravar Marco. A compra do treino é de verdade.
- **RF-08:** a migration `tour_done` dá os Marcos `tour_hub`, `tour_arquipelago` e `tour_liora` a todo jogador com o `tutorial_concluido`.

## Tarefas

### Tarefa 1: os alvos da Home e da Loja

- [x] Checagem sem janela: cada alvo da RF-01 e da RF-02 devolve um retângulo dentro da tela (e `Rect2()` quando o alvo não existe), o `tutorial_set_quantity(3)` põe 3 no painel (e menos com pouco saldo), e o `tutorial_skip("no_coins")` segue o saldo. Ver falhar, escrever, ver passar.

### Tarefa 2: o `Tour` com a compra

- [x] Checagem sem janela, com um serviço falso: o `item_bought` vira o `bought`; o `quantity` chega à tela; o `skip_if` confirmado pula e o não confirmado toca; a compra que falha não termina o passo. Ver falhar, escrever, ver passar.
- [x] O `skip_if` `no_coins` no `TourScript` e nos passos 4 e 5 do `tour.json`; o conferidor aceita o roteiro.

### Tarefa 3: o começo do trecho, a despedida e o F5

- [x] Checagem sem janela: a Home com o `tutorial_concluido` e sem o `tour_hub` começa o trecho uma vez só, mesmo aberta de novo; com o `tour_hub` ou sem o `tutorial_concluido`, não começa. Ver falhar, escrever, ver passar.
- [x] Checagem sem janela: o trecho 1 tocado de ponta a ponta por toques na Home e na Loja, com o serviço falso, termina com o `tour_hub` gravado e a compra de 3 Sementes.
- [x] A fala nova da despedida e o botão do F5.

### Tarefa 4: a migration

- [x] O SQL à mão, o `npx prisma migrate deploy`, o `migrate diff` vazio e uma consulta conferindo que só quem tem o `tutorial_concluido` ganhou os 3 Marcos.

### Tarefa 5: conferir tudo e commitar

- [x] O boot do cliente com `-d` sem aviso novo; apagar `client/zz_tmp_check/`.
- [x] A seção "Como ficou", o status no README, o parágrafo no `.specs/history.md` e o tour na seção "Hub" do `client/SYSTEMS.md`.
- [x] Commit: `feat: o trecho 1 do tour, com a Loja e a Batalha (hub-tour 05)`.

## Critérios de aceite

- [x] Uma conta nova termina o tutorial e a Lupa a leva pela Home e pela Loja, com 3 Sementes compradas e 300 moedas a menos.
- [x] O Pular grava os 3 Marcos, e o tour não volta.
- [ ] **Pelo dono, no jogo:** o F5 "Tour do Hub" de ponta a ponta; uma conta nova da luta do tutorial até o passo 8; fechar o jogo no meio do trecho e reabrir.

## Verificação

- **Cliente, sem janela:** os alvos, o `Tour` com a compra, o começo do trecho e o trecho inteiro, com um serviço falso; o boot com `-d`.
- **Servidor:** a migration aplicada e o `migrate diff` vazio.

## Como ficou

- **Os alvos:** a Home responde os quatro pelo `HubScreen.tutorial_target_rect`, que junta os retângulos visíveis (a Batalha com a pílula da Glória). A Loja responde pelo `ShopScreen.tutorial_target_rect`, e o `ShopItemPanel` ganhou o `buy_rect`, o `close_rect` e o `can_pay_one`. O cartão de um item não responde com o painel aberto, porque o escurecer do painel o cobre.
- **O `Tour`:** o `skip_if` é perguntado à tela da vez (`tutorial_skip`), sem uma lista de condições no `Tour`; a fase 06 só precisa fazer a tela de Explorar responder o `no_offer`. O `quantity` é passado antes do alvo acender.
- **Sem moedas:** os passos 4 e 5 têm o `skip_if` `no_coins`. Pulados, o painel continua aberto, e o passo 5b fecha o painel em vez de voltar à Home. O passo 6 espera a Home, e o jogador volta sozinho. Só acontece no treino do F5, com a conta gasta: o jogador novo tem 1.000 moedas, e o trecho começa antes de ele poder gastar.
- **O começo:** a Home chama o `_start_tour` adiado, no `_ready`, fora da chegada. Só o `tour_hub` começa aqui; o encadeamento dos trechos 2 e 3 é da fase 06.
- **A migration** `20270423000000_tour_done` deu os 3 Marcos às 2 contas do banco com o `tutorial_concluido`, e a nenhuma outra (conferido por consulta). O `migrate diff` está vazio.
- **Conferido sem janela** (`client/zz_tmp_check`, apagada), cada checagem vista falhando antes do código: os alvos da Home e da Loja, o `quantity` e o `no_coins`; o `Tour` com a compra (a que falha não termina o passo, a certa termina, e sem saldo o passo é pulado); o começo uma vez só, mesmo com a Home aberta de novo; e o trecho tocado de ponta a ponta por toques, com 3 Sementes compradas, 700 moedas e só o `tour_hub` gravado, sem nenhum alvo pulado. O conferidor aceita o roteiro e recusa um `skip_if` desconhecido. O boot com `-d` não tem aviso novo.
