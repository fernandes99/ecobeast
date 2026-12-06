# 01. O joystick em Explorar

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [explore-hud/02](../explore-hud/02-hud-layout.md), [wild-battle/15](../wild-battle/15-free-walk.md), [hub-start](../hub-start/) (as Configurações)

## Contexto

O dono quer andar pelo joystick, no canto de baixo à direita, com o toque como opção. O desenho e as decisões estão no [README](README.md). Esta fase põe o joystick em Explorar e a preferência; o botão de ação vem na [02](02-action-button.md). Até ela, no modo joystick, tocar num NPC ou numa peça com fala, sala ou ação continua levando o Domador até lá, como hoje, para não sumir a conversa no meio do caminho; tocar no chão já não anda.

## Escopo

- `client/ui/components/` (`walk_joystick.gd`, o componente novo; o Godot 4.7 já tem uma classe nativa `VirtualJoystick`, então o nome é outro).
- `client/core/settings/view_settings.gd` (a preferência).
- `client/screens/settings/` (a seção Movimento).
- `client/screens/exploration/` (`exploration_screen.tscn` e `.gd`: a parte de baixo e o andar).
- `client/ui/components/pinch_zoom.gd` (ignorar o dedo do joystick).

## Fora do escopo

- O botão de ação ([02](02-action-button.md)) e a sala ([03](03-interior-joystick.md)).
- A ilha da Home, a luta e os passos da história que andam o Domador.

## Requisitos

**A preferência**

- **RF-01:** o `ViewSettings` guarda o modo de andar em `user://view.json`, na chave `movement`, com `"joystick"` ou `"touch"`; sem a chave, ou com outro valor, vale `"joystick"`.
- **RF-02:** as Configurações ganham a seção Movimento, acima dos volumes: o título "Movimento" e dois botões lado a lado, "Joystick" e "Toque", com o escolhido marcado. Tocar no outro grava na hora.
- **RF-03:** Explorar lê o modo ao abrir e ao voltar a ficar visível (`_on_visibility_changed`), então a troca vale na próxima vez que a tela aparece.

**A parte de baixo de Explorar**

- **RF-04:** a `BottomBar` vira duas colunas. À esquerda, a equipe (`PartyStrip`) e, embaixo dela, o Procurar (128 px) e a Mochila (72 px) lado a lado, alinhados embaixo. À direita, o joystick. O estilo dos botões não muda (`explore-hud/02` RF-06).
- **RF-05:** no modo Toque, a disposição é a mesma, sem o joystick (o lugar dele fica vazio e não pega o toque).
- **RF-06:** o joystick some junto com os controles de baixo: com a caixa de fala aberta e numa cena da história. Sem equipe, ele fica (o Domador ainda anda até o inicial). Com os controles desligados (`_set_controls_enabled(false)`), ele não move o Domador.

**O joystick (`WalkJoystick`)**

- **RF-07:** uma base redonda de 176 px, escura e meio transparente (o painel das `ExplorePlates`), com a borda clara, e a bolinha de 72 px na cor da superfície (`UiPalette.SURFACE_RAISED`), no centro quando solta.
- **RF-08:** o dedo que começa dentro da base prende o joystick até sair da tela; a bolinha segue o dedo sem passar da borda da base. Soltar volta a bolinha ao centro.
- **RF-09:** o joystick entrega um vetor de comprimento 0 a 1: 0 numa folga no meio (15% do raio), crescendo até 1 na borda. A direção é a do dedo na tela.
- **RF-10:** funciona com o toque e com o mouse (o botão esquerdo apertado dentro da base), sem depender da emulação de toque do projeto.
- **RF-11:** o dedo do joystick não conta para a pinça (`PinchZoom`), e um segundo dedo no mapa com o joystick preso não faz zoom sozinho. O toque que começa no joystick nunca vira toque no mapa.

**O andar**

- **RF-12:** com o vetor maior que 0, a cada quadro o Domador anda na direção dele, a `WalkRoute.WALK_SPEED` vezes o comprimento, com a altura esticada como hoje (`WalkRoute.Y_STRETCH`): para cima e para baixo na tela ele anda no mesmo ritmo que para os lados.
- **RF-13:** o passo só acontece se o trecho for livre (`ExplorationMap.is_clear` e o ponto dentro do mapa, a regra do `WalkRoute.is_clear`). Se não for, o Domador tenta só a parte de lado do passo e, depois, só a de cima e baixo; se nenhuma passar, fica parado, virado para a direção do joystick.
- **RF-14:** a ponte, a água, os paredões, as paredes e as linhas das peças bloqueiam como no toque, porque a regra é a mesma; em cima do piso de uma ponte, o Domador anda nela e usa a altura dela.
- **RF-15:** andando, o Domador toca o Correndo e vira para a direção do movimento; parado, o Parado. A câmera e o minimapa seguem como na caminhada, e a altura sobe e desce suave (`_place_player`).
- **RF-16:** ao trocar de hexágono, acontece tudo o que acontece hoje no `_walk`: a música da área, a contagem do bioma, a névoa, o lugar de missão, o item no chão, os Ecobeasts perto, quem segue o Domador, a cena da área e o Domador NPC. A cena da área e o Domador NPC param o joystick, que só volta a mover depois de o dedo sair e tocar de novo.
- **RF-17:** ao entrar num hexágono de ação vindo de fora dela, a tela da ação abre, como no fim de uma caminhada hoje (`_enter_action`).
- **RF-18:** no modo joystick, não aparecem os pontos da rota nem o anel de destino.
- **RF-19:** no modo joystick, tocar no chão do mapa não faz nada. Tocar num NPC ou numa peça com fala, sala ou ação continua como hoje até a [02](02-action-button.md).
- **RF-20:** o mapa grande, a lista de missões, a placa da Arena e a caixa de fala param o Domador e não deixam o joystick mover enquanto estão abertos. Quando a tela some (a luta, a Mochila, a tela de uma ação, a sala), o joystick solta, e, na volta, o Domador fica parado até um toque novo nele.

