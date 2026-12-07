# 49. A barra de vida em pixel no tabuleiro

- **Status:** concluída (o dono conferiu no jogo em 2026-12-07)
- **Depende de:** [46](46-battle-pace-impact.md) e [47](47-battle-blue-hud.md)

## Contexto

Em 2026-12-07, o dono pediu a barra de vida em cima dos Ecobeasts "mais bonitinha", com um print de referência: uma barra com contorno escuro e brilho. Das 3 prévias renderizadas sobre a luta, ele escolheu a C, em pixel art, "mas com a marca de dano (aquele branco que vai descer na hora do dano)", que era da B.

Até aqui, o tabuleiro usava o `HpBar` da interface: uma barra lisa de 8 de altura, sem contorno, que descia aos poucos.

## Requisitos

- **RF-01, o desenho:** a barra é feita de pixels quadrados de 2 unidades do tabuleiro, com 34 colunas e 5 linhas de vida dentro de um contorno de 1 pixel em `HUD_NAVY_DEEP`. O fundo vazio é `HUD_NAVY`.
- **RF-02, a vida:** a parte cheia tem a cor de hoje pela vida (`HP_HIGH`, `HP_MID` abaixo de 50% e `HP_LOW` abaixo de 20%), com a 1ª linha mais clara (o brilho) e a última mais escura (a sombra). Ela avança coluna por coluna, e um Ecobeast vivo tem pelo menos 1 coluna.
- **RF-03, o dano:** quando a vida desce, a parte cheia cai na hora, e a parte perdida fica branca. Depois de uma pausa curta, o branco desce até a vida nova, no tempo do `HpBar.drain_seconds`, que a luta já espera.
- **RF-04, a cura:** quando a vida sobe, a parte cheia sobe aos poucos, no mesmo tempo, sem branco.
- **RF-05, o lugar:** a barra fica onde estava, centrada em cima do Ecobeast; os números do dano, as falas e os ícones de estado continuam se apoiando nela.
- Os cartões da luta e a troca continuam com o `HpBar`.

## Desenho técnico

- **`BoardHpBar`** (`screens/board_battle/board_hp_bar.gd`, `class_name`): um `Control` que se desenha no `_draw`, com `set_hp(current, maximum, animate)`, como o `HpBar`. Guarda a vida mostrada (`_shown`) e a do branco (`_trail`) e anima as duas por `Tween`.
- **`BoardView`:** o `Token.bar` passa a ser um `BoardHpBar`, com o tamanho dele (`BoardHpBar.SIZE`).

## Verificação

- Um render da barra cheia, no meio, baixa e no meio do branco descendo.
- Os scripts carregam sem erro novo.
- **Com o dono:** um golpe e uma cura numa luta.
