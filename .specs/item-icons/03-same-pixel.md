# 03. Todos os ícones com o pixel do mesmo tamanho

- **Status:** concluída; os ícones foram trocados na [04](04-pixellab.md), e o `ItemIcon` em 128 ficou
- **Depende de:** [02-spheres](02-spheres.md) e [auralis 11](../auralis/11-quest-items.md) (os itens de missão)

## Contexto

Em 2026-12-06, o dono perguntou se os ícones dos itens seguiam um padrão. A conta nos arquivos mostrou três diferenças: os 10 itens de missão eram ícones de 16×16 dobrados, com o pixel duas vezes maior que o dos outros; as 3 Esferas tinham de 330 a 430 pixels semitransparentes na borda; e o `.specs/visual-theme/README.md` ainda pedia 256×256. Claude mandou a prévia, e o dono pediu: "Pode aplicar a prévia e ajustar o padrão para 128".

## Decisões

| Decisão | Quem | Motivo |
| --- | --- | --- |
| Aplicar a prévia | Dono | "Pode aplicar a prévia" |
| O tamanho padrão do `ItemIcon` é 128 (era 96) | Dono | "ajustar o padrão para 128", o tamanho dos cartões da Loja e da Mochila |
| Os itens de missão passam pelo Scale2x, que dobra cada pixel olhando os vizinhos e arredonda as diagonais | Claude | Ficam com 32×32 de verdade, sem redesenhar; a haste da chave e a pena ficam mais finas |
| As Esferas só perdem a semitransparência (alfa de 128 para cima fica opaco, o resto some), com as cores como estão | Claude | Reduzir a 24 cores mudava o tom do brilho da Esfera Suprema |
| Na tela, o ícone pode ter qualquer tamanho: o `PixelArtRect` já põe cada pixel da arte num número inteiro de pixels reais | Claude | A regra antiga, só múltiplos de 32, era mais rígida do que precisa ([ui-pixel-scale 02](../ui-pixel-scale/02-pixel-snap.md)) |

## Requisitos

- **RF-01:** os 10 ícones de missão (`old_key`, `old_scroll`, `torn_map`, `parcel`, `clay_pot`, `golden_acorn`, `crimson_flower`, `rare_shell`, `blue_feather` e `tide_pearl`) são o Scale2x dos de 16×16 da folha, feito pelo `client/assets/items/scale2x.py`, que também serve para os próximos.
- **RF-02:** `bond_sphere.png`, `reinforced_sphere.png` e `supreme_sphere.png` não têm pixel semitransparente.
- **RF-03:** o `ItemIcon` tem 128 px quando a tela não pede outro tamanho. Só a lista de itens da luta (`BagItemRow`) usava o padrão; as outras telas pedem o delas (64, 128 ou 160).
- **RF-04:** o `.specs/visual-theme/README.md` pede o ícone em 32×32.

## Critérios de aceite

- [x] O jogo abre sem erro de script.
- [ ] Na Loja, na Mochila e na lista de itens da luta, os ícones aparecem com o pixel do mesmo tamanho.
