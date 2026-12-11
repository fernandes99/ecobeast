# explore-ui

A tela Explorar ganha a linguagem azul da Home: o topo num cartão só, o cartão de missão da Home e o minimapa de aro azul; embaixo, só o líder da equipe com o "+N", a Mochila redonda e o cartão Enfrentar, que aparece só com um Ecobeast no hexágono, com um balão pequeno de "?" sobre o Domador. Ao entrar num bioma novo, o nome dele aparece grande no meio da tela e some. O joystick passa a nascer onde o dedo toca, a interface ganha animações e a luz do Domador à noite fica maior.

![A tela nova, com um Ecobeast no hexágono](preview.png)

## Contexto

Em 2026-12-09, o dono pediu: "Vamos agora melhorar a interface do explorar no mapa em jogo. Eu quero deixar mais bonita a interface e melhorar geral. Estou aberto a sugestões e mudanças, pesquise referencias [...]. Além disso eu só quero que a movimentação por analogico seja mais livre, eu consiga ter regiões para se mover com base no primeiro toque sabe? Não seja só em um único lugar o movimento."

A escolha foi feita pelas prévias renderizadas no Godot sobre um mapa sorteado real (as opções A, B e C, a mistura e as variantes do Enfrentar). O dono escolheu: "vamos de A, mas ao trocar de bioma vai aparecer também o simbolo da troca [...] deixe o botão de procurar diferente, na verdade ele só vai aparecer quando tiver um ecobeast no hexagono, e também vai ser um outro botão de 'Enfrentar' [...]. Também exiba os ecobeasts da mesma maneira que o B." O Enfrentar verde ficou "muito em destaque"; das variantes, ele quis "o balão no mapa com um ícone de '?' branco e sem essa borda amarela e bem menor [...] e no formato do cartão, coloque exatamente aquele cartão", com as espadas soltas no lugar do quadrado verde. Por fim: "também faz as animações junto no que precisa na interface. aproveita e deixa a luz do personagem maior."

O que existe hoje (`client/screens/exploration/`, ver "Interface de Explorar" no `client/SYSTEMS.md`):

- **Topo:** o botão de sair (`GameButtonStyle`), as duas placas escuras das `ExplorePlates` (o bioma; a hora, a parte do dia e o clima), o `QuestTracker` recolhível embaixo delas e o minimapa de aro dourado à direita.
- **Embaixo:** a `PartyStrip` (os rostos da equipe, de 60 px) e, sob ela, o Procurar e a Mochila; à direita, o `WalkJoystick` fixo de 176 px e o botão de ação (Falar, Entrar e Ver) acima dele.
- **Procurar:** o `_search` luta com o Ecobeast do hexágono do Domador ou, sem ele, com o de um hexágono de água vizinho; sem nenhum, mostra "Nada por aqui."
- **A luz do Domador** à noite é um `MapLight` de raio `TAMER_LIGHT_RADIUS` (36 px da arte).
- **A Home** (`screens/hub/`) já tem as peças azuis: o `HubQuestCard`, o `HudShape`, o `HubActionButton` e os ícones pintados de `assets/ui/hud_icons/`, nas cores `UiPalette.HUD_*`.

## Objetivos

1. Explorar com a mesma cara da Home, com menos peças na tela e o mapa mais livre.
2. A luta com o selvagem só oferecida quando existe, sem um botão gritante.
3. Andar começando de qualquer ponto da parte de baixo da tela.
4. Movimento na interface: o que aparece e some entra e sai com animação.
5. A luz do Domador maior à noite.

## Abordagens

| Abordagem | O que troca | Por que não (ou sim) |
| --- | --- | --- |
| **A. Cara da Home** | O topo num cartão, o cartão de missão da Home, o minimapa azul, a equipe e os botões nas peças azuis | **Escolhida pelo dono**, com o aviso do bioma da B, a equipe da B e o Enfrentar no lugar do Procurar |
| B. Mapa limpo | Quase nada na tela: o bioma só como aviso ao trocar de área, as missões num pergaminho, o líder com o "+N" | Esconde as informações do topo que vieram do protótipo do dono; duas peças dela entraram na A |
| C. Barra da Home | O topo da A e, embaixo, o degradê, o Procurar largo e os ladrilhos Ecobeasts, Mochila e Mapa | Come a parte de baixo do mapa e o espaço do joystick |

As variantes do Enfrentar mostradas: o botão verde grande (destaque demais), o redondo com as espadas, a pílula escura, o balão no mapa e o cartão. O dono ficou com o cartão (com as espadas soltas) e o balão pequeno, juntos.

## O desenho

```
┌──────────────────────────────────────┐
│ (←) ┌ 🌲 Boreal ──────────┐   ╭────╮ │
│     │ ☾ 20:38 · Noite ☁ … │   │mini│ │  aro azul
│     └─────────────────────┘   ╰────╯ │
│ ┌ 📜 Missão ─────────┐               │
│ │ Derrote 1 Puffcoo  │               │
│ │ ▓▓▓▓▓▓▓▓  Pronta!  │               │
│ └────────────────────┘               │
│            ┌───┐                     │
│            │ ? │   ← balão, só com   │
│            └─▽─┘     Ecobeast no hex │
│             🧍                        │
│                                      │
│             ◯  ← joystick apagado;   │
│                  nasce onde o dedo   │
│                  tocar, daqui p/ baixo│
│  ╭──╮+2 ┌────────────────────┐  (🎒)  │
│  │🐦│   │🐍 Snekit selvagem ⚔│       │
│  ╰Nv6   │   Enfrentar         │       │
│         └────────────────────┘       │
└──────────────────────────────────────┘
```

