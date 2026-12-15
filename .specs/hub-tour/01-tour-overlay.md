# 01. O overlay dividido e o diretor do tour

- **Status:** concluída; falta o dono conferir no jogo
- **Depende de:** [tutorial](../tutorial/) (o diretor da luta), [README](README.md) e [arquitetura](architecture.md) desta iniciativa

> **Para quem implementa:** siga as tarefas na ordem, marcando cada `- [ ]`. O cliente não tem framework de testes: cada tarefa confere pela cena temporária sem janela (`client/zz_tmp_check/`, apagada no fim; o jeito da memória do projeto) e pelo boot do jogo. **Um commit só, no fim da fase** (regra do projeto), com o tipo `feat`.

**Meta:** tirar o escurecer, a mãozinha, a caixa da Lupa e o toque travado de dentro da luta do tutorial para servirem em qualquer tela, e criar o diretor do tour (o autoload `Tour`) com o roteiro `res://tutorial/tour.json` conferido no boot. Nenhum trecho do tour começa sozinho ainda: os gatilhos, os alvos das telas e os eventos do `Session` vêm nas fases 05 e 06.

**Arquitetura:** um `TutorialOverlay` (Control) cuida do que se vê e do que passa de toque; quem o usa diz o modo e dá um **anfitrião**, o objeto que sabe onde fica cada alvo. A luta continua com o `TutorialDirector`, agora por cima do overlay. O `Tour` é um autoload numa `CanvasLayer`, que segue os passos do roteiro de tela em tela, usando a tela da vez (`Router.current_screen()`) como anfitrião.

**Stack:** Godot 4.7, GDScript tipado.

## Contexto

A luta do tutorial já tem tudo o que o tour precisa, mas preso à `BoardBattleScreen` (`client/screens/board_battle/tutorial_director.gd`). O tour atravessa 5 telas (a Home, a Loja, o Explorar, o Arquipélago e o mapa de Liora) e precisa sobreviver às trocas de tela, por isso mora num autoload: um nó que o Godot cria no boot e que vive o jogo inteiro, como o `Router` e o `BattleIntro`.

## Escopo

- `client/ui/tutorial/` (pasta nova): `tutorial_overlay.gd` (novo), e o `tutorial_spotlight.gd`, o `tutorial_spot.gdshader` e o `tutorial_skip.gd` movidos de `screens/board_battle/` (com os `.uid`, por `git mv`).
- `client/screens/board_battle/tutorial_director.gd`: passa a usar o overlay.
- `client/ui/tutorial/tour_script.gd` (novo, `class_name TourScript`) e `client/tutorial/tour.json` (novo, as falas do README).
- `client/core/autoload/tour.gd` (novo, autoload `Tour`) e o `project.godot`.
- `client/core/autoload/router.gd` (o voltar passa pelo `Tour`) e `client/screens/main/main.gd` (o conferidor no boot).

## Fora do escopo

- Os `tutorial_target_rect` da Home, da Loja, do Explorar, do Arquipélago e do mapa (fases 05 e 06).
- Os sinais `item_bought`, `quest_accepted` e `quest_declined` do `Session` e da conversa de missão (fases 05 e 06). Aqui o `Tour` só tem a porta de entrada dos eventos.
- O que fazer quando uma compra falha (fase 05).
- A mudança da fala da despedida da luta (fase 05).
- O F5 "Tour do Hub" e a migration `tour_done` (fase 05).

## Global Constraints

- GDScript tipado: declaração sem tipo é erro de script no projeto.
- Nenhuma cor fixa: as do escurecer continuam vindo de `UiPalette.TUTORIAL_SHADE` e `UiPalette.TUTORIAL_SPOT`.
- Código sem comentário por padrão; só o porquê que evita bug, em uma linha.
- Textos do jogador em pt-BR; nada do Pokémon.
- Os 3 Marcos do tour, exatamente: `tour_hub`, `tour_arquipelago`, `tour_liora`, nessa ordem. O tour só vale para quem tem `tutorial_concluido`.
- As expressões da Lupa são as chaves de `Lupa.PORTRAITS` (`neutral`, `happy`, `explaining`, `curious`, `surprised`).
- Um alvo que não aparece em **10 s** pula o passo com `push_warning`, sem travar.
- O autoload `Tour` fica na camada **90**: acima das telas e abaixo do `BattleIntro` (100).

