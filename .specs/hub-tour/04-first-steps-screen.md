# 04. Os Primeiros passos no jogo

- **Status:** concluída em 2026-12-16 (prévia aprovada em 2026-12-15, "Pode aplicar"); falta o dono conferir no jogo
- **Depende de:** [03-first-steps-server](03-first-steps-server.md) (as rotas), [hub-start/28](../hub-start/28-quest-screen.md) (a tela de Missões), [hub-start/31](../hub-start/31-home-showcase.md) (o cartão da missão na Home), [README](README.md) e [arquitetura](architecture.md) desta iniciativa
- **Prévia:** [mockups/first-steps.png](mockups/first-steps.png). À esquerda, a Home com o cartão em andamento e com um presente pronto; à direita, a pílula na tela de Missões.

> **Para quem implementa:** siga as tarefas na ordem, marcando cada `- [ ]`. O cliente não tem framework de testes: cada tarefa confere pela cena temporária sem janela (`client/zz_tmp_check/`, apagada no fim) e, para o desenho, por uma captura com janela comparada com a prévia. **Um commit só, no fim da fase**, com o tipo `feat`.

**Meta:** o jogador vê os Primeiros passos e pega os presentes. Na Home, um cartão embaixo do da missão mostra o passo da vez. Na tela de Missões, uma terceira pílula, "Primeiros passos", lista todos, com o botão "Pegar" nos prontos.

**Arquitetura:** o `Session` guarda a lista (`first_steps`) e avisa quando ela muda. Ele relê a lista junto com as missões e depois de gravar o Marco `tutorial_concluido`. A Home e a tela de Missões só desenham o que o `Session` tem. Pegar passa pelo `Session`, que atualiza as moedas e as Pérolas do jogador com os saldos que o servidor devolve.

**Stack:** Godot 4.7, GDScript tipado.

## Escopo

- `client/domain/models/first_step.gd` (novo, `FirstStep`).
- `client/core/services/game_service.gd` e `api_game_service.gd`: as duas rotas.
- `client/core/autoload/session.gd`: a lista, o sinal, a leitura e o pegar.
- `client/screens/hub/hub_first_steps_card.gd` (novo, `HubFirstStepsCard`) e o `hub_screen.gd`: o cartão na coluna da esquerda e o "!" do pergaminho.
- `client/screens/quests/first_step_card.gd` (novo, `FirstStepCard`) e o `quest_screen.gd`: a pílula e a lista.

## Fora do escopo

- O alvo `card:first_steps` do tour (fase 05). O cartão fica numa variável da Home, pronto para ele.
- Um ícone por tipo de meta: todos os passos usam o presente (`gift.png`), porque a rota não manda o tipo.
- Um som ou uma animação ao pegar, além do que o botão já faz.

## Global Constraints

- O servidor decide tudo: o progresso, a meta e se dá para pegar. O cliente só mostra e chama.
- O cartão da Home some na chegada, sem lista, e quando todos foram pegos.
- A pílula "Primeiros passos" só aparece com a lista não vazia.
- GDScript tipado, sem cor fixa (`UiPalette.HUD_*`), poucos comentários, textos em pt-BR.

## Review Focus

- **Pegar sem rede, ou o servidor recusando:** o botão volta a funcionar, a mensagem de erro aparece no cartão, e nada muda no saldo (tarefa 4).
- **Dois toques rápidos no "Pegar":** uma chamada só (tarefa 4).
- **O último passo pego:** o cartão da Home some, e a pílula continua com os passos pegos (tarefa 3 e tarefa 4).
- **A lista mudando com a tela de Missões aberta** (uma missão entregue numa tela de baixo): a lista se redesenha sem perder a rolagem (tarefa 4).
- **Uma resposta com um campo estranho** (meta 0, progresso negativo): o passo é ignorado, sem erro (tarefa 1).

## Requisitos

- **RF-01:** o `FirstStep` lê o passo da rota; o `Session.first_steps` tem a lista em ordem, e o sinal `first_steps_changed` avisa quando ela muda.
- **RF-02:** o `Session` relê a lista no fim de cada `load_quests` e depois de gravar o `tutorial_concluido`.
- **RF-03:** o cartão da Home, no jeito do da missão: o presente, "Primeiros passos" com o número à direita (ou "Pronto!" em dourado), o título e a barra. Mostra o primeiro passo pronto ou, sem nenhum pronto, o primeiro que falta. Pronto, ganha o aro e a barra dourados. Tocar abre as Missões na pílula "Primeiros passos".
- **RF-04:** o pergaminho da Home ganha o "!" também quando há um passo pronto.
- **RF-05:** a tela de Missões ganha a terceira pílula. Nela, a frase "Cumpra as metas e ganhe presentes da Lupa." e um `FirstStepCard` por passo, os prontos primeiro, depois os que faltam e por fim os pegos: o disco com o presente, o título, "Passo N de M", a barra e o número (ou "Pronto!" com o botão dourado "Pegar", ou "✓ Presente pego", apagado) e as pílulas do presente (moedas, Pérolas e item).

## Desenho técnico