Ao entrar num bioma novo, no meio de cima do mapa (ver `preview-biome.png`): o ícone grande do bioma, o nome em maiúsculas e a hora com a parte do dia e o clima, sobre uma faixa escura que some para os lados; entra, fica um pouco e some sozinho.

## Decisões

Do dono:

| Decisão | Motivo |
| --- | --- |
| A interface na linguagem da Home (a opção A) | Escolhida nas prévias |
| O aviso grande do bioma ao entrar num bioma novo | "ao trocar de bioma vai aparecer também o simbolo da troca" |
| Embaixo, só o líder da equipe com o "+N" | "exiba os ecobeasts da mesma maneira que o B" |
| O Procurar sai; o Enfrentar só aparece com um Ecobeast no hexágono | Do dono |
| O Enfrentar é o cartão escuro (o rosto, "<Nome> selvagem", "Enfrentar" e as espadas soltas), mais o balão pequeno escuro com o "?" branco, sem borda, sobre o Domador | O verde ficou "muito em destaque"; escolhidos nas variantes |
| O joystick nasce onde o primeiro toque cai, numa região, não num lugar fixo | Do dono |
| Animações onde a interface precisa | Do dono |
| A luz do Domador maior | Do dono |

Escolhas de Claude (_a revisar_):

| Decisão | Motivo |
| --- | --- |
| O Enfrentar também aparece para um Ecobeast num hexágono de água vizinho, o mais perto do pé, como o Procurar | A água bloqueia o andar (`bridges/04`); sem isso, o Ecobeast da água não teria luta |
| O cartão mostra o nome da espécie | O Ecobeast já está visível no mapa |
| O cartão inteiro é o botão, e o balão também abre a luta | O cartão é a área grande para o polegar; o balão em cima do Domador é onde o olho está |
| O balão fica na tela (não no mapa), com o mesmo tamanho em qualquer zoom | Na arte do mapa, ele sumiria no zoom 1 |
| Com um NPC ao alcance e um Ecobeast no hexágono, aparecem os dois: o botão de ação acima da Mochila e o cartão embaixo | São ações diferentes; nenhuma esconde a outra |
| O Espaço, o Enter e o E apertam o botão de ação; sem ele, o Enfrentar; o F aperta sempre o Enfrentar | No computador, uma tecla só para a ação mais comum |
| O quadro de missões vira o cartão de uma missão da Home (a primeira de `Session.quests`, as da ilha aberta primeiro); sem missão, ele some; tocar abre a tela de Missões | Igual à Home; a lista inteira já está na tela de Missões |
| O "Nada por aqui." sai | Sem o Procurar, não há busca vazia |
| O joystick nasce de 45% da altura da tela para baixo, em qualquer ponto que não seja um botão | É a parte que o polegar alcança e onde não há cartões do topo |
| Solto, o joystick fica apagado (40%) num lugar de descanso no meio de baixo, para o jogador saber que existe | Referências de joystick flutuante; ninguém procura um controle invisível |
| Se o dedo passa da borda, a base vem atrás dele | Não trava na borda quando o polegar escorrega |
| Um segundo dedo em até 0,25 s depois do primeiro solta o joystick e vira pinça | A pinça continua funcionando com o joystick em toda a parte de baixo |
| O joystick flutuante vale também na sala de um prédio (`WalkJoystick` é um só) | Um jeito de andar no jogo inteiro |
| A luz do Domador passa de 36 para 56 px da arte | "Maior" sem clarear a tela inteira; conferido no jogo com o dono |
| O aviso grande do bioma aparece também na entrada do mapa, e não aparece de novo ao voltar ao mesmo bioma em menos de 20 s | Na entrada ele situa o jogador; o limite evita piscar na beira entre dois biomas |
| As cores e as peças vêm das da Home (`UiPalette.HUD_*`, `HudShape`, `HubQuestCard`); a interface antiga de Explorar (`GameButtonStyle`, `ExplorePlates.panel_style`) sai dessa tela | Uma linguagem só; o dono não quis molduras douradas nessa tela |

## Fora do escopo

- O que acontece depois de apertar: a luta, a conversa, a sala e a tela de Missões continuam como hoje.
- O mapa grande da ilha (`IslandMapPanel`), a caixa de fala, as cenas da história e o painel Debug do F4.
- O ícone pintado novo para o Enfrentar: as espadas da Batalha da Home servem.
- O fundo escuro em volta do mapa sorteado (sugerido virar mar ou nuvens; fica para depois, se o dono quiser).
- A ilha da Home, que continua andando por toque.

## Fases

| # | Fase | Entrega | Status |
| --- | --- | --- | --- |
| 1 | [01-floating-joystick](01-floating-joystick.md) | Jogo: o joystick flutuante, no visual azul, em Explorar e na sala | feita |
| 2 | [02-top-hud](02-top-hud.md) | Jogo: o botão de sair, o cartão do bioma e da hora, o cartão de missão, o minimapa azul e o aviso no visual azul, com as animações | feita |
| 3 | [03-bottom-hud](03-bottom-hud.md) | Jogo: o líder com o "+N", a Mochila, o botão de ação azul, o cartão Enfrentar e o balão "?", com as animações; o Procurar sai | feita |
| 4 | [04-biome-banner-light](04-biome-banner-light.md) | Jogo: o aviso grande do bioma e a luz maior do Domador | feita |
| 5 | [05-unknown-challenger](05-unknown-challenger.md) | Jogo: o cartão Enfrentar com a sombra e "?" no rosto e "???" no nome para a espécie nunca vista | feita |

Cada fase é aplicada e mostrada ao dono (uma captura do jogo) antes da próxima.