**O teclado**

- **RF-21:** no modo joystick, as setas e o WASD dão o vetor (com duas teclas, a diagonal, de comprimento 1). Com o joystick e o teclado juntos, vale o joystick.

**O toque**

- **RF-22:** no modo Toque, o andar, o toque nos NPCs e nas peças, os pontos da rota e tudo o mais ficam como hoje.

## Critérios de aceite

- [ ] Sem `movement` no `user://view.json`, Explorar abre com o joystick no canto de baixo à direita.
- [ ] A equipe fica no canto de baixo à esquerda, e embaixo dela o Procurar e a Mochila, lado a lado.
- [ ] Arrastar a bolinha para a direita anda o Domador para a direita, e para cima anda para cima, no mesmo ritmo.
- [ ] Arrastar só um pouco anda devagar; até a borda anda na velocidade do toque de hoje.
- [ ] Contra uma cerca inclinada, o Domador desliza ao longo dela; de frente para a água, fica parado na margem, virado para ela.
- [ ] Ele atravessa uma ponte pelo joystick, na altura dela, e não sobe um paredão de 3 níveis.
- [ ] A névoa abre, a música troca de área, os itens do chão são pegos e um Domador NPC trava o mapa ao passar pelo lado dele, como no toque.
- [ ] Tocar no chão no modo joystick não anda; a pinça com dois dedos continua mudando o zoom.
- [ ] As setas e o WASD andam o Domador no computador.
- [ ] Nas Configurações, escolher "Toque" e voltar a Explorar tira o joystick, e o toque anda como antes, com os pontos da rota.
- [ ] Na caixa de fala e numa cena, o joystick some.

## Desenho técnico

**`WalkJoystick`** (`ui/components/walk_joystick.gd`, `class_name WalkJoystick`, porque `VirtualJoystick` é uma classe nativa do Godot 4.7, um `Control` de 176×176 desenhado no `_draw`): guarda o índice do dedo preso (`-1` solto, um valor próprio para o mouse), trata `InputEventScreenTouch`, `InputEventScreenDrag` e `InputEventMouseButton` / `InputEventMouseMotion` no `_gui_input` e o fim do dedo também no `_input` (o dedo pode sair da base), e expõe `vector() -> Vector2`, `is_held() -> bool`, `touch_index() -> int` e `release()` (solta e só volta a pegar num toque novo, para o RF-16). O estilo da base copia o `ExplorePlates.panel_style()`.

**`PinchZoom`**: um `ignore_index` (ou um `Callable` que diz se o índice é do joystick), para o `feed` não guardar esse dedo. A tela passa o índice do joystick.

**`ViewSettings`**: `movement() -> StringName` (`&"joystick"` ou `&"touch"`) e `set_movement(mode)`, como `explore_zoom`.

**Configurações**: a seção Movimento montada por código como os volumes, com os dois botões no estilo `OutlineButton` / o marcado no `CurrentTabButton` ou parecido.

**`ExplorationScreen`**:

- Tirar do `_walk` o que acontece ao trocar de hexágono para uma função só, por exemplo `_step_into(origin, coord) -> MapTamer` (devolve o Domador NPC achado, ou guarda a cena da área em `_area_scene`), chamada pelo `_walk` e pelo andar do joystick, sem mudar o que o toque faz.
- No `_process`, com o modo joystick, sem `_walking`, sem cena, conversa, painel aberto nem controles desligados: ler o vetor (joystick ou teclado), calcular o passo em pixels da arte (`direção.x`, `direção.y / Y_STRETCH`, normalizado pela medida esticada, vezes `WALK_SPEED * força * delta`), tentar o passo inteiro e depois cada eixo pelo `WalkRoute.is_clear`, mover `_player_point`, chamar `_step_into` quando o hexágono do ponto mudar (o mesmo teste do `_walk`) e o `_place_player(delta)`. Parando, `_marker.play_idle()`.
- Ao entrar num hexágono, `_enter_action(origem, novo)` logo depois do `_step_into`, se nada parou o andar.
- O `_on_map_input`, no modo joystick, só chama `_tap` quando o toque acerta um NPC (`_npc_hit`) ou uma peça (`_prop_hit`); a [02](02-action-button.md) tira isso.
- A `BottomBar` no `.tscn`: `LeftColumn` (`VBoxContainer`) com a `Party` e uma `HBoxContainer` com o `EncounterButton` e o `BagButton`, e o `WalkJoystick` (`%Joystick`) à direita, alinhado embaixo.

Rodar `godot --headless --path client --editor --quit` depois de criar o `class_name`. Atualizar o `client/CLAUDE.md` (a Interface de Explorar e as Configurações) e o `CLAUDE.md` da raiz.
