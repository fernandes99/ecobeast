# 01. O joystick flutuante

- **Status:** feita (falta o dono conferir no celular)
- **Depende de:** [joystick-movement](../joystick-movement/) (o `WalkJoystick`, o andar a cada quadro e o botão de ação)

## Contexto

O dono quer o andar "mais livre": o joystick nasce onde o primeiro toque cai, numa região da tela, e não num lugar fixo. O desenho e as decisões estão no [README](README.md). Esta fase muda só o joystick (o lugar e o visual); o resto da interface vem nas fases seguintes.

## Escopo

- `client/ui/components/walk_joystick.gd` (o componente).
- `client/screens/exploration/` (`exploration_screen.tscn` e `.gd`: onde o joystick mora e a pinça).
- `client/screens/interior/interior_screen.gd` (a sala usa o mesmo componente).
- `client/ui/components/pinch_zoom.gd` (o segundo dedo).

## Fora do escopo

- O botão de ação (continua acima e à esquerda do lugar de descanso do joystick até a [03](03-bottom-hud.md)).
- O andar (velocidade, bloqueio, deslize): continua o da `joystick-movement/01`.
- O modo Toque das Configurações, que continua igual.

## Requisitos

**A região**

- **RF-01:** o `WalkJoystick` deixa de ser um quadrado fixo de 176 px e passa a cobrir a região onde pode nascer: em Explorar e na sala, da linha de 45% da altura do `SafeArea` até o pé dele, na largura toda. Os botões e cartões por cima (a equipe, a Mochila, o botão de ação, a caixa de fala) pegam o toque antes; o resto da região é do joystick.
- **RF-02:** um toque (ou o botão esquerdo do mouse) que começa na região prende o joystick a esse dedo, com o centro da base no ponto do toque, empurrado para dentro o suficiente para a base inteira caber na região.
- **RF-03:** solto, o joystick fica desenhado no lugar de descanso (no meio da largura, com o centro 280 px acima do pé da região), com 40% de opacidade; a bolinha no centro.

**O movimento**

- **RF-04:** preso, a base aparece no ponto do toque com opacidade cheia, crescendo de 85% a 100% do tamanho em 0,1 s. Ao soltar, ela volta ao lugar de descanso, apagando até 40%, em 0,15 s.
- **RF-05:** a bolinha segue o dedo até a borda da base; se o dedo passa da borda, o centro da base vai atrás dele, ficando sempre a um raio de distância (e dentro da região).
- **RF-06:** o `vector()` continua de 0 a 1, com a folga do meio de 15%, medido do centro atual da base.

**A pinça**

- **RF-07:** um segundo dedo que toca a tela em até 0,25 s depois do primeiro, com o joystick preso a ele, solta o joystick (`release()`) e os dois dedos viram a pinça do zoom. Depois desses 0,25 s, o segundo dedo não faz zoom enquanto o joystick estiver preso.
- **RF-08:** um toque que começa fora da região (no topo do mapa) nunca prende o joystick; dois dedos lá em cima continuam sendo pinça.

**O visual**

- **RF-09:** a base é um círculo de 172 px de diâmetro: o miolo `UiPalette.HUD_NAVY_DEEP` a 45%, o aro `HUD_BLUE_DISC` de 5 px e um filete `HUD_ICE` a 18% por dentro. A bolinha tem 72 px: o miolo `HUD_ICE`, o aro `HUD_BLUE` de 4 px, a sombra `HUD_NAVY_DEEP` a 50% 4 px abaixo e o brilho branco a 60% no canto de cima à esquerda (a prévia aprovada).
- **RF-10:** o joystick some (como hoje) com a caixa de fala aberta e numa cena; no modo Toque, nem a região nem o desenho existem.

**A sala**

- **RF-11:** na sala de um prédio, vale o mesmo: a região da linha de 45% até o pé, o lugar de descanso no meio, e o botão de ação no canto de baixo à direita, acima de onde ficava o joystick.

## Critérios de aceite

- [ ] Solto, o joystick aparece apagado no meio de baixo da tela.
- [ ] Tocar em qualquer ponto da parte de baixo do mapa, inclusive perto dos cantos, faz a base nascer ali e o Domador andar para onde o dedo arrasta.
- [ ] Arrastar o dedo para longe faz a base seguir, sem travar o andar.
- [ ] Soltar faz a base voltar, apagada, ao lugar de descanso.
- [ ] Tocar no topo do mapa não faz nascer o joystick.
- [ ] Pinça com dois dedos quase juntos na parte de baixo muda o zoom; com um dedo andando há mais tempo, o segundo não muda o zoom.
- [ ] Os botões de baixo (a equipe, a Mochila, o botão de ação) continuam funcionando, sem virar joystick.
- [ ] Na sala de um prédio, o joystick nasce do mesmo jeito.
- [ ] O teclado (as setas e o WASD) continua andando.

## Desenho técnico

- **`WalkJoystick`:** vira um `Control` que preenche a região (âncoras de baixo no `SafeArea`, do 45% ao pé), desenhado no `_draw` no centro atual (`_center`) ou no de descanso (`_rest`). Guarda o `_center` ao prender (`_grab`), empurrado para caber (`clamp` pela metade da base), e o move no `_move_to` quando o dedo passa do raio. A animação de aparecer e voltar é um `Tween` em duas propriedades próprias (`_show_scale`, `_alpha`) com `queue_redraw()`. O `covers(point)` passa a dizer se o ponto está na região e não em outro controle (o `get_global_rect` da região basta, porque os botões por cima recebem o toque antes no `_gui_input`). `SIDE` deixa de ser o tamanho do controle e vira o da base.
- **A pinça:** o `PinchZoom.excluded` passa a ser chamado só para o primeiro dedo; o `WalkJoystick` guarda a hora do toque (`Time.get_ticks_msec()`) e expõe `just_grabbed() -> bool` (menos de 250 ms). A tela, ao ver o segundo dedo pelo `_input` com `just_grabbed()`, chama `_joystick.release()` e entrega os dois dedos ao `_pinch` (ou o `PinchZoom` ganha um `adopt(index, position)` para o dedo que era do joystick).
- **Explorar:** o `%Joystick` sai da `RightColumn` da `BottomBar` e vira filho do `SafeArea`, atrás da `Column` (a `BottomBar` continua por cima pegando os toques dos botões). A `RightColumn` fica só com o `ActionSlot` até a [03](03-bottom-hud.md).
- **A sala:** o `_build_controls` põe o `_joystick` direto no pai dos controles, preenchendo a região, e o `ActionSlot` sozinho no canto.
- Atualizar "Interface de Explorar" e "Interiores" no `client/SYSTEMS.md`.
