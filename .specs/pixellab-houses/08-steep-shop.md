# 08. Mais Lojas na vista de cima

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [06-steep-view.md](06-steep-view.md)

## Contexto

O dono pediu a Loja de novo na vista de cima da fase 06. Ela foi gerada pelo `create_1_direction_object` numa tela de 128×128, por 10 gerações, no objeto `32fa4372-a947-46c9-924f-ab82605f30e8`, que continua em revisão no site.

- Tem o telhado azul, o emblema da sacola com a moeda e o toldo listrado do guia de estilo.
- Cada candidato é uma Loja diferente, pelo `item_descriptions`.
- O dono escolheu os 4 candidatos, e eles entram como as variantes 3 a 6 da Loja de telhado alto (peça 207), depois das 2 da fase 06.

## Escopo

- As artes `client/assets/props/pixellab_steep_shop/3.png` a `6.png`: os quadros 0 a 3, baixados sem mexer na revisão do site e recortados pelos pixels. Nenhum trazia pedaço de outro candidato.
- A peça 207 passa a ter 6 variantes, com o bloqueio e as luzes das novas, na migração `20270311000007_pixellab_steep_shop_more`.

## Requisitos

- **RF-01:** As variantes novas da peça 207 `pixellab_steep_shop`:

  | Variante | Arte | Desenho |
  | --- | --- | --- |
  | 3 | 100×115 | a porta de vidro no meio e duas vitrines com toldo dos lados |
  | 4 | 120×108 | mais larga, com duas janelinhas no telhado, a vitrine comprida e caixas e barris na porta |
  | 5 | 119×106 | um balcão de feira na frente, com potes, poções e Esferas, e dois vasos de planta |
  | 6 | 106×118 | dois andares, com as janelas em cima, as vitrines largas e uma lanterna de cada lado da porta |

- **RF-02:** O bloqueio de cada variante é o retângulo fechado em volta do pé, de y −2 a −14, com 80% da largura da arte.
- **RF-03:** À noite, acendem com a luz `ffcf70`:
  - as vitrines e o balcão, com raio de 8 a 12;
  - as janelas do telhado e do andar de cima, com raio 5;
  - a porta de vidro da variante 3, com raio 6.

  As lanternas da variante 6 acendem com a luz `ff9a3c`, com raio 6. São 13 luzes ao todo.

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra a Loja de telhado alto em Prédios, com as 6 variantes.
- [ ] O Domador para no pé de cada variante nova e passa atrás dela.
- [ ] À noite, as vitrines, as janelas e as lanternas acendem.
- [x] `GET /v1/catalog` traz a peça 207 com 6 variantes, os 4 bloqueios novos e as 13 luzes novas.
