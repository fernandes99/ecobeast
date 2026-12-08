# 02. O Debug do Hub: moedas e luta de teste

- **Status:** em andamento
- **Depende de:** [01-tabbed-panels](01-tabbed-panels.md), a luta de teste (`POST /v1/me/board-battle`) e o modo que não grava da [skill-test](../skill-test/README.md)

## Contexto

Em 2026-12-07, o dono pediu: "No HUB coloca opção para abrir um debug ali, com opção de colocar dinheiro na conta e de startar um 3x3, 2x2 ou 1x1 ecos aleatorios ou a que a gente escolher."

Ele escolheu que **os dois lados** podem ser sorteados ou escolhidos (o seu lado também pode ser a equipe de verdade) e dois botões de moedas, **+1.000** e **+10.000**.

Hoje, a luta de teste do F4 usa a equipe de verdade contra oponentes sorteados, e o fim grava XP, HP e moedas como numa luta normal. O Testar técnica do F1 usa Ecobeasts emprestados e não grava nada.

## Requisitos

### Servidor

- **RF-01:** `POST /v1/me/debug/coins`, com `{ "amount": N }` (inteiro de 1 a 1.000.000), soma N às moedas do Domador e devolve o jogador, como o `POST /v1/me/debug/xp`. Fora da faixa, 400 com "Quantidade inválida.". Só existe com `ENABLE_TEST_BATTLE` ligada (404 sem ela). Não conta nas moedas ganhas do Perfil.
- **RF-02:** O corpo de `POST /v1/me/board-battle` ganha `team`, opcional: de 1 a 3 `{ species_id, level }`, como os de `enemies`. Com `team`, o lado do jogador são Ecobeasts emprestados dessas espécies, cada um sorteado à parte, com as Técnicas que ele sortear e o `creatureUid` `debug-team-1` a `debug-team-3`. Sem itens nem moedas, e nada da luta é gravado, como no teste de Técnica, mas com as regras normais: as Técnicas gastam PP e esperam o countdown, e o oponente luta. Uma espécie ou nível inválido dá 400 com a mensagem de hoje.
- **RF-03:** Sem `team`, a rota faz o que faz hoje (a equipe de verdade, com o fim gravado).

### Jogo

- **RF-04:** No Hub, a tecla **F5**, só em build de depuração (`OS.is_debug_build()`, como o F4), abre e fecha o painel `HubDebugPanel` por cima da tela, com o título, o fechar e duas abas (`DebugTabs`):

  | Aba | O que tem |
  | --- | --- |
  | Moedas | as moedas de agora e os botões **+1.000** e **+10.000** |
  | Luta | o **Tamanho** (1×1, 2×2, 3×3), a chave **Minha equipe**, uma escolha por vaga do **Seu lado** (só sem Minha equipe), uma por vaga dos **Oponentes**, o **Nível** e o **Começar** |

- **RF-05:** Cada escolha de vaga é uma lista com **Sorteado** primeiro e depois todas as espécies. Aparecem tantas quantas o tamanho. O nível vale para todos os sorteados e escolhidos, dos dois lados; começa no nível do 1º da equipe (5 sem equipe).
- **RF-06:** O **Começar** passa pela transição da luta (`BattleIntro.cover`) e abre a luta no tabuleiro. Um Sorteado vira uma espécie qualquer a cada começo. Com Minha equipe, a luta é a de hoje do F4; sem ela, a do RF-02.
- **RF-07:** No fim da luta do Debug do Hub, além do Sair, o **Testar de novo** abre a mesma luta (os Sorteados sorteiam de novo). Sem Minha equipe, a luta não mostra a tela de vitória e não recarrega o jogador, como o teste de Técnica.
- **RF-08:** Um erro das moedas (a rota desligada, por exemplo) aparece no painel, e o Hub fica como está. Um erro da luta aparece na tela da luta, como nas outras lutas de teste.

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O Debug abre só pelo F5, sem botão na tela | Do dono: "esconda o botão de debug, deixa no atalho apenas". O F5 era a tecla livre ao lado do F4 de Explorar |
| Seu lado e o oponente da mesma vaga ficam na mesma linha | Com as 6 listas empilhadas, o painel passava da altura da tela |
| Os Sorteados sorteiam no jogo, entre todas as espécies, como o Teste 2×2 do F4 | O servidor já valida a espécie, e o Testar de novo sorteia outra vez |
| Com o time emprestado, a luta usa as regras normais (PP, countdown, IA) | É uma luta de teste comum, não o teste de uma Técnica |
| As moedas do debug não entram em `coins_earned` | O Perfil conta só o que o jogo deu |

## Fora do escopo

- Escolher as Técnicas, o Traço, os Genes ou o nível de cada vaga.
- Itens na luta com o time emprestado.
- Tirar moedas.

## Critérios de aceite

- [x] e2e: `debug/coins` soma as moedas e recusa 0 e 1.000.001 com 400.
- [x] e2e: com `team` de 2, a luta começa com `debug-team-1` e `debug-team-2`, as Técnicas gastam PP, e lutar até o fim não grava nada no jogador.
- [x] Testes de unidade, lint, typecheck e os e2e tocados passam.
- [x] O jogo sem janela abre sem erros de script. Numa cena temporária, o painel abriu com as duas abas, e a Luta em 3×3 sem Minha equipe mostrou as 3 linhas de vagas dos dois lados.
- [ ] No jogo, o dono põe moedas e abre um 3×3 escolhido e um sorteado pelo Hub.

## Tarefas

- [x] Servidor: a rota das moedas e o `team` da luta de teste, com os e2e.
- [x] Jogo: o serviço, o `Session`, o F5 e o painel do Hub, e a luta com os parâmetros do debug e o Testar de novo.
- [x] O README da iniciativa, o `history.md` e o `client/SYSTEMS.md`.
