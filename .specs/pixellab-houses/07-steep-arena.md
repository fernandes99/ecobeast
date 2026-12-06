# 07. A Arena na vista de cima

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [06-steep-view.md](06-steep-view.md)

## Contexto

O dono pediu a Arena na mesma vista de cima da fase 06. Foi gerada pelo `create_1_direction_object` numa tela de 160×160, com o telhado de ardósia e a faixa laranja e o escudo dourado com as três garras do guia de estilo, um candidato diferente em cada `item_descriptions` (15 gerações; objeto `eb199015`, ainda em revisão no site). O dono escolheu os 4 candidatos como variantes.

## Escopo

- As artes `client/assets/props/pixellab_steep_arena` (`1.png` a `4.png`), os quadros 0 a 3 baixados sem mexer na revisão do site e recortados pelos pixels, sem pedaço de outro candidato.
- O tipo de peça 208, com o bloqueio e as luzes de cada variante, na migração `20270311000006_pixellab_steep_arena`.

## Requisitos

- **RF-01:** O tipo 208 `pixellab_steep_arena`, "Arena de telhado alto PixelLab (teste)", na categoria Prédios (2), com 4 variantes:

  | Variante | Arte | Desenho |
  | --- | --- | --- |
  | 1 | 138×148 | colunas, 2 estandartes e a escadaria estreita |
  | 2 | 134×138 | o telhado alto no meio, as alas dos lados e as bandeiras nos cantos |
  | 3 | 139×135 | duas torres redondas, os estandartes e 2 braseiros acesos na escada |
  | 4 | 131×149 | o pórtico de 4 colunas, os estandartes e a escadaria larga |

- **RF-02:** O bloqueio de cada variante é o retângulo fechado em volta do pé, de y −2 a −16, com 80% da largura da arte.
- **RF-03:** À noite, na variante 3, os 2 braseiros acendem com a luz `ff9a3c` (raio 14) e as 2 janelas das torres com a `ffcf70` (raio 5). As outras variantes não têm janela nem fogo, e ficam sem luz.

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra a Arena na categoria Prédios, com as 4 variantes.
- [ ] O Domador para no pé de cada variante e passa atrás dela.
- [ ] À noite, os braseiros e as janelas das torres da variante 3 acendem.
- [x] `GET /v1/catalog` traz o tipo 208, os 4 bloqueios e as 4 luzes.
