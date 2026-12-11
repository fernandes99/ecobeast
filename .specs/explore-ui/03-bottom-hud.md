# 03. A parte de baixo e o Enfrentar

- **Status:** feita (conferida pelo dono no celular)
- **Depende de:** [01](01-floating-joystick.md), [02](02-top-hud.md), [joystick-movement/02](../joystick-movement/02-action-button.md) (o botão de ação)

## Contexto

Embaixo, o dono quer só o líder da equipe com o "+N" (como na opção B), e o Procurar troca por uma ação que só aparece com um Ecobeast no hexágono: o cartão Enfrentar, discreto, com as espadas soltas, e um balão pequeno de "?" sobre o Domador ([README](README.md), `preview.png`).

## Escopo

- `client/screens/exploration/` (`exploration_screen.tscn` e `.gd`, `party_strip.gd`).
- `client/ui/components/walk_joystick.gd` (o botão de ação e as teclas).
- `client/screens/interior/interior_screen.gd` (o botão de ação da sala usa o mesmo visual).

## Fora do escopo

- A luta em si (`_open_battle`, `BattleIntro`), os Ecobeasts hostis que perseguem (`HostileWatch`) e o Domador NPC.
- O que o botão de ação faz (`_talk`, `_open_prop`): só o visual muda.

## Requisitos

**A equipe**

- **RF-01:** a `PartyStrip` vira o líder: o `CreatureFace` do primeiro da equipe com 88 px, no canto de baixo à esquerda, com a pílula "Nv.N" (`HUD_NAVY_DEEP` a 92%, borda `HUD_BLUE_DISC` de 2 px, Figtree Extra Bold 16, `HUD_ICE`) presa embaixo do rosto. Com mais de um Ecobeast, um disco de 40 px em `HUD_BLUE_BRIGHT`, com o contorno `HUD_NAVY_DEEP`, no canto de cima à direita do rosto, mostra "+N" (os outros da equipe) em Figtree Black 17, branco.
- **RF-02:** o anel de HP do `CreatureFace` continua sendo o do líder. Tocar no líder abre a tela Ecobeasts, como hoje. Sem equipe, ele some, como a fileira hoje.
- **RF-03:** quando o líder perde HP numa luta e a tela volta, o anel desce com a animação que o `CreatureFace` já tem.

**A Mochila**

- **RF-04:** a Mochila é um disco de 84 px no canto de baixo à direita, como os botões redondos da Home (`HubActionButton`), com o ícone pintado `assets/ui/hud_icons/tab_bag.png` de 56 px. Apertada, encolhe a 94%.

**O botão de ação**

- **RF-05:** o botão de ação (Falar, Entrar, Ver e, na sala, Usar) vira um disco de 112 px em `HUD_BLUE_BRIGHT` com o contorno de 4 px em `HUD_NAVY_DEEP` e o texto em Figtree Black 28, branco, com o contorno `HUD_NAVY_DEEP` de 6, acima da Mochila, alinhado à direita. Ao aparecer, cresce de 60% a 100% com um leve passar do ponto (`TRANS_BACK`) em 0,18 s; ao sumir, encolhe a 60% apagando em 0,12 s. Trocar de texto não anima.

**O Enfrentar**

