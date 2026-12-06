# 06. A vista de cima

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [05-house-sizes.md](05-house-sizes.md)

## Contexto

O dono achou as casas das fases 01 a 05 baixas demais e mostrou a `big_house` e o tileset dele como exemplo: a vista de cima, de frente e simétrica, com o telhado ocupando mais da metade da altura, a cumeeira indo para trás, as duas águas vistas de cima e o frontão na frente.

- O `create_map_object` na vista `high top-down` (1 geração cada) saiu isométrico, girado e com um quadrado de grama, e foi descartado.
- O `create_1_direction_object`, com a câmera descrita no texto, acertou a vista. O trecho do texto está na tabela de decisões da [iniciativa](README.md#decisões).
- Com `item_descriptions`, cada candidato é uma construção diferente.

O dono aprovou e pediu as casas em mais 2 tamanhos e o Refúgio e a Loja na mesma vista. Foram gerados 4 objetos, ainda em revisão no site:

| Objeto | Tela | Custo | Candidatos |
| --- | --- | --- | --- |
| `ee782437-d0ac-4e8d-85b5-15f0c9ceedee` | 128 | 10 gerações | as 4 casas médias: verde, roxa, cabana de pescador e mostarda |
| `e5be6c71-538d-4742-a4a0-b7aad301d80f` | 96 | 10 gerações | as 4 casinhas |
| `87bd2251-ded8-4f5d-80d0-a0056e70242c` | 160 | 15 gerações | os 4 casarões |
| `cfc4c77f-19e2-43f6-8b1f-fc67a7c5a3ec` | 128 | 10 gerações | 2 Refúgios e 2 Lojas |

## Escopo

- As artes `client/assets/props/pixellab_steep_house`, `pixellab_steep_cottage`, `pixellab_steep_manor`, `pixellab_steep_refuge` e `pixellab_steep_shop`, os quadros baixados sem mexer na revisão do site e recortados pelos pixels.
- No recorte, sai todo pedaço solto a mais de 4 px do prédio: o Refúgio 1 e a Loja 1 traziam uma tira do candidato vizinho.
- Os tipos de peça 203 a 207, com o bloqueio e as luzes de cada variante, na migração `20270311000005_pixellab_steep_buildings`.

## Requisitos

- **RF-01:** Os tipos:

  | Id | Slug | Nome | Categoria | Variantes |
  | --- | --- | --- | --- | --- |
  | 203 | `pixellab_steep_house` | Casa de telhado alto PixelLab (teste) | Casas | 4 |
  | 204 | `pixellab_steep_cottage` | Casinha de telhado alto PixelLab (teste) | Casas | 4 |
  | 205 | `pixellab_steep_manor` | Casarão de telhado alto PixelLab (teste) | Casas | 4 |
  | 206 | `pixellab_steep_refuge` | Refúgio de telhado alto PixelLab (teste) | Prédios | 2 |
  | 207 | `pixellab_steep_shop` | Loja de telhado alto PixelLab (teste) | Prédios | 2 |

- **RF-02:** O bloqueio de cada variante é o retângulo fechado em volta do pé, com 80% da largura da arte, de y −2 a −12 na casinha e a −14 nos outros.
- **RF-03:** À noite, cada janela acende com a luz `ffcf70`, num total de 45 luzes.
  - As janelas de vidro ciano são achadas pelos pixels do vidro, com os vidros de uma janela juntados num ponto.
  - Os pontos das janelas escuras, das mansardas e das vitrines da Loja são marcados à mão sobre a grade.
  - O raio é 6 nas janelas, 5 nas janelas pequenas e de 10 a 12 nas vitrines.

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra as 3 casas na categoria Casas e o Refúgio e a Loja em Prédios, com as variantes.
- [ ] Nenhuma variante tem um pedaço de outro prédio na borda.
- [ ] O Domador para no pé de cada variante e passa atrás dela.
- [ ] À noite, as janelas e as vitrines acendem.
- [x] `GET /v1/catalog` traz os tipos 203 a 207, os 16 bloqueios e as 45 luzes.
