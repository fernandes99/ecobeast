# 02. O botão de ação em Explorar

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01](01-explore-joystick.md)

## Contexto

Com o joystick, o toque no mapa deixa de andar, e o dono escolheu um botão de ação para falar com os NPCs e entrar nos prédios. Depois da [01](01-explore-joystick.md), no modo joystick, o toque num NPC ou numa peça ainda leva o Domador até lá; esta fase troca isso pelo botão.

## Escopo

- `client/screens/exploration/` (`exploration_screen.tscn` e `.gd`).
- Um componente pequeno para o botão, se ajudar (`ui/components/action_button.gd`), reaproveitado na [03](03-interior-joystick.md).

## Fora do escopo

- O que acontece depois de apertar: a conversa (`_talk`, com as missões), a fala da peça, a sala, a placa da Arena e a ação continuam como hoje.
- O Domador NPC sorteado do mapa (`MapTamer`), que continua travando o mapa ao pisar no lado dele.

## Requisitos

- **RF-01:** no modo joystick, um botão redondo de 104 px, no estilo de botão de jogo (`GameButtonStyle`, na cor de `UiPalette.ACTION_COLORS[&"explore"]`), fica acima e à esquerda do joystick, sem cobrir a equipe nem o Procurar. Ele só aparece com algo ao alcance.
- **RF-02:** está ao alcance:
  - um NPC da ilha (`NpcSprite`) num hexágono descoberto a até 1 hexágono do Domador (a regra do `_talk` de hoje), com o texto "Falar";
  - uma peça com sala ou com ação (`MapProp.interior_id` ou `action_type_id`), num hexágono descoberto, com o Domador a até 16 px de uma linha de bloqueio dela (ou a até 16 px do pé, numa sem linhas), com o texto "Entrar";
  - uma peça só com fala (`MapProp.dialogue`), na mesma distância, com o texto "Ver".
- **RF-03:** com mais de uma coisa ao alcance, vale a mais perto do ponto dos pés do Domador (o NPC pelo ponto dele, a peça pelo ponto mais perto das linhas, ou o pé).
- **RF-04:** o alvo é refeito a cada quadro em que o Domador anda e quando um NPC que passeia muda de hexágono; o texto troca sem piscar quando o alvo muda de tipo.
- **RF-05:** apertar o botão vira o Domador para o alvo e faz o mesmo que o toque faz ao chegar: com o NPC, a conversa (`_talk`); com a peça, `_open_prop` (a fala, a placa da Arena, a sala ou a ação).
- **RF-06:** o Espaço, o Enter e o E apertam o botão quando ele está à vista.
- **RF-07:** o botão some com os controles de baixo (a caixa de fala, as cenas, sem equipe na ilha casa) e com o mapa grande, a lista de missões e a placa da Arena abertos; com os controles desligados, fica desligado.
- **RF-08:** no modo joystick, tocar no mapa não faz nada: nem no chão, nem num NPC, nem numa peça. A pinça e a roda continuam.
- **RF-09:** no modo Toque, o botão não aparece, e tocar no NPC e na peça funciona como hoje.

## Critérios de aceite

- [ ] Andando até o lado de um NPC, aparece "Falar"; apertar abre a conversa (com a missão, se houver).
- [ ] Encostando no prédio do Refúgio ou numa peça com sala, aparece "Entrar"; apertar abre a sala ou a tela.
- [ ] Encostando no prédio de uma Arena, "Entrar" abre a placa da porta.
- [ ] Encostando numa peça só com fala, aparece "Ver"; apertar mostra as falas.
- [ ] Longe de tudo, o botão não aparece.
- [ ] Entre um NPC e uma peça, vale o mais perto.
- [ ] Tocar num NPC no modo joystick não faz nada; no modo Toque, anda até ele como antes.
- [ ] No computador, o E aperta o botão.

## Desenho técnico

- `ExplorationScreen._action_target()`: monta a lista dos candidatos do RF-02 (os `_npc_sprites` perto e as peças `is_touchable()` dos hexágonos em volta do Domador, sem varrer o mapa inteiro) e devolve o mais perto, com o tipo (`&"npc"`, `&"enter"`, `&"look"`). A distância da peça usa o `ExplorationMap.nearest_on_lines(prop_world_lines(index), _player_point)` do `_touching_prop`, com `ACTION_REACH := 16.0`.
- Apertar: `_marker.face_toward(...)`, depois `_talk(npc)` ou `_open_prop(index)`.
- O `_on_map_input`, no modo joystick, para de chamar o `_tap` (tira a exceção da [01](01-explore-joystick.md) RF-19).
- O botão é um `Button` (feito pelo `WalkJoystick.make_action_button`, desde a [03](03-interior-joystick.md)) dentro de um `ActionSlot` de 104 px na coluna da direita da `BottomBar`, acima do joystick, com o texto contornado como o Procurar. O `ActionSlot` fica no modo joystick mesmo sem alvo, para o aviso e a fileira de baixo não pularem quando o botão aparece.
- Só as peças tocáveis com o pé a até 200 px do Domador (`ACTION_SEARCH`) entram na conta, para não medir as linhas de todas a cada quadro.

Atualizar o `client/CLAUDE.md` (a Interface de Explorar) e o `CLAUDE.md` da raiz.
