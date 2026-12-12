# Tutorial: arquitetura

O desenho técnico que as 4 fases dividem. O que é regra de produto está no [README](README.md).

## O princípio

O tutorial não fala com o servidor, a não ser no fim, para gravar o Marco. A luta é uma **gravação**: as respostas que o servidor daria a cada vez ficam num arquivo do jogo, e a tela da luta as lê no lugar do `Session`. Sem servidor no meio, não há energia, XP, moedas, Bestiário nem contadores mudando. A regra "o servidor é a autoridade" continua valendo, porque nada do tutorial vira estado do jogador.

## As peças

```
HubArrival (parabéns)
   └─► TutorialFlow ──────────────► Session.add_story_marks(["tutorial_concluido"])
         │  a chegada do bando, o Pular, o fim
         ▼
   Router → board_battle { "tutorial": true }
         │
         ├─ BattleSource (o que a tela consulta)
         │     ├─ SessionBattleSource   (hoje: Session.start_* e board_action)
         │     └─ RecordedBattleSource  (o tutorial: lê res://tutorial/battle_<inicial>.json)
         │
         └─ TutorialDirector (por cima da tela)
               ├─ a fala da Lupa (TamerGreetingPanel com o busto)
               ├─ o escurecer com o buraco no alvo e a mãozinha
               └─ o toque travado: só o alvo do passo passa
```

### O busto na caixa de fala (fase 01)

- O `TamerGreetingPanel.say(texto, voz, nome)` ganha um 4º parâmetro, o retrato (`Texture2D`, vazio por padrão). Com retrato, o busto aparece em cima da caixa, à esquerda, saindo por trás da borda de cima, com a plaquinha do nome ao lado dele. Sem retrato, a caixa fica como hoje.
- A arte do jogo fica em `client/assets/characters/lupa/` (`neutral.png`, `happy.png`, `explaining.png`, `curious.png` e `surprised.png`), reduzida dos bustos de `art-source/guide/` por um script em Python ao lado deles, a metade da grade da arte, mostrada a 2 pixels de tela por pixel num `PixelArtRect` (filtro Nearest). A classe `Lupa` (`ui/components/lupa.gd`) dá a textura pelo nome da expressão.
- As 6 `HubArrival.OPENING_LINES` e o `CONGRATS` viram falas da Lupa, cada uma com a expressão. O texto novo vai na fase 01, e o dono revisa.

### A luta gravada (fase 02)

- A tela `board_battle` hoje escolhe a rota no `_begin()` e manda as ações pelo `Session.board_action`, que ainda tira energia (`_take_energy`), no `_send()` e no `_pick_entry_cell()`, e ainda chama o `Session.forfeit_ranked`. Esses pontos passam por um `BattleSource`: o `start() -> Result` e o `act(body) -> Result`, os dois com o `BoardTurn` em `data`, como hoje. No tutorial, a entrada de Ecobeast (`choose_next`) e a desistência não acontecem, e a fonte gravada as recusa com erro de roteiro.
- O `SessionBattleSource` é o caminho de hoje, sem mudar nada. O `RecordedBattleSource` lê o arquivo da gravação e devolve, a cada `act`, a próxima resposta, passando pelo mesmo `BoardTurn.from_dict` do `ApiGameService`. Ele confere que a ação recebida é a esperada pelo passo. O diretor garante isso, então uma diferença é erro de roteiro, e o jogo avisa no log de depuração.
- Com `"tutorial": true`, a tela usa o `RecordedBattleSource` e desliga o que fala com o servidor ou com a conta: o Fugir (o Pular do tutorial ocupa o lugar dele), o histórico de níveis, as telas de nível, Evolução, Técnica nova e Bestiário, o `TamerLevelOverlay` e o botão ×2. A `VictoryResult` aparece com a faixa "CAPTURA!" e o rosto do Budflit, sem barras de XP nem moedas. A regra do tutorial é própria: a luta de teste esconde a `VictoryResult` (`_is_sandbox` e `_shows_victory`), e o tutorial não pode herdar isso.
- **A gravação.** Cada arquivo guarda o JSON cru das respostas, no formato que o `ApiGameService` recebe e que o `BoardTurn.from_dict` lê. Toda resposta traz o estado inteiro (a equipe com a espécie, o HP e as Técnicas de cada um, a fila e os itens), então trocar o inicial muda a luta toda: a ordem da fila (a Velocidade), a eficácia (o Budflit é muito eficaz contra o Seedlet, e o Ruvo contra o Budflit) e os números. Por isso são **3 gravações inteiras**: `res://tutorial/battle_ruvo.json`, `battle_nilu.json` e `battle_seedlet.json`. O `RecordedBattleSource` escolhe pela linha do inicial do jogador. O inicial entra com o nível, o HP e as Técnicas da gravação, não os da conta.
- **Como gravar.** Um script de desenvolvimento no servidor (`server/scripts/record-tutorial.ts`, fora das rotas, rodado à mão) monta a luta pelo próprio motor (`startBoardBattle` e `applyBoardVez`, de `server/src/domain/board/board-engine.ts`, que recebem a sorte por parâmetro), com o catálogo do banco local e com tudo fixo:
  - os 3 lados com espécie, nível e Técnicas definidos no script, o último Budflit com o HP do roteiro;
  - a Mochila com o Tônico, a Fruta e a Semente (a luta de teste monta a Mochila vazia e não serve para gravar);
  - uma sorte controlada (sem erro nem crítico, e a captura dando certo na Semente), e as jogadas do bando escolhidas pelo script quando a IA não der a jogada do roteiro;
  - a saída passando pelo mesmo conversor de estado das rotas, para o formato ser o da API.

  O script grava os 3 arquivos em `client/tutorial/`. Um número ajustado à mão depois vale, mas o caminho normal é mudar o script e gravar de novo. O servidor do jogo não muda: o script não é rota nem roda em produção.