## Review Focus

- **A luta do tutorial depois da divisão:** o treino do F5 ("Luta do tutorial") tocado do bando à despedida, com os mesmos alvos, falas e toques de hoje, sem passo a mais nem a menos (tarefa 2).
- **Um alvo que nunca aparece:** o passo é pulado depois do tempo, com aviso, e o tour segue (tarefa 5).
- **O jogador em outra tela no meio de um passo** (abriu uma sala, caiu numa luta): o overlay some, o toque fica livre, e o passo volta quando a tela do passo volta à frente (tarefa 5).
- **O voltar do aparelho com o tour rodando:** abre o Pular; com o alvo `button:back`, passa para a tela (tarefa 6).
- **O Pular sem rede:** o tour fecha, os Marcos recusados não travam, e nenhum trecho volta nesta abertura do jogo (tarefa 6).

## Requisitos

- **RF-01:** o `TutorialOverlay` faz o escurecer com o buraco no alvo, a mãozinha balançando sobre o meio dele, a caixa da Lupa no lugar que cobre menos o alvo, e trava os toques conforme o modo.
- **RF-02:** a luta do tutorial fica igual: as mesmas falas, os mesmos alvos, a mesma ordem, os mesmos toques aceitos e recusados, o mesmo Pular e a mesma despedida.
- **RF-03:** o `tour.json` é conferido no boot junto com o `steps.json`; um erro abre "Erro nos dados do jogo" com a lista.
- **RF-04:** o `Tour` toca um trecho do roteiro: espera a tela de cada passo, fala, acende o alvo e espera o toque, o "seguir" ou o evento; no fim, grava o Marco do trecho (menos no treino).
- **RF-05:** o Pular do tour grava os 3 Marcos de uma vez e fecha o tour onde o jogador estiver.
- **RF-06:** sem rede, um Marco recusado não trava, e o trecho não volta até o próximo boot.

## Desenho técnico

### O anfitrião

Qualquer objeto com estes métodos; os que faltarem usam o padrão:

| Método | Padrão | A luta |
| --- | --- | --- |
| `tutorial_target_rect(alvo: String) -> Rect2` (global, ou `Rect2()` se não está na tela) | `Rect2()` | já tem |
| `tutorial_hits(alvo: String, ponto: Vector2) -> bool` | o retângulo do alvo contém o ponto | já tem |
| `tutorial_dialog_floor() -> float`, `tutorial_dialog_bottom() -> float` (y global) | o pé da tela menos `TutorialOverlay.BOX_MARGIN` | já tem |
| `tutorial_dialog_ceiling() -> float` | o topo da área segura (`DisplayServer.get_display_safe_area()`, 0 no PC) | já tem |

### O overlay

`class_name TutorialOverlay extends Control`, em tela cheia, com o `TutorialSpotlight`, a mãozinha, o `TamerGreetingPanel` e o `TutorialSkip` como filhos (o código de hoje do diretor, movido).

- `enum Mode { OFF, BLOCK, SAYING, TARGET, NEXT }`. `OFF`: nada escurece e nada é travado. `BLOCK`: todo toque é engolido (a vez do bando, a tela carregando). `SAYING`: só a caixa passa. `TARGET`: a caixa e o alvo passam. `NEXT`: qualquer soltura avança a caixa ou emite `next_tapped`.
- `var host: Object`, `var mode: Mode`.
- `signal next_tapped`, `signal target_tapped` (a soltura de um aperto que passou para o alvo), `signal skipped` (o Sim do Pular).
- `func say(lines: Array, target: String, keep_last: bool) -> void` (com `await`; as falas já com o texto pronto e a expressão em `StringName`), `func light(target: String) -> void`, `func clear() -> void` (sem buraco, sem mão, sem caixa, `OFF`), `func close_box() -> void`, `func steady(target: String, max_frames: int) -> bool` (`true` se o alvo existiu e parou no lugar dentro do limite).
- `func handle_back() -> bool` e `func is_skip_open() -> bool`, do Pular.
- Constantes que saem do diretor: `HAND`, `HAND_SIDE`, `HAND_TIP`, `HAND_BOB`, `HAND_BOB_SECONDS`, `BOX_MARGIN`, `BOX_GAP`.

