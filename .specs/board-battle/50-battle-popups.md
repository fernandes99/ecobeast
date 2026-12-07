# 50. Os números e os avisos da luta

- **Status:** concluída (o dono conferiu no jogo em 2026-12-07)
- **Depende de:** [46](46-battle-pace-impact.md) e [49](49-board-hp-bar.md)

## Contexto

Em 2026-12-07, o dono pediu os textos de dano, de atributo e de eficácia "mais sutis e melhores". Até aqui, o número do dano tinha 34 de fonte e subia 50 balançando por 2 s; "Muito eficaz!", "Pouco eficaz" e "Crítico!" vinham num aviso de 44 que passava da largura do tabuleiro; e o atributo subia escrito por extenso ("Velocidade" com a seta).

As referências pesquisadas (artigos de design de números de dano e fóruns de ícones de atributo) dizem: o tamanho conta a força do golpe, o crítico tem forma própria, o número dura cerca de 1 s, e seta para cima é bom e para baixo é ruim, com a quantidade de setas contando quanto mudou.

Das prévias renderizadas, o dono escolheu o C2 (o número com setas, sem palavras), o S3 (a pílula com o ícone do atributo, que vira o chip) e a seta 1, a divisa em pixel, porque as setas "tem que ficar melhor".

## Requisitos

- **RF-01, o número do dano:** sem palavras. A eficácia e o crítico aparecem pelo jeito do número:
  - normal: branco, 22;
  - muito eficaz: dourado (`HUD_GOLD`), 26, com 2 divisas para cima;
  - pouco eficaz: cinza (`HUD_DIM`), 18, com 1 divisa para baixo;
  - crítico: branco, 28, sobre uma estrela vermelha de 2 camadas (`HUD_ALERT`). O crítico muito ou pouco eficaz leva as divisas também.
  - "Muito eficaz!", "Pouco eficaz." e "Crítico!" continuam só no log.
- **RF-02, a cura:** o "+N" verde, 22.
- **RF-03, o movimento:** o número nasce em cima da barra com um pulinho, sobe 22 e some, em 1,5 s (o dono já tinha achado 1,2 s rápido demais), sem o balanço de lado.
- **RF-04, as divisas:** o "^" em pixel (7 por 4 pixels, de 2 unidades no número e 1,5 nos chips), com o contorno escuro de 1 pixel, o brilho em cima e a sombra embaixo. Mais de uma se empilha 3 pixels acima da outra, até 3.
- **RF-05, os ícones dos atributos:** em pixel, 9 por 9, brancos: a espada (Ataque), o escudo (Defesa), o brilho (Ataque Especial), o escudo com a cruz (Defesa Especial), o raio (Velocidade), o alvo (Precisão) e os traços de vento (Evasão).
- **RF-06, os chips:** os chips embaixo do Ecobeast viram a pílula escura com a borda verde (sobe) ou vermelha (desce), com o ícone, o nome curto em branco e as divisas na cor da borda. Continuam 2 por linha.
- **RF-07, o aviso do atributo:** quando um atributo muda, a pílula do chip aparece em cima da barra com um pulinho, para um instante e desce até os chips, sumindo.
- **RF-08, o aviso do estado:** quando um estado pega, a pílula com o nome dele e a borda na cor do estado aparece em cima da barra, para um instante e sobe até os ícones de estado, sumindo.
- **RF-09, a captura:** os textos da captura usam o mesmo movimento do RF-03.

## Desenho técnico

- **`PixelGlyphs`** (`screens/board_battle/pixel_glyphs.gd`, `class_name`): as máscaras das divisas e dos ícones (texto de `#` e `.`), `draw_mask(canvas, ponto, linhas, cor, pixel, sombra)` e `draw_chevrons(canvas, ponto, quantas, sobe, cor, pixel)`.
- **`StageChips`:** `chip_size(slug, texto, nível)` e `draw_chip(canvas, retângulo, slug, texto, nível, cor)` estáticas, usadas pelos chips e pelo aviso.
- **`BattlePopup`** (`screens/board_battle/battle_popup.gd`): o `Control` que desenha o número (com as divisas e a estrela) ou a pílula.
- **`BoardView`:** `float_damage(key, amount, efficacy, critical)`, `float_heal(key, amount)` e o `float_sign` com a pílula; sai o `float_callout`. O `BattleSign` ganha o `stat` (o slug) e o `stages`.

## Verificação

- Um render de cada caso sobre o tabuleiro.
- Os scripts carregam sem erro novo.
- **Com o dono:** uma luta com golpes muito e pouco eficazes, um crítico, uma subida e uma queda de atributo e um estado.
