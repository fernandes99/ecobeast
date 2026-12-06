# 04. Os ícones num estilo só, gerados no PixelLab

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [03-same-pixel](03-same-pixel.md)

## Contexto

Em 2026-12-06, depois da 03, o dono achou os ícones "muito diferentes entre eles": as Esferas vinham do Gemini (cerca de 400 cores, sombra suave), os remédios de um pacote pronto (cerca de 100 cores) e os itens de missão de uma folha de 16×16 (de 6 a 18 cores chapadas). Ele pediu um padrão para regerar os 16 e gerou uma imagem com a grade de 4×4 numa IA de imagem. Claude reduziu a imagem a 32×32, e o dono perguntou se não era melhor gerar direto nesse tamanho. Como as IAs de imagem comuns desenham em 1024 px e só imitam pixel art, Claude sugeriu o PixelLab, que desenha na grade de verdade. O dono escolheu o PixelLab e aprovou a prévia ("PixelLab").

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| O padrão de estilo do README: vista, luz, 3 tons, contorno `#1E1428`, até 16 cores e ocupação | Claude | Itens de fontes diferentes pareciam de jogos diferentes |
| Os 16 ícones são gerados no PixelLab, direto em 32×32 | Dono | "Gerar no PixelLab" |
| Uma geração só (`create_1_direction_object`, 10 gerações): 4 candidatos de cada item, com 8 dos ícones reduzidos da imagem do dono como referência de estilo e `max_colors` 16 | Claude | O conjunto sai de uma vez, no mesmo estilo |
| Os escolhidos são os candidatos 0, 4, 9, 12, 17, 20, 24, 28, 32, 37, 40, 44, 49, 52, 56 e 60, na ordem dos itens | Claude, aprovado pelo dono | O mais claro de cada item; a Flor Rubra ficou uma rosa |
| Os 16 ficam na conta do PixelLab com a etiqueta `ecobeast-item-icons` | Claude | Servem de referência de estilo para os próximos itens |

## Requisitos

- **RF-01:** os 16 arquivos de `client/assets/items/` são os candidatos escolhidos, passados pelo `tidy.py`.
- **RF-02:** o `client/assets/items/tidy.py` centra o objeto na tela de 32×32 e pinta de `#1E1428` os pixels da borda com brilho abaixo de 40.
- **RF-03:** um item novo segue o mesmo caminho: PixelLab em 32×32 com os ícones atuais como referência e depois o `tidy.py`.

## Critérios de aceite

- [x] Os 16 ícones têm 32×32, até 16 cores e nenhum pixel semitransparente.
- [x] O jogo abre sem erro de script.
- [ ] O dono confere no celular, na Loja, na Mochila e na luta.