### O roteiro

`res://tutorial/tour.json`: uma lista de trechos `{"mark": "tour_hub", "steps": [...]}`. Cada passo:

```json
{"screen": "shop", "say": [{"text": "Leva 3 para começar...", "expression": "explaining"}], "target": "shop:buy", "await": "event:bought", "quantity": 3}
```

- `screen`: um id de `Router.SCREENS`.
- `await`: `next`, `tap` ou `event:<bought|quest_accepted|quest_declined>`. O `tap` pede alvo. O `free: true` só com `event:`.
- `target`: vazio ou um destes padrões: `^tile:shop$`, `^button:(battle|explore|back)$`, `^card:first_steps$`, `^shop:item:[a-z0-9_]+$` (o slug existe no catálogo), `^shop:buy$`, `^banner:(wild|archipelago)$`, `^island:(open:first|progress|next)$`, `^npc:offer$`.
- `quantity`: só com o alvo `shop:buy`, inteiro de 1 a 99.
- `skip_if`: vazio ou `no_offer`.
- `{nome}` vira o nome do Domador e `{inicial}` o nome da espécie do primeiro Ecobeast da equipe.

`class_name TourScript extends RefCounted`:

- `const PATH := "res://tutorial/tour.json"`, `const MARKS: Array[StringName] = [&"tour_hub", &"tour_arquipelago", &"tour_liora"]`, `const GATE_MARK := &"tutorial_concluido"`, `const EVENTS: Array[String] = ["bought", "quest_accepted", "quest_declined"]`.
- `static func errors() -> Array[String]` e `static func check(parsed: Variant) -> Array[String]` (o mesmo jeito do `TutorialSteps`; mensagens começam com "Tour, trecho N, passo M:").
- `static func section(mark: StringName) -> Array[Dictionary]`: os passos do trecho, já normalizados (`screen: StringName`, `say: Array[Dictionary]` com `text` e `expression: StringName`, `target: String`, `await: String` (`next`, `tap` ou `event`), `event: StringName`, `free: bool`, `quantity: int`, `skip_if: String`).
- `static func pending_mark(marks: Array[String]) -> StringName`: vazio sem `GATE_MARK`; senão o primeiro de `MARKS` que falta; vazio se não falta nenhum.

O `check` também confere: os 3 Marcos aparecem uma vez cada, na ordem de `MARKS`; todo trecho tem pelo menos um passo.

### O `Tour`

`client/core/autoload/tour.gd`, `extends CanvasLayer`, `layer = 90`, sem `class_name` (o nome do autoload já é global), registrado no `project.godot` depois do `Router` e do `Session`. Ele cria um `TutorialOverlay` filho.

- `signal section_finished(mark: StringName)`, `signal skipped`.
- `var steady_timeout_seconds := 10.0` (a checagem sem janela baixa o valor).
- `func start(mark: StringName, practice: bool = false) -> void`: toca o trecho do `TourScript.section(mark)` pelo `play`; recusa (com `push_warning`) se já estiver rodando.
- `func play(mark: StringName, steps: Array[Dictionary], practice: bool) -> void`: toca passos já normalizados; a checagem sem janela usa direto.
- `func is_running() -> bool`, `func handle_back() -> bool`.
- `func notify(event: StringName) -> void`: a porta dos eventos, que as fases 05 e 06 ligam aos sinais do `Session`.
- `static var _left_ids: Dictionary[String, bool]`: quem pulou ou fechou um trecho nesta abertura com o Marco recusado (o mesmo jeito do `TutorialFlow`, RF-06). `func pending() -> StringName` devolve vazio para eles, senão o `TourScript.pending_mark` do `Session.player`.

Cada passo:

1. Enquanto `Router.current_id() != passo.screen`: o overlay em `OFF`, escondido. É a regra do jogador em outra tela.
2. Com alvo: o overlay em `BLOCK`, escurecido sem buraco, e `steady(alvo, timeout em frames)`. Se não aparecer, `push_warning("Tour: o alvo %s não apareceu em %s.")` e o próximo passo.
3. As falas (`say`); com alvo e `await` diferente de `next`, a última fica na tela junto com o alvo.
4. O `await`: `next` acende o alvo (se houver) em `NEXT` e espera `next_tapped`; `tap` acende em `TARGET` e espera `target_tapped`; `event` acende em `TARGET` (ou `OFF` com `free`) e espera o `notify` daquele evento. Se a tela da vez mudar no meio, volta ao item 1 sem perder o passo.
5. No fim do trecho: `clear()`, `Session.add_story_marks([mark])` se não for treino, `section_finished`.

