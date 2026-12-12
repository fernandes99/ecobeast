# 01. A Lupa

- **Status:** concluída; falta o dono conferir no jogo
- **Depende de:** [dialogue-box/01](../dialogue-box/), [hub-start/07](../hub-start/07-opening.md)

## Contexto

A Lupa é a pesquisadora que guia o jogador ([README](README.md)). Esta fase põe o rosto dela no jogo: o busto em cima da caixa de fala e as falas da abertura e dos parabéns, que hoje são da narração, ditas por ela. A luta e o fluxo do tutorial vêm nas fases seguintes.

## Escopo

- `art-source/guide/make_portraits.py` (novo) e `client/assets/characters/lupa/` (novo).
- `client/ui/components/lupa.gd` (novo, `class_name Lupa`).
- `client/screens/exploration/tamer_greeting_panel.gd` (o retrato).
- `client/screens/hub/hub_arrival.gd` (as falas).

## Interfaces para as próximas fases

- `Lupa.NAME := "Lupa"`, `Lupa.VOICE_SLUG := "high"` (a voz Aguda, que já existe).
- `Lupa.portrait(expression: StringName) -> Texture2D`, com as expressões `&"neutral"`, `&"happy"`, `&"explaining"`, `&"curious"` e `&"surprised"`. Uma expressão desconhecida devolve a `&"neutral"`.
- `Lupa.say(panel: TamerGreetingPanel, text: String, expression: StringName) -> void`: chama o `panel.say` com o texto, a voz, o nome e o retrato.
- `TamerGreetingPanel.say(text: String, voice: Dictionary = {}, speaker := "", portrait: Texture2D = null) -> void`.

## Requisitos

**A arte**

- **RF-01:** O `make_portraits.py` lê os 5 bustos de `art-source/guide/` (`bust_neutra`, `bust_animada`, `bust_explicando`, `bust_curiosa` e `bust_surpresa`), corta a borda transparente, reduz cada um sem suavizar (vizinho mais próximo, num fator que respeite a grade dos pixels da arte) e salva em `client/assets/characters/lupa/` como `neutral.png`, `happy.png`, `explaining.png`, `curious.png` e `surprised.png`, todos do mesmo tamanho (164×154) e com o rosto e a base alinhados, para o busto não pular ao trocar de expressão.
  - *Na implementação:* a grade da arte é de 4 px no `bust_neutra`, e a redução pega 1 pixel a cada 8 (2 da arte), mostrado a 2 pixels de tela (`TamerGreetingPanel.PORTRAIT_ZOOM`), uns 308 px de altura na tela de 720×1280, com 40 px escondidos atrás da borda. Reduzir para a altura da tela, com 1 pixel da arte por pixel de tela, faria o busto variar de 1 a 1,8 vez de tamanho entre aparelhos, porque a pixel art da interface é um `PixelArtRect`, com cada pixel da arte num número inteiro de pixels reais. As outras 4 expressões foram desenhadas em outra escala: o script as aumenta ou diminui (de 0,98 a 1,10) para o rosto ficar do tamanho e no lugar do da `neutra`, pelos números da tabela `BUSTS`, achados casando a região dos óculos.
- **RF-02:** No Godot, as 5 texturas aparecem com o filtro Nearest (o `PixelArtRect` do busto, já que no Godot 4 o filtro é do nó, não da importação).

**O retrato na caixa**

- **RF-03:** Com `portrait`, o busto aparece em cima da caixa de fala, à esquerda, com a base escondida atrás da borda de cima da caixa, e a plaquinha do nome passa para a direita do busto. O busto não recebe toque (o toque continua sendo da caixa) e não empurra o texto nem as escolhas de cima.
- **RF-04:** Trocar de expressão entre falas troca a textura na hora. O busto entra subindo de leve (uns 0,15 s) na primeira fala com retrato e sai quando vem uma fala sem retrato ou a caixa some.
- **RF-05:** Sem `portrait`, a caixa fica exatamente como hoje, em todos os lugares que já a usam (NPC da ilha, missões, cenas, Domador NPC, prévia da voz no F2).

**As falas da Lupa**

- **RF-06:** As 6 falas da abertura passam a ser da Lupa, com o nome, a voz `high` e a expressão de cada uma (os textos estão abaixo e o dono vai revisar). A câmera, o Pular e o resto da abertura não mudam.

| # | Expressão | Fala |
| --- | --- | --- |
| 1 | happy | Oi, oi! Eu sou a Lupa, pesquisadora de Ecobeasts! Que bom te ver no Arquipélago Auralis, um mundo de ilhas que flutua acima do mar. |
| 2 | explaining | Aqui vivem os Ecobeasts, criaturas de quinze Elementos, do Fogo e da Água ao Arcano e ao Inseto. |
| 3 | curious | Uns são calmos, outros teimosos ou brincalhões. Eu passo os dias anotando o jeito de cada um, e ainda não cansei! |
| 4 | explaining | Quem se une a eles é chamado de Domador: luta junto, explora as ilhas e enfrenta as Arenas atrás das insígnias. |
| 5 | happy | E hoje uma nova história começa aqui, nesta pequena ilha. A sua! |
| 6 | curious | Mas antes, me conta: como você é? |

- **RF-07:** Os parabéns depois da escolha também são da Lupa, com a expressão `surprised`: "Uau, {nome}! {Ecobeast} combina muito com você. O primeiro Ecobeast a gente nunca esquece!", com o nome do Domador e o nome da espécie escolhida.

## Fora do escopo

- A luta, a chegada do bando e o Marco (fases 02 a 04).
- As poses de corpo inteiro e o sprite andando.

## Para conferir

- O `make_portraits.py` roda de novo e gera os mesmos 5 arquivos.
- Sem janela (`client/zz_tmp_check`, apagada no fim): o `TamerGreetingPanel` compila, o `Lupa.portrait` devolve as 5 texturas e a `neutral` para uma expressão desconhecida.
- Prévia: uma cena temporária com a caixa de fala, o busto e uma fala da tabela, renderizada em PNG e mandada ao dono.
- No jogo, pelo dono: a abertura de uma conta nova, com o busto trocando de expressão, e as falas de um NPC de ilha sem busto, iguais a antes.
