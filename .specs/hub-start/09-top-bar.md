# 09. O topo da Home e os atalhos do lado

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [04-game-look](04-game-look.md) e [explore-hud](../explore-hud/) (o `QuestListPanel`)

## Contexto

Em 2026-11-29, o dono mandou a imagem do topo de um jogo mobile (o avatar quadrado no canto, o nome, o "LV" com a barra de XP indo até a ponta direita, as moedas e as gemas, e embaixo, nos dois lados, colunas de atalhos com ícone e nome) e um recorte da Home de hoje, e pediu:

- "o avatar ficará quadrado, e com aquelas disposição dos elementos, com o level ali e a barra de exp indo até o final";
- as moedas no topo e, "no meu caso vai ter um ícone de config ali no topo do lado do gold";
- "o ícone de quest e mochila nos lados direitos ali no topo", e mudar o lugar da parte do dia;
- "o botão de 'home' está por cima do botão de explorar, quero ajuste isso também".

A aba Home cobria o Explorar porque a margem de baixo da Home (`SafeArea.bottom_override`, a folga da aba levantada, fase 3) era posta no `_ready` do Hub, depois do `_ready` do `SafeArea`, e só valia quando a janela mudava de tamanho.

Depois, o dono achou a faixa "bem grossa" e o avatar "muito para direita abaixo", com mais folga em cima e à esquerda do que embaixo: a faixa ficava dentro das margens da Home (24 dos lados e 12 em cima) e só se esticava por desenho. Ela saiu da coluna, com as próprias folgas, e o avatar, de 100 para a altura dela.

## Escopo

- `client/screens/hub/` (`hub_screen.gd` e `hub_screen.tscn`).
- `client/ui/components/safe_area.gd` (o `bottom_override` recalcula as margens).
- `client/screens/exploration/quest_list_panel.gd` (o aviso da lista vazia).
- `client/ui/icons/quests.svg` (novo).

## Requisitos

**O topo**

- **RF-01:** O topo da Home é uma faixa escura e fina de ponta a ponta, fora das margens da Home (a coluna dela começa embaixo da faixa), com o avatar **quadrado** (cantos pouco arredondados e a moldura na cor de destaque) no canto esquerdo, da altura da faixa, com a mesma folga de 10 em cima, embaixo e à esquerda (mais a área segura do aparelho). Dentro dele, o busto do Domador em pixel art (o `TamerSprite` com a aparência dele, aumentado 4 vezes e cortado no peito), no lugar da inicial do nome.
- **RF-02:** Ao lado do avatar, em cima, o nome do Domador (contornado) e, à direita, as moedas e a engrenagem das Configurações. Embaixo, de ponta a ponta até a borda direita, o "Nv. N" e a barra de XP do Domador. O selo redondo do nível (fase 4) sai.
- **RF-03:** Tocar no avatar, no nome ou na linha do nível abre o Perfil; as moedas abrem a aba Loja; a engrenagem, as Configurações, como hoje.

**Os atalhos do lado**

- **RF-04:** Embaixo do topo, na direita, uma coluna com dois atalhos de jogo (o `GameButtonStyle`, quadrados, com o ícone e o nome contornado embaixo): **Missões** e **Mochila**.
  - Missões abre por cima do Hub a lista das missões aceitas (o `QuestListPanel` de Explorar, sem ilha aberta), que diz "Nenhuma missão aceita." quando não há nenhuma. O voltar do aparelho a fecha.
  - Com alguma missão pronta para entregar, o atalho Missões ganha uma bolinha vermelha com o número delas.
  - Mochila abre a aba Mochila.
- **RF-05:** O Hub lê as missões (`Session.load_quests`) ao abrir e repinta a bolinha a cada `Session.quests_changed`.
- **RF-06:** A placa da parte do dia passa para a esquerda, embaixo do topo, na altura dos atalhos.

**A aba Home e o Explorar**

- **RF-07:** O `SafeArea` recalcula as margens quando o `bottom_override` muda, então a folga da aba levantada vale na Home desde a abertura, e a aba Home não cobre mais o Explorar.

## Fora do escopo

- Arte nova (moldura dourada, ícones pintados) para o topo e os atalhos.
- Outros atalhos (presentes, correio, amigos) e uma coluna na esquerda.
- Tirar a Mochila da barra de abas.

## Critérios de aceite

- [x] O avatar é quadrado, com o Domador dentro; o nome, as moedas e a engrenagem ficam na linha de cima, e o nível com a barra de XP vai até a borda direita.
- [x] Missões e Mochila aparecem na direita, embaixo do topo; Missões abre a lista, com a bolinha das prontas; Mochila abre a aba.
- [x] A placa da parte do dia fica na esquerda.
- [x] A aba Home não cobre o Explorar.
- [x] Na chegada (sem nome ou sem inicial), o topo, a placa e os atalhos ficam escondidos.
- [x] O jogo sem janela abre sem erro de script.

## Verificação

```bash
godot --headless -d --path client --quit-after 240
```

Depois, no jogo, a Home com e sem missões aceitas e o toque em cada parte do topo.

## Tarefas

- [x] O `bottom_override` com setter no `SafeArea`.
- [x] O topo novo e o busto do Domador no avatar.
- [x] A coluna de atalhos, a bolinha das missões e a lista por cima do Hub.
- [x] A placa da parte do dia na esquerda.
- [x] Atualizar o `CLAUDE.md`, o `client/CLAUDE.md`, o `TELAS.md` e o README da iniciativa.
- [x] A verificação.
