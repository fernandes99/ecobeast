# joystick-movement

O Domador passa a andar por um joystick na tela, no canto de baixo à direita de Explorar e da sala de um prédio, com um botão de ação ao lado para falar com os NPCs e entrar nos prédios. O andar por toque de hoje continua existindo, como opção nas Configurações; o padrão é o joystick.

## Contexto

Em 2026-12-01, o dono pediu: "Hoje se movimentamos por toque/clique na tela, eu quero que a movimentação seja por joystick, mas ainda vamos ter a movimentação por toque, vamos poder modificar a preferência nas configurações, porém a configuração principal será por joystick." Perguntado o que incomoda no toque, ele respondeu: "está ruim principalmente andar de lado na tela vertical. E também é ruim quando eu toco em algo bloqueado." E sobre o lugar: "Fica no canto inferior direito, modifique as opções que existem lá para outro lugar."

O que existe hoje:

- **Explorar** (`screens/exploration/exploration_screen.gd`): o toque no mapa vira um caminho de hexágonos (`ExplorationMap.path_to_any`) esticado em retas (`WalkRoute.points`), andado quadro a quadro no `_walk`, na velocidade `WalkRoute.WALK_SPEED` (130 px da arte por segundo, medidos com a altura esticada por `WalkRoute.Y_STRETCH`). Cada troca de hexágono no `_walk` faz a música, a contagem do bioma, a névoa, o lugar de missão, o item no chão, os Ecobeasts perto, quem segue o Domador, o Domador NPC e a cena da área; no fim da caminhada vem a ação do hexágono (`_enter_action`), a peça tocada (`_open_prop`) ou o NPC tocado (`_talk`). Tocar num lugar bloqueado leva até a margem ou até um vizinho, ou mostra "sem caminho".
- **A sala de um prédio** (`screens/interior/interior_screen.gd`): o toque anda pelo `InteriorRoute` (quadrados de 16 px), sai pela porta e fala com os NPCs e os objetos com ação.
- **A ilha da Home** (`screens/hub/hub_island.gd`): o Domador anda por toque, só de enfeite.
- **O servidor não confere o andar.** Ele recebe o hexágono só ao começar uma luta, ao chegar num lugar de missão e na contagem dos hexágonos (`POST /v1/me/counters/ping`, com o teto de um hexágono por `MIN_STEP_MS`). O joystick fica todo no jogo.
- **O canto de baixo à direita de Explorar** tem a Mochila (72 px) em cima do Procurar (128 px) (`explore-hud/02` RF-06); a equipe fica no canto de baixo à esquerda.
- **As Configurações** (`screens/settings/`) têm os volumes, o Sair da conta e o Apagar progresso. As preferências de vista ficam em `user://view.json` pelo `ViewSettings`.

## Objetivos

1. Andar para qualquer lado com o mesmo conforto, também de lado na tela em pé.
2. Ao bater num bloqueio, o Domador para ou desliza rente a ele, sem desvio que o jogador não pediu.
3. Falar com os NPCs e entrar nos prédios por um botão de ação que só aparece com algo ao alcance.
4. O toque de hoje continua igual, para quem escolher nas Configurações.

## Abordagens

| Abordagem | Como funciona | Por que não (ou sim) |
| --- | --- | --- |
| **A. O Domador andando direto a cada quadro** | O joystick dá a direção e a força; a cada quadro o Domador avança, o `ExplorationMap.is_clear` diz se pode, e, se bater, tenta só a parte de lado ou só a de cima e baixo, para deslizar. O que acontece ao trocar de hexágono sai do `_walk` para uma função só, usada pelos dois modos | **Escolhida pelo dono.** O andar responde na hora, sem busca de caminho, e o toque reaproveita as mesmas regras |
| B. O joystick criando rotas curtas | A cada momento, uma rota até um ponto um pouco à frente, pelo `_walk` de hoje | Menos código, mas o andar sai aos trancos e a busca faz desvios, o problema que o dono quer tirar |
| C. A física do Godot | Um `CharacterBody2D` e colisões montadas das paredes, da água e dos paredões | Os bloqueios do mapa são todos feitos à mão; seria refazer a colisão inteira |

## O desenho

