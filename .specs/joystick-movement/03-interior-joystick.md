# 03. O joystick na sala

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [02](02-action-button.md), [interiors](../interiors/)

## Contexto

Na sala de um prédio (`screens/interior/`), o Domador anda por toque pelo `InteriorRoute`, fala com os NPCs parados e usa os objetos com ação, como a máquina de cura. Esta fase leva o joystick e o botão de ação das fases [01](01-explore-joystick.md) e [02](02-action-button.md) para lá, com a mesma preferência.

## Escopo

- `client/screens/interior/` (`interior_screen.tscn` e `.gd`).

## Fora do escopo

- A placa "Luta N de 5" da Liga, a Mochila da Liga, a luta na sala com campo e a saída pela porta: continuam como hoje.

## Requisitos

- **RF-01:** no modo joystick, o `WalkJoystick` fica no canto de baixo à direita da sala, e o botão de ação acima e à esquerda dele, como em Explorar. A caixa de fala e o aviso ficam embaixo, e o joystick e o botão somem enquanto a caixa de fala está aberta.
- **RF-02:** o Domador anda pelo joystick e pelo teclado na velocidade de Explorar (`WalkRoute.WALK_SPEED` vezes a força; a sala não é achatada, sem o `Y_STRETCH`), com o passo livre pelo `InteriorRoute.is_clear` e o deslize por eixo de Explorar (RF-13 da [01](01-explore-joystick.md)).
- **RF-03:** pisar na porta vindo de outro quadrado sai da sala, como hoje (`_enter_cell`).
- **RF-04:** está ao alcance um NPC num quadrado vizinho de lado (não na diagonal) ao do Domador, a regra do `_go_to_npc` de hoje, com o texto "Falar", e um objeto com ação (`InteriorObject.action_type_id`) com o Domador num quadrado vizinho de lado a um dos quadrados dele (o objeto pode ocupar vários), com o texto "Usar". Com mais de um, vale o mais perto.
- **RF-05:** apertar o botão vira o Domador para o alvo e faz o que o toque faz ao chegar: a conversa (`_talk`) ou o uso do objeto (`_use_object`).
- **RF-06:** no modo joystick, tocar na sala não faz nada; no modo Toque, tudo fica como hoje, sem o joystick nem o botão.

## Critérios de aceite

- [ ] Na sala do Refúgio, o joystick anda o Domador, que não atravessa os balcões nem as paredes e desliza ao longo deles.
- [ ] Ao lado da máquina de cura, aparece "Usar", e apertar cura a equipe.
- [ ] Ao lado de um NPC, aparece "Falar"; na Arena, a conversa leva à luta como hoje.
- [ ] Andar até a porta sai da sala.
- [ ] No modo Toque, a sala anda por toque como antes.

## Desenho técnico

- Reaproveitar o `WalkJoystick` e o botão da [02](02-action-button.md): as teclas (`steer_vector`, `is_action_key`) e o botão (`make_action_button`) saíram de Explorar para o `WalkJoystick`, usados pelas duas telas. Na sala, os controles são montados por código, numa fileira embaixo da caixa de fala.
- No `_process`, com o modo joystick e sem `_path`, `_leaving` nem conversa: o passo como em Explorar, com o `_route.is_clear`, o `_enter_cell` a cada quadrado novo e o `_place_camera`.
- O alvo: os `_npc_sprites` e os objetos com ação cujos quadrados ficam a 1 de lado do quadrado do Domador.

Atualizar o `client/CLAUDE.md` (os Interiores) e o `CLAUDE.md` da raiz.
