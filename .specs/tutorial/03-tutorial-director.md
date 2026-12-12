# 03. O diretor do tutorial

- **Status:** concluída; falta o dono conferir no jogo
- **Depende de:** [01-lupa](01-lupa.md) (o `Lupa` e o retrato) e [02-recorded-battle](02-recorded-battle.md) (o `RecordedBattleSource`, o `turn_shown` e o `tutorial_send`)

## Contexto

Com a luta gravada tocando, falta guiar o jogador: a Lupa fala, a tela escurece menos o alvo, uma mãozinha aponta, e só o alvo aceita o toque. As vezes que o jogador não joga, o diretor joga sozinho ([arquitetura](architecture.md#o-diretor-fase-03)).

## Escopo

- `client/tutorial/steps.json` (novo) e o conferidor dele no boot.
- `client/screens/board_battle/`: `tutorial_director.gd`, `tutorial_spotlight.gd` e `tutorial_spot.gdshader` (novos) e o `board_battle_screen.gd` (os alvos).
- `client/assets/ui/tutorial/hand.png` (novo) e o script que a desenha, ao lado dela (`make_hand.py`).

## Interfaces

- **Consome:** `Lupa.say`, `Lupa.portrait` (fase 01); `RecordedBattleSource.next_body()` e `finished()`, o sinal `turn_shown` e o `tutorial_send(body)` da tela (fase 02).
- **Produz:** `TutorialSteps.load() -> Array[Dictionary]` (os passos da linha do inicial, já com as versões por inicial resolvidas) e `TutorialSteps.errors() -> Array[String]`; a tela `board_battle` ganha `tutorial_target_rect(target: String) -> Rect2` (em coordenadas globais da tela; `Rect2()` quando o alvo não existe agora). O diretor emite `finished` depois do último passo; a fase 04 liga as falas de despedida a ele.

## O roteiro

```json
[
  { "say": [ { "text": "…", "expression": "explaining" } ], "target": "card:player", "await": "next" },
  { "target": "skill:1", "await": "tap" },
  { "await": "auto" },
  { "say": [ { "text": "…", "expression": "surprised", "starter": "seedlet" } ], "await": "turn" }
]
```

- `say`: as falas da Lupa, ditas antes de o alvo acender. Uma fala com `starter` (`ruvo`, `nilu` ou `seedlet`) só vale para aquele inicial. `{inicial}` no texto vira o nome do inicial do jogador.
- `target`: `card:player`, `skill:<1-3>`, `hex:<q>,<r>`, `creature:enemy:<posição>`, `creature:player:<posição>`, `button:bag`, `button:wait`, `item:<slug>`, ou nada.
- `await`: `tap` (o toque no alvo; se o toque manda uma ação, o passo espera também o `turn_shown`), `next` (um toque em qualquer lugar), `turn` (segura a luta no começo da próxima vez do bando, ou antes da vitória, enquanto a Lupa fala; veja "Como ficou") e `auto` (o diretor manda o `next_body()` pelo `tutorial_send` e espera o `turn_shown`).
- O conferidor recusa um `target` ou um `await` desconhecido, uma expressão que não existe e um `starter` desconhecido, e o boot abre a tela "Erro nos dados do jogo", como na história.

## Requisitos

**O roteiro**

- **RF-01:** O `steps.json` segue os 11 passos do [README](README.md#os-passos-da-luta), na ordem das vezes das 3 gravações da fase 02, com um `auto` para cada vez de aliado que o jogador não joga e um `turn` para cada vez do bando. As falas, a revisar pelo dono:

| Passo | Expressão | Fala |
| --- | --- | --- |
| 1 | explaining | Na luta, cada Ecobeast age na sua vez. Quem é mais rápido vai primeiro! |
| 1 | explaining | Agora é a vez de {inicial}. O cartão dele fica aqui embaixo. |
| 2 | explaining | Primeiro, chega mais perto. Toque no hexágono brilhando para andar. |
| 3 | explaining | Agora ataque! Toque na Técnica... |
| 3 | explaining | ...e depois no Budflit que você quer acertar. |
| 4 | happy | Vez do Glimshell! Luz é muito eficaz contra Inseto. Use a Técnica de Luz! |
| 4 | surprised | Viu só? Muito eficaz! Escolher o Elemento certo faz toda a diferença. |
| 5 | curious | Opa, agora é a vez deles. Fique de olho! |
| 6 | explaining | Viu o número nessa Técnica? As mais fortes precisam esperar umas vezes antes de usar de novo. |
| 7 | explaining | Alguém apanhou bastante. Abra a Mochila! |
| 7 | explaining | Toque no Tônico Leve... |
| 7 | explaining | ...e no Ecobeast que vai beber. |
| 8 | neutral | Às vezes o melhor é esperar. Toque em Passar para pular a vez. |
| 9 | surprised | Espera, espera! Não derruba esse último! Ele está fraquinho e eu quero estudar ele! |
| 10 | explaining | Primeiro, uma Fruta. Ecobeast de barriga cheia fica mais fácil de capturar. |
| 10 | explaining | Abra a Mochila, escolha a Amora e jogue nele. |
| 11 | happy | Agora a Semente de Vínculo! Mira nele! |
| 11 | surprised | Conseguimos!! |

**O escurecer e a mãozinha**

- **RF-02:** O `TutorialSpotlight` é um `Control` que cobre a tela inteira por cima da luta, com o `tutorial_spot.gdshader`: escurece tudo (preto a 65%), menos um retângulo de cantos redondos no alvo, com uma borda clara que pulsa devagar. Sem alvo, não escurece.
- **RF-03:** A mãozinha (`hand.png`, pixel art de uns 24×24 com contorno escuro, desenhada pelo `make_hand.py` e mostrada em escala inteira com o filtro Nearest) aponta para o meio do alvo, entrando de baixo à direita, e balança de leve.
- **RF-04:** O alvo acompanha o lugar dele: se o retângulo muda (o painel da Mochila abriu, a câmera do tabuleiro andou), o buraco e a mãozinha vão junto.

**O toque travado**

- **RF-05:** Enquanto o diretor roda, todo toque fora do alvo é engolido, incluindo a pinça e o arraste do tabuleiro, o histórico e o cartão de detalhe da Técnica. Um toque dentro do alvo passa para o controle de baixo e vale como a ação normal da tela.
- **RF-06:** Durante uma fala, só a caixa de fala recebe o toque (para passar a fala), e o escurecer fica sem buraco.
- **RF-07:** No passo `auto`, nada acende e nenhum toque vale, até o `turn_shown`.

**A tela da luta**

- **RF-08:** A tela abre o `TutorialDirector` no lugar da interface normal de começo, quando está com `{"tutorial": true}`, e o diretor só começa depois da abertura da luta (o zoom e a primeira vez).
- **RF-09:** O `tutorial_target_rect` acha cada alvo: o cartão do jogador, os cartões de Técnica, a célula do tabuleiro (pelo `BoardView`), o Ecobeast no tabuleiro pela posição, o botão da Mochila, o Passar e a linha do item no `BattleItemsPanel` pelo slug.
- **RF-10:** A caixa de fala do diretor fica acima do painel do pé, sem cobrir o alvo. Quando o alvo está no pé, ela vai para o alto da tela.

## Fora do escopo

- O Pular, a chegada do bando, a despedida e o Marco (fase 04).

## Para conferir

- **Sem janela:** o conferidor aceita o `steps.json` e recusa um alvo inventado; para cada inicial, a contagem de passos `tap`, `auto` e `turn` que mandam ação bate com o número de `turns` da gravação.
- **Prévia:** uma captura do passo 3 (a Técnica acesa, a mãozinha e a fala com o busto), renderizada em PNG e mandada ao dono.
- **No jogo:** pelo F5, a luta do tutorial do começo à "CAPTURA!" com os 3 iniciais, tocando só onde a mãozinha aponta, e conferindo que tocar fora não faz nada.

## Como ficou

- **Arquivos:** `client/tutorial/steps.json` (28 passos); em `client/screens/board_battle/`, o `tutorial_steps.gd` (`TutorialSteps`), o `tutorial_director.gd` (`TutorialDirector`), o `tutorial_spotlight.gd` (`TutorialSpotlight`) e o `tutorial_spot.gdshader`; a `client/assets/ui/tutorial/hand.png`, de 24×24, pelo `make_hand.py` (uma luva branca com o punho dourado, mostrada a 72 px). O boot (`main.gd`) junta o `TutorialSteps.errors()` aos erros da história. As cores do escurecer são `UiPalette.TUTORIAL_SHADE` e `TUTORIAL_SPOT`.
- **Interfaces:** `TutorialSteps.load(starter_species_id) -> Array[Dictionary]` (recebe o inicial, porque o roteiro não lê o `Session`), `TutorialSteps.errors()` e `TutorialSteps.check(parsed)`. O conferidor também conta as vezes que o roteiro manda (`auto` e `tap` em `creature:*` ou `button:wait`) e as compara com os `turns` de cada gravação. A tela ganhou o `class_name BoardBattleScreen` e, além do `tutorial_target_rect`, o `tutorial_hits(alvo, ponto)` (no tabuleiro, pelo hexágono que o toque escolheria), o `tutorial_target_reached(alvo)` (andou, escolheu a Técnica, abriu a Mochila ou o item), o `tutorial_reveal(alvo)` (traz o hexágono para a área do tabuleiro) e os apoios da caixa (`tutorial_dialog_floor`, `_bottom` e `_ceiling`). A tela cria o diretor no `_ready` com `{"tutorial": true}`, por cima de tudo; ele começa no primeiro `turn_shown`. O `RecordedBattleSource` ganhou `sent()`, `line_slug`, `line_species_id` e `turn_count`; o `BattleItemsPanel`, `item_rect(slug)`, `target_rect(team_index)` e `is_choosing_target()`; o `TamerGreetingPanel`, `advance()` (o mesmo que tocar na caixa).
- **O que divergiu, e por quê:**
  - **O `turn`.** A gravação traz as vezes do bando dentro da resposta da vez anterior do jogador, e o `turn_shown` só sai quando o jogador vai agir de novo. Por isso o `turn` não espera o `turn_shown`: a tela chama `await diretor.hold()` no começo de cada vez do bando e antes da `VictoryResult`, e o passo `turn` segura a luta ali enquanto a Lupa fala. Há um `turn` por vez do bando depois do começo (5) e um antes da vitória, onde a Lupa diz "Conseguimos!!" antes da faixa. Se a tela chegar à vez do jogador sem pausar, o passo segue sem travar.
  - **O roteiro** segue a tabela do pedido: o "Viu só? Muito eficaz!" e o "Opa, agora é a vez deles" saem juntos na pausa antes da 1ª vez do bando; o "Espera, espera!" sai na pausa antes da vez do último Budflit. Nenhuma fala por inicial foi preciso: o Budflit não acerta "muito eficaz" no Seedlet na gravação (a Técnica dele é de dano normal). O `starter` funciona e é conferido.
  - **A caixa de fala (RF-10):** fica acima do painel do pé; se ali cobrir o alvo (contando o busto), desce para cima do painel do pé e, por último, sobe para o alto, onde cobrir menos. Com a Mochila aberta, ela fica sobre o painel do pé.
  - **A última fala** de um passo com alvo fica na tela junto com o alvo aceso; as anteriores pedem um toque na caixa.
  - **A câmera:** no tutorial, a pinça, o arraste e a roda ficam desligados, e o voltar do Android não faz nada enquanto o diretor roda.
- **Conferido sem janela** (`client/zz_tmp_check`, apagada): o conferidor aceita o `steps.json` e recusa alvo, `await`, expressão e inicial inventados; os 3 iniciais têm 11 vezes mandadas pelo roteiro; a luta dos 3 iniciais, tocada por eventos de toque reais nos alvos, chega à captura, à `VictoryResult` e ao `finished`; em cada passo `tap`, toques fora do alvo (botões, Técnicas, histórico, outros hexágonos) e a roda não mudam nada.
- **Prévia:** `mockups/03-director-preview.png` (o passo 3 com o Ruvo).