```
┌───────────────────────────────┐
│ (←) [bioma · hora]     (mapa) │
│ [missões]                     │
│                               │
│            (o mapa)           │
│                               │
│                       (Falar) │  ← botão de ação, só com algo ao alcance
│ ◯◯◯◯◯◯  (equipe)              │
│ (Procurar) (🎒)          ( ⊕ ) │  ← joystick
└───────────────────────────────┘
```

- **Canto de baixo à direita:** o joystick, uma base redonda fixa com a bolinha que segue o dedo. Quanto mais longe do centro, mais rápido o Domador anda, até a velocidade de hoje.
- **Acima e à esquerda do joystick:** o botão de ação, redondo, com o texto do que está ao alcance: "Falar" (NPC), "Entrar" (peça com sala ou com ação, como o prédio do Refúgio ou da Arena), "Ver" (peça só com fala) e, na sala, "Usar" (objeto com ação, como a máquina de cura). Com duas coisas ao alcance, vale a mais perto.
- **Canto de baixo à esquerda:** a equipe sobe uma linha, e embaixo dela ficam o Procurar e a Mochila, lado a lado.
- **No modo joystick, tocar no mapa não anda nem fala.** A pinça e a roda continuam mudando o zoom, e tocar no minimapa, na equipe e nos botões continua igual.
- **Pisar continua disparando sozinho:** o hexágono de uma ação, o lugar de uma missão, o item no chão, a área de uma cena e o lado de um Domador NPC, como hoje.
- **Configurações:** a seção Movimento, com "Joystick" e "Toque". No modo Toque, tudo anda como hoje, e o joystick e o botão de ação somem.
- **Teclado:** no computador, as setas e o WASD movem o Domador como o joystick, e o Espaço, o Enter ou o E apertam o botão de ação.

## Decisões

| Decisão | Motivo |
| --- | --- |
| O joystick é o padrão, e o toque fica como opção nas Configurações | Do dono |
| O joystick fica no canto de baixo à direita, e o que estava lá muda de lugar | Do dono |
| Falar e entrar pelo botão de ação, não pelo toque | Do dono, entre "tocar e encostar" e o "botão de ação" |
| O andar direto a cada quadro (abordagem A) | Do dono |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O joystick vale em Explorar e na sala; a ilha da Home continua por toque | A ilha da Home é enfeite, e o canto de baixo dela tem o Explorar e a barra de abas |
| A base do joystick é fixa no canto, não aparece onde o dedo toca | O dono pediu o canto; uma base fixa é sempre achada no mesmo lugar |
| A velocidade cresce com a distância da bolinha ao centro, com uma folga no meio | Dá para andar devagar perto de um NPC ou de uma porta |
| Ao bater num bloqueio, o Domador desliza pela parte do movimento que passa | Parar seco em toda parede inclinada é pior que hoje |
| No modo joystick, tocar no mapa não faz nada | O toque no bloqueado é uma das queixas, e a fala e a entrada têm o botão |
| Pisar num hexágono de ação continua abrindo a tela dele | É uma área pintada no chão, não uma peça; continua como "pisar" |
| No modo Toque, a disposição nova de baixo vale também, sem o joystick | Uma disposição só; a equipe, o Procurar e a Mochila no mesmo lugar nos dois modos |
| A preferência fica no aparelho (`ViewSettings`, `user://view.json`) | É como o zoom e o quadro de missões; não é regra de jogo |
| O teclado só vale no modo joystick | No modo Toque, tudo continua como hoje |

## Fora do escopo

- A ilha da Home (`HubIsland`), a luta e os passos da história que andam o Domador: continuam como hoje.
- Mudar a velocidade do Domador, as regras de bloqueio ou o que o servidor confere.
- Controle físico (gamepad) e escolher o lado do joystick (canhoto).
- Mudar o tamanho do joystick nas Configurações.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-explore-joystick](01-explore-joystick.md) | Jogo: o `WalkJoystick`, a preferência e a seção Movimento das Configurações, a parte de baixo de Explorar reorganizada e o Domador andando pelo joystick e pelo teclado | concluída (aprovada pelo dono em 2026-12-05) |
| 2 | [02-action-button](02-action-button.md) | Jogo: o botão de ação em Explorar (Falar, Entrar e Ver) e o toque no mapa desligado no modo joystick | concluída (aprovada pelo dono em 2026-12-05) |
| 3 | [03-interior-joystick](03-interior-joystick.md) | Jogo: o joystick e o botão de ação (Falar e Usar) na sala de um prédio | concluída (aprovada pelo dono em 2026-12-05) |