- **RF-06:** o botão Procurar e o aviso "Nada por aqui." saem.
- **RF-07:** o Ecobeast enfrentável é o do hexágono do Domador ou, sem ele, o de um hexágono de água vizinho mais perto do pé (a regra do `_search` de hoje). Ele é refeito ao trocar de hexágono, quando os Ecobeasts do mapa mudam (`_refresh_wild_sprites`) e na volta de outra tela.
- **RF-08:** com um Ecobeast enfrentável, controles ligados, sem andar por toque, sem caixa de fala, cena, mapa grande ou placa da Arena abertos, aparece o cartão Enfrentar no meio de baixo, entre o líder e a Mochila: 400 × 92 px (encolhendo para caber na tela estreita), o miolo `HUD_NAVY_DEEP` a 72%, cantos de 20 px, sem borda; o rosto do Ecobeast (`CreatureFace.set_species`, 72 px) à esquerda; "<Nome> selvagem" em Figtree Extra Bold 17, `HUD_DIM`; "Enfrentar" embaixo em Figtree Black 28, `HUD_ICE`; e as espadas em pixel art (`assets/ui/hud_icons/swords_pixel.png`, as da Batalha da Home, 52 px; eram as pintadas `swords.png` até a fase [05](05-unknown-challenger.md)) soltas na direita, sem fundo.
- **RF-09:** ao mesmo tempo, sobre a cabeça do Domador, aparece o balão: 44 × 42 px, `HUD_NAVY_DEEP` a 85%, cantos de 14 px, sem borda, com o bico de 16 px apontando para ele e o "?" branco em Figtree Black 30. Ele fica na camada da interface, com o mesmo tamanho em qualquer zoom, preso ao ponto da cabeça do Domador a cada quadro (seguindo a câmera e a altura).
- **RF-10:** tocar no cartão (inteiro) ou no balão abre a luta com esse Ecobeast (`_open_battle({"coord": ...}, &"wild")`), com as mesmas travas do `_search` de hoje (sem andar, sem Domador NPC desafiando, com equipe).
- **RF-11:** o cartão entra subindo 24 px de baixo com o aparecer em 0,2 s e sai descendo e apagando em 0,15 s. O balão entra crescendo de 0 a 100% com o `TRANS_BACK` em 0,2 s e, parado na tela, sobe e desce 3 px num ciclo de 1,2 s; ao sumir, encolhe apagando em 0,12 s. Andar de um hexágono com Ecobeast para outro com Ecobeast troca o rosto e o nome sem sair e entrar de novo.
- **RF-12:** no teclado, o F abre a luta quando o cartão está à vista; o Espaço, o Enter e o E apertam o botão de ação e, sem ele, o Enfrentar.
- **RF-13:** com o cartão e o botão de ação à vista ao mesmo tempo, os dois funcionam.
- **RF-14:** no modo Toque, o cartão e o balão valem do mesmo jeito (sem o joystick).

**A sala**

- **RF-15:** o botão de ação da sala ganha o visual e a animação do RF-05.

## Critérios de aceite

- [x] Embaixo, à esquerda, só o líder com o nível e o "+N"; tocar abre a tela Ecobeasts.
- [x] A Mochila redonda azul no canto de baixo à direita abre a Mochila.
- [x] Sem Ecobeast no hexágono, não há cartão nem balão, e não existe mais o Procurar.
- [x] Ao pisar num hexágono com um Ecobeast, o cartão sobe com o rosto e o nome dele, e o balão "?" aparece sobre o Domador, balançando de leve.
- [x] Tocar no cartão ou no balão abre a luta com esse Ecobeast; na volta, o cartão some (o Ecobeast saiu do mapa).
- [x] Parado na margem, com um Ecobeast na água ao lado, o cartão aparece e a luta é com ele.
- [x] Perto de um NPC num hexágono com Ecobeast, o "Falar" e o cartão aparecem juntos, e cada um faz a sua ação.
- [x] O botão de ação aparece e some com a animação, em Explorar e na sala.
- [x] O F e o Espaço funcionam no computador.

## Desenho técnico

- **`PartyStrip`** vira o líder (o nome pode continuar, ou virar `PartyLeader`): um `TapPanel` com o `CreatureFace`, a pílula e o disco do "+N" (`HudShape.disc`), por código.
- **A `BottomBar`:** um `Control` de altura fixa no pé do `SafeArea`, com o líder ancorado à esquerda, a Mochila à direita, o `ActionSlot` acima da Mochila e o cartão no meio, ancorado embaixo. A `LeftColumn`, o `Actions` e o `EncounterButton` saem do `.tscn`; o `_style_hud`, o `_round_button`, o `SEARCH_*`, o `SMALL_LIP` e o `NOTHING_HERE_TEXT` saem do script.
- **O alvo:** `_wild_target() -> Vector2i` (com `NO_TARGET`), que faz a conta do `_search` sem lutar; o `_search` vira `_challenge()` e só lê o alvo. O `_refresh_challenge()` liga o cartão e o balão, chamado onde o `_refresh_action` é chamado e no `_refresh_wild_sprites`.
- **O cartão:** `ExploreChallengeCard` (`screens/exploration/`, `TapPanel`) com `set_species(id)`, `appear()` e `vanish()` (os tweens do RF-11).
- **O balão:** `ChallengeBubble` (`screens/exploration/`, um `Control` por cima do `MapArea`, `_draw` do corpo e do bico, o `Label` do "?"), posicionado no `_process` pelo ponto da cabeça do Domador na tela (`_marker.get_global_transform_with_canvas()` menos a altura do sprite), com o balanço por `sin` do tempo.
- **O botão de ação:** o `WalkJoystick.make_action_button()` passa a desenhar o disco azul (dois `HudShape.disc` atrás do texto, `StyleBoxEmpty` no botão) e ganha `pop_in()` e `pop_out()` (tweens do RF-05), chamados no `_set_action_target` quando a visibilidade muda (e na sala, no lugar equivalente).
- Atualizar "Interface de Explorar" e "Interiores" no `client/SYSTEMS.md`.