### O diretor (fase 03)

- O roteiro fica em `res://tutorial/steps.json`, ao lado da gravação, e é conferido no boot como as cenas da história (um erro abre "Erro nos dados do jogo"). Cada passo tem:
  - `say`: as falas da Lupa, cada uma com o texto e a expressão.
  - `target`: o alvo aceso, por nome (`skill:1`, `hex:q,r`, `creature:enemy:0`, `creature:player:1`, `card:player`, `button:bag`, `button:wait`, `item:<slug>`), ou nada.
  - `await`: o que encerra o passo (`tap` no alvo, `turn` para esperar a vez seguinte terminar de tocar, `next` para um toque em qualquer lugar, `auto` para o diretor mandar sozinho a próxima ação gravada de um aliado, sem toque nem escurecer).
- As vezes dos aliados que o jogador não joga são passos `auto`, com ou sem fala. Como os passos seguem a gravação, a ordem dos passos é a ordem das vezes da gravação. Um passo pode ter versões por inicial quando a fala muda (por exemplo, o "Muito eficaz!" do Budflit no Seedlet).
- A tela da luta dá ao diretor o retângulo de cada alvo pelo nome (`tutorial_target_rect(nome) -> Rect2`) e avisa quando uma vez termina de tocar (um sinal `turn_shown`).
- O escurecer é um `Control` por cima de tudo com um shader que escurece a tela, menos um retângulo de cantos redondos no alvo (a mesma ideia do `starter_spot.gdshader`, mas com retângulo), e uma borda que pulsa. A mãozinha é uma arte nova em pixel (PixelLab ou desenhada), que balança apontando para o meio do alvo.
- O toque travado: o escurecer engole todo toque fora do retângulo do alvo (`mouse_filter` e `_gui_input`), e um toque no alvo passa para o controle de baixo. No passo com `await: next`, qualquer toque avança a fala.

### O fluxo (fase 04)

- O `TutorialFlow` (em `screens/hub/` ou num autoload pequeno, a escolher pela fase) decide quando o tutorial começa: o jogador tem inicial e não tem o Marco `tutorial_concluido` em `Player.story_marks`. Para o jogador novo, isso é logo depois dos parabéns do `HubArrival`. Para quem fechou o jogo no meio, é na próxima abertura do Hub, antes da Home aparecer.
- A chegada do bando na ilha do Hub: 3 `CreatureSprite` do Budflit entram por uma beira da ilha até perto do Domador, a Lupa fala, e o `Router` abre a luta com `{"tutorial": true}` e a abertura de sempre (`BattleIntro`, a música de selvagem).
- O Pular: um botão no canto de cima, por cima do escurecer, da chegada do bando até o fim. Ao confirmar, grava o Marco e vai para a Home.
- O fim: depois da `VictoryResult`, as falas de despedida da Lupa por cima da tela da luta, e então `Session.add_story_marks(["tutorial_concluido"])` e a Home (`Home.go()`). Se o Marco falhar por rede, o jogo tenta de novo na próxima abertura e não mostra o tutorial de novo nesta sessão.
- O servidor não muda. A rota `POST /v1/me/story/marks` já aceita qualquer Marco. A única mudança no banco é uma migration só de dados que liga `tutorial_concluido` para todo jogador que já tem um Ecobeast, como a `introducao_pulada` da [liora-intro](../liora-intro/).

## O que não muda

- O servidor, a não ser a migration de dados.
- A tela da luta fora do tutorial: o `SessionBattleSource` faz exatamente o que o `_begin()` e o `_send()` fazem hoje.
- A abertura, a criação e a escolha do inicial, a não ser o texto e o busto das falas.

## Para conferir

- **Servidor:** a migration liga o Marco a quem já tem Ecobeast, e a quem não tem, não. O `record-tutorial.ts` gera os 3 arquivos, e rodar de novo dá os mesmos arquivos.
- **Cliente, sem janela** (o jeito de `client/zz_tmp_check`): o `RecordedBattleSource` devolve as respostas na ordem certa, escolhe as vezes do inicial pela espécie e acusa uma ação fora do roteiro. O conferidor do `steps.json` recusa um alvo desconhecido.
- **No jogo, pelo dono:** uma conta nova com cada um dos 3 iniciais, do começo ao fim; o Pular; fechar no meio e reabrir; e, antes e depois, o XP, as moedas, a Mochila, a energia, o Bestiário e os contadores iguais.