- `FirstStep`: `id`, `title`, `amount`, `progress`, `coins`, `pearls`, `item_id`, `item_quantity`, `claimed`, `position` (a ordem da lista, de 1 em diante, dada pelo `Session`) e `is_ready() -> bool`. `static func from_dict(d) -> FirstStep`, nulo com `id` ou `amount` menor que 1, ou `progress` negativo.
- `GameService.load_first_steps() -> Result` (o `data` é `Array[FirstStep]`) e `GameService.claim_first_step(id) -> Result` (o `data` é `{"step": FirstStep, "coins": int, "pearls": int}`).
- `Session`: `var first_steps: Array[FirstStep]`, `signal first_steps_changed`, `load_first_steps() -> Result`, `claim_first_step(id) -> Result` (troca o passo na lista, põe as moedas e as Pérolas no `player` e emite os dois sinais), `first_step_ready() -> bool` e `next_first_step() -> FirstStep` (o primeiro pronto, ou o primeiro que falta, ou nulo). O `_forget_quests` também esquece a lista.
- `HubFirstStepsCard extends TapPanel`, com as medidas do `HubQuestCard` (300 × 92), o número na linha do nome e a barra de ponta a ponta. `set_step(step: FirstStep)`.
- `FirstStepCard extends PanelContainer`, `static func make(step: FirstStep, count: int) -> FirstStepCard`, sinal `claim_pressed`, `set_busy(busy: bool)` e `show_error(text: String)`. As medidas e as cores são as do `QuestCard`; o aro é `HUD_GOLD` no pronto e `HUD_STAR_OFF` no pego.
- `quest_screen.gd`: o `setup` aceita `{"tab": "first_steps"}`; a terceira pílula usa o mesmo `_build_pill` e `_paint_pill`, com o texto das três em 20 px para caberem.

## Tarefas

### Tarefa 1: o modelo e as rotas

- [x] Checagem sem janela: o `FirstStep.from_dict` com um passo completo, um pego, um pronto e os estranhos (meta 0, progresso negativo, sem `id`). Ver falhar, escrever o modelo e o `ApiGameService`, ver passar.

### Tarefa 2: o `Session`

- [x] Checagem sem janela, com um serviço falso: a leitura enche a lista e emite o sinal; o `next_first_step` escolhe o pronto antes do que falta e devolve nulo com todos pegos; o pegar troca o passo, põe os saldos no jogador e emite os sinais; o pegar recusado não muda nada; o `add_story_marks` com `tutorial_concluido` relê a lista. Ver falhar, escrever, ver passar.

### Tarefa 3: o cartão da Home

- [x] Checagem sem janela: o cartão mostra o passo da vez, o "Pronto!" no pronto, some na chegada, sem lista e com todos pegos; o pergaminho tem o "!" com um passo pronto; tocar abre as Missões com `{"tab": "first_steps"}`. Ver falhar, escrever, ver passar.

### Tarefa 4: a pílula na tela de Missões

- [x] Checagem sem janela: a pílula aparece só com a lista; abrir com o `tab` mostra a pílula; a ordem pronto, falta, pego; o "Pegar" chama uma vez só com dois toques; o erro aparece no cartão e religa o botão; a lista se redesenha com o sinal. Ver falhar, escrever, ver passar.
- [x] Renderizar a Home e a tela de Missões com janela e comparar com `mockups/first-steps.png`.

### Tarefa 5: conferir tudo e commitar

- [x] O boot do cliente com `-d` sem aviso novo; apagar `client/zz_tmp_check/`.
- [x] A seção "Como ficou", o status no README, o parágrafo no `.specs/history.md` e os Primeiros passos na seção "Hub" do `client/SYSTEMS.md`.
- [x] Commit: `feat: os Primeiros passos na Home e na tela de Missões (hub-tour 04)`.

## Critérios de aceite

- [x] O cartão e a pílula ficam como a prévia aprovada.
- [x] Pegar um presente atualiza o saldo na Home sem reabrir o jogo.
- [ ] **Pelo dono, no jogo:** uma conta com o `tutorial_concluido` vê os 5 passos, cumpre um e pega o presente.

## Verificação

- **Cliente, sem janela:** o modelo, o `Session`, o cartão e a tela, com um serviço falso; o boot com `-d`.
- **Com janela:** a captura comparada com a prévia.

## Como ficou

- **O modelo e as rotas:** o `FirstStep` (`client/domain/models/first_step.gd`) e o `GameService.load_first_steps` e `claim_first_step`, como no desenho. O item nulo vira 0, e a `position` é dada pelo `FirstStep.list_from`, não pelo `Session`.
- **O `Session`:** o `first_steps`, o `first_steps_changed`, o `load_first_steps`, o `claim_first_step`, o `first_step_ready` e o `next_first_step`. O segundo toque com o primeiro no ar falha com "Aguarde um instante." sem chamar o servidor. O `load_quests` relê a lista no fim sem esperar por ela, e o `add_story_marks` com o `TutorialFlow.MARK` espera a releitura, para o cartão existir no passo 8 do tour.
- **O cartão da Home:** o `HubFirstStepsCard` herda do `HubQuestCard`, que passou a guardar o nome, o ícone e o fundo em variáveis (`_label`, `_icon` e `_style`) para a filha trocar. O `_init` da filha chama o `super()`: o Godot não chama o da mãe sozinho. A Home repinta o cartão no `first_steps_changed` e recalcula a coluna da esquerda a cada repintura, para ela encolher quando um cartão some.
- **A tela de Missões:** ganhou o `class_name QuestScreen`, com as abas `ACTIVE_TAB`, `DONE_TAB` e `FIRST_STEPS_TAB`. A aba pedida fica guardada, e o `shown_tab()` mostra a de andamento enquanto a lista não chega. Sem isso, a tela aberta pela Home perdia a aba, porque o `load_quests` do `_ready` relê a lista. As pílulas do presente saíram do `QuestStyle.rewards` para o `QuestStyle.gifts`, que também mostra as Pérolas, e o disco usa o tipo `QuestStyle.FIRST_STEP` (o `gift.png`).
- **Conferido:** quatro cenas sem janela, cada uma vista falhando antes do código: o modelo, o `Session` com um serviço falso, a Home e a tela de Missões. A captura com janela bate com a prévia, e o boot com `-d` não tem aviso novo.