O Pular (o `skipped` do overlay) grava os 3 Marcos de uma vez (se não for treino), fecha o overlay e emite `skipped`. O `handle_back`: com o Pular aberto, fecha ele; com o alvo do passo igual a `button:back`, devolve `false` (o voltar segue para a tela); rodando, abre o Pular e devolve `true`; parado, `false`. O `Router.back()` chama o `Tour.handle_back()` logo depois da checagem do `BattleIntro`.

## Tarefas

### Tarefa 1: mover as peças para `ui/tutorial/`

**Arquivos:** `git mv` de `screens/board_battle/tutorial_spotlight.gd`, `tutorial_spot.gdshader` e `tutorial_skip.gd` (e os `.uid`) para `client/ui/tutorial/`; o `preload` do shader no `tutorial_spotlight.gd`.

- [x] Mover e corrigir o caminho do shader.
- [x] `godot --headless --path client --editor --quit` (o cache de classes) e `godot --headless -d --path client --quit-after 60`: nenhum erro novo (compare com os avisos antigos da memória do projeto).

### Tarefa 2: o `TutorialOverlay` e a luta por cima dele

**Arquivos:** criar `client/ui/tutorial/tutorial_overlay.gd`; mudar `client/screens/board_battle/tutorial_director.gd`.

**Interfaces:** produz o `TutorialOverlay` (veja o desenho). O diretor guarda a mesma API pública de hoje (`finished`, `skipped`, `hold_reached`, `hold_released`, `next_tapped`, `is_running`, `state_name`, `target`, `handle_back`, `is_skip_open`, `farewell`, `hold`), que a tela da luta e a checagem do tutorial usam.

