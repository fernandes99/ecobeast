# 19. A equipe empilhada da Home

- **Status:** em andamento (falta o dono conferir no celular)
- **Depende de:** [18-blue-hud](18-blue-hud.md)

## Contexto

Em 2026-12-05, o dono pediu que a equipe da Home ficasse menos evidente: "eu quero deixar um jeito em que eles ficam menos evidente, e só se torna evidente depois que clicar neles". A ideia dele é uma coluna vertical, "meio que um em cima do outro (de forma organizada)", que se abre com uma animação ao toque, com espaço entre eles e o nível.

Na prévia em HTML, ele escolheu a versão A, só com os rostos ("A. só rostos"), e confirmou que o anel de HP continua em volta de cada um.

## Abordagens

| Versão | Aberta | Decisão |
| --- | --- | --- |
| A, só rostos | A coluna estreita, com o rosto, o anel de HP e o selo do nível | Escolhida: mais limpa, e a etiqueta do Ecobeast (RF-08 da fase 18) já mostra o nome e o HP |
| B, rostos com nome e HP | Uma cápsula larga, com o nome, o "Nv" e a barra de HP ao lado de cada um | Descartada: repete a etiqueta e ocupa um terço da largura |

## Requisitos

- **RF-01 (a pilha fechada):**
  - A equipe fica numa coluna no lugar da grade de 2 linhas de 3, alinhada com a borda esquerda do painel das abas (a 24 px da esquerda, `PANEL_SIDE`), com o pé 32 px acima dele.
  - O Ecobeast em destaque (o da ilha) fica na frente, embaixo, no tamanho de 96 px, com o anel de HP.
  - Os outros ficam atrás dele, na ordem da equipe, a 78% do tamanho e apagados, cada um mostrando uma faixa de 30 px acima do anterior. Só os 3 primeiros de trás aparecem; o resto fica escondido atrás.
  - Sem o selo do nível e sem as vagas vazias.
- **RF-02 (abrir):**
  - Tocar na pilha fechada a abre: os Ecobeasts sobem para a ordem da equipe, o 1º embaixo, cada um 118 px acima do anterior (22 px de espaço), no tamanho de 96 px.
  - Cada um sobe 35 ms depois do de baixo, em 0,34 s, com um pulinho no fim (a curva que passa e volta).
  - Os selos do nível aparecem crescendo, do de baixo para cima, 45 ms um depois do outro, começando 0,12 s depois do toque.
  - Atrás deles, uma cápsula `HUD_NAVY_DEEP` a 62%, com a borda `HUD_BLUE_BRIGHT` a 35% de 2 px, cresce de baixo.
  - O em destaque ganha um aro `HUD_BLUE_BRIGHT` por fora do anel de HP; os outros ficam menos apagados que na pilha fechada.
  - Abrir a pilha fecha a etiqueta do Ecobeast.
- **RF-03 (a pilha aberta):**
  - Tocar noutro Ecobeast o põe na ilha, como antes, e a pilha continua aberta.
  - Tocar no que já está na ilha, tocar na ilha ou trocar de aba fecha a pilha.
  - Ela se fecha sozinha 4 s depois do último toque nela.
  - Fechar desfaz a animação, mais rápida (0,2 s por Ecobeast, 20 ms entre eles, de cima para baixo), e o em destaque volta para a frente.
- **RF-04 (o componente):** a pilha é a `PartyStack` (`screens/hub/party_stack.gd`), com os sinais `featured` e `opened`, e cada Ecobeast é uma `PartyBubble`, que perde o modo da grade (crescer com a sombra e a vaga vazia).
- **RF-05 (o que não muda):** O Explorar e a Batalha ficam onde estão, com o meio na altura da linha de baixo de antes. Na chegada da ilha do Hub, a pilha fica escondida, como a grade.

## Fora do escopo

- Reordenar a equipe pela pilha: continua na tela Ecobeasts.

## Critérios de aceite

- [x] O dono vê a prévia da pilha fechada e aberta e aprova.
- [ ] O dono confere no celular.