- [x] Escrever a checagem: em `client/zz_tmp_check/`, a cena que toca o treino do F5 (`TutorialFlow.open_battle(foco, true)`) por toques nos alvos do `steps.json`, como a checagem da [tutorial/04](../tutorial/04-tutorial-flow.md#como-ficou), e confere: cada passo acende o alvo esperado (`target()`), um toque fora do alvo não chega à tela, a luta chega à vitória, a despedida fala as 3 falas, e o `tutorial_finished` sai uma vez.
- [x] Rodar a checagem antes da mudança e guardar a saída: ela passa no código de hoje.
- [x] Criar o overlay movendo do diretor o escurecer, a mão, a caixa (`_place_box`, `_covered`, `_portrait_rise`), o seguir do alvo, o `_steady` e o toque travado (`_input`, `_passes`), com o anfitrião no lugar do `_screen`. O estado do diretor vira o `mode` do overlay: `IDLE` e `DONE` são `OFF`, `BUSY` é `BLOCK`, e os outros têm o mesmo nome.
- [x] O diretor monta o overlay com `host = _screen` e fica só com a gravação, o `turn`, o `auto`, o `hold`, o `tutorial_reveal`, o `tutorial_target_reached` e a despedida.
- [x] Rodar a checagem de novo: a mesma saída de antes.

### Tarefa 3: o roteiro e o conferidor

**Arquivos:** criar `client/ui/tutorial/tour_script.gd` e `client/tutorial/tour.json`; mudar `client/screens/main/main.gd` (o `TourScript.errors()` ao lado do `TutorialSteps.errors()`).

**Interfaces:** produz o `TourScript` (veja o desenho).

- [x] Escrever a checagem: o `check` recusa, cada um com a sua mensagem, um alvo desconhecido (`tile:bag`), uma tela que não existe (`loja`), um evento desconhecido (`event:sold`), um `tap` sem alvo, um `free` sem `event:`, um `quantity` fora do `shop:buy` e um de 0, uma expressão desconhecida (`angry`), um slug de item que não existe (`shop:item:nada`), um trecho sem passos, e os Marcos fora de ordem ou repetidos; e aceita o `tour.json` do projeto sem nenhum erro. O `pending_mark` dá vazio sem `tutorial_concluido`, `tour_hub` só com ele, `tour_liora` com os dois primeiros, e vazio com os 3.
- [x] Rodar: falha (o `TourScript` não existe).
- [x] Escrever o `TourScript` e o `tour.json` com os 3 trechos e as falas do [README](README.md#como-funciona), passo a passo (o 5b sem fala; o 4 com `quantity: 3` e `event:bought`; o 17 com `free: true`, `event:quest_accepted` e `skip_if: no_offer`; o 18 com `skip_if: no_offer`). A fala da recusa do passo 17 fica para a fase 06.
- [x] Rodar: passa. Rodar o boot (`--quit-after 60`): sem a tela de erro.

### Tarefa 4: o autoload `Tour` tocando um trecho

**Arquivos:** criar `client/core/autoload/tour.gd`; registrar no `client/project.godot`.

**Interfaces:** consome o `TutorialOverlay` e o `TourScript`; produz o `Tour` (veja o desenho).

- [x] Escrever a checagem: com um trecho de teste montado na checagem (o `Tour` aceita os passos prontos por `func play(mark: StringName, steps: Array[Dictionary], practice: bool) -> void`, que o `start` chama com o `TourScript.section`), na tela `placeholder`: um passo `next` sem alvo termina com um toque em qualquer lugar; um passo `event` termina com `Tour.notify(&"bought")` e não termina com `notify(&"quest_accepted")`; `{nome}` e `{inicial}` aparecem trocados no texto da caixa; no fim, `section_finished` sai com o Marco e, em treino, o `Session.add_story_marks` não é chamado (o serviço trocado por um dublê, como na checagem da tutorial/04).
- [x] Rodar: falha.
- [x] Escrever o `Tour` e registrar o autoload.
- [x] Rodar: passa.

### Tarefa 5: o alvo que não aparece e a outra tela

**Arquivos:** `client/core/autoload/tour.gd`.

- [x] Escrever a checagem: com `steady_timeout_seconds = 0.5`, um passo `tap` com um alvo que a `placeholder` não tem é pulado, com o aviso, e o passo seguinte começa; durante um passo `next` na `placeholder`, um `Router.push` de outra tela deixa o overlay em `OFF` e escondido, e o `Router.back()` traz o passo de volta, que ainda termina com um toque.
- [x] Rodar, corrigir o que falhar e rodar de novo: passa.

### Tarefa 6: o Pular, o voltar e a rede

**Arquivos:** `client/core/autoload/tour.gd`, `client/core/autoload/router.gd`.

- [x] Escrever a checagem: o `Router.back()` com o tour rodando abre o Pular e não troca a tela; de novo, fecha o Pular; num passo com alvo `button:back`, o `Router.back()` troca a tela. O Sim do Pular, fora do treino, chama o `add_story_marks` uma vez com os 3 Marcos e deixa o `Tour.is_running()` falso. Com o dublê recusando o Marco, o `Tour.pending()` dá vazio até o fim da checagem.
- [x] Rodar: falha.
- [x] Escrever o `handle_back`, a ligação no `Router.back()` e o Pular.
- [x] Rodar: passa.

### Tarefa 7: conferir tudo e commitar

- [x] Rodar de novo as checagens das tarefas 2 a 6 juntas.
- [x] `godot --headless -d --path client --quit-after 60`: nenhum erro nem aviso novo.
- [x] Apagar `client/zz_tmp_check/`.
- [x] Marcar esta spec como `concluída`, com a seção "Como ficou" (os arquivos, o que divergiu e o que foi conferido), o status da fase no [README](README.md#fases) da iniciativa, o parágrafo da `hub-tour` no fim do `.specs/history.md` e a seção "Tutorial" do `client/SYSTEMS.md` (o overlay e o `Tour`).
- [x] Commitar só os arquivos da fase (a pasta é dividida com outras sessões: `git add` dos arquivos e `git commit` com os mesmos caminhos):

```bash
git commit -m "feat: o overlay do tutorial dividido e o diretor do tour (hub-tour 01)"
```

## Critérios de aceite

- [x] O treino do F5 da luta do tutorial toca igual a antes (a checagem da tarefa 2 dá a mesma saída).
- [x] O boot confere o `tour.json`, e um erro nele abre "Erro nos dados do jogo".
- [x] O `Tour` toca um trecho de teste, pula o alvo que não aparece, some em outra tela, abre o Pular no voltar e grava os Marcos (as checagens das tarefas 4 a 6).
- [x] O jogo abre sem erro nem aviso de script novo.
- [x] PELO_DONO o F5 "Luta do tutorial" do começo ao fim, com o Pular no meio.

## Verificação

```bash
godot --headless --path client --editor --quit
godot --headless --path client res://zz_tmp_check/check.tscn
godot --headless -d --path client --quit-after 60
```

## Como ficou

- **Arquivos:** novos, o `client/ui/tutorial/tutorial_overlay.gd` (`TutorialOverlay`), o `client/ui/tutorial/tour_script.gd` (`TourScript`), o `client/tutorial/tour.json` (os 3 trechos, 21 passos) e o `client/core/autoload/tour.gd` (o autoload `Tour`, registrado no `project.godot`); movidos de `screens/board_battle/` para `client/ui/tutorial/`, o `tutorial_spotlight.gd`, o `tutorial_spot.gdshader` e o `tutorial_skip.gd`; mudados, o `tutorial_director.gd` (agora por cima do overlay), o `router.gd` (o voltar passa pelo `Tour.handle_back()`), o `main.gd` (o `TourScript.errors()` no boot) e o `tutorial_skip.gd` (o `reset()`).
- **O que divergiu, e por quê:**
  - O `TutorialSkip` ganhou o `reset()`: o Sim deixava a pergunta aberta e as respostas desligadas, o que não importava na luta (a tela sai), mas o `Tour` vive o jogo inteiro e usa o Pular de novo. O overlay tem o `reset_skip()`, e o `Tour` o chama a cada fim.
  - A última fala de cada passo fica sempre na tela junto com a espera do passo; um passo `next` termina com um toque na última fala, sem um toque a mais.
  - O passo livre (o 17) mostra a fala com o alvo aceso até um toque e só então solta a tela; do jeito do plano, a fala sumia no mesmo frame. Enquanto outra tela está na frente, o overlay e o Pular somem, e o voltar é da tela.
  - Um toque no alvo que troca de tela (o ladrilho da Loja, o Voltar, o Explorar, o banner e o cartão de Liora) termina o passo antes de o `Tour` olhar a tela da vez; o `target_tapped` sai na hora, e não adiado.
  - O `Tour` passa a ser o último filho da raiz quando um trecho começa: o `_input` vai do último nó para o primeiro, e a trava precisa ver o toque antes das telas (a pinça e o joystick do mapa).
  - A checagem da luta toca o primeiro ponto do alvo que o `tutorial_hits` aceita, e não o meio dele: com a câmera deixando o inimigo meio fora da área do tabuleiro, o meio do hexágono cai fora, e o diretor antigo travava igual numa nova rodada. Não é uma regressão.
- **Conferido sem janela** (`client/zz_tmp_check`, apagada): a luta do tutorial tocada por toques do bando à despedida, com a mesma saída antes e depois (17 alvos, 21 falas e o `tutorial_finished` uma vez), e um toque fora do alvo sem abrir a Mochila; o `TourScript.check` recusando cada caso da tarefa 3 e aceitando o `tour.json`; o `Tour` tocando um trecho de teste com o `{nome}` e o `{inicial}`, o evento certo e o errado e o treino sem Marco; o alvo que não aparece pulado; a outra tela escondendo o overlay; o voltar abrindo e fechando o Pular; o Sim gravando os 3 Marcos uma vez; o `pending()` vazio sem rede; o `button:back` passando; o toque que troca de tela terminando o passo; o passo livre; e a trava vendo o toque antes de um nó mais novo da raiz. O boot com `-d` sem erro nem aviso novo.
- **Para depois** (achados menores da revisão final): o tempo do alvo que não aparece é contado em frames (10 s a 60 FPS, mais num celular lento); o `start` de um Marco que não existe toca um trecho vazio e grava esse Marco; um Pular no meio de várias falas deixa uma espera que outra rodada pode acordar (hoje toda fala do tour é uma só); uma tela trocada por código durante a espera do alvo fica travada até o tempo acabar; e o `TourScript` dá erro de execução, e não um erro listado, num `free` que não é booleano.
