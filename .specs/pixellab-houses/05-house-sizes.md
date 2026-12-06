# 05. As casas de 3 tamanhos

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [02-site-houses.md](02-site-houses.md)

## Contexto

O dono pediu mais casas no mesmo estilo, de tamanhos diferentes, uma delas uma cabana de pescador. Foram geradas pela mesma ferramenta (`create_1_direction_object`), cada uma numa tela do tamanho dela: a casa pequena de telhado verde em 96×96, a cabana de pescador de tábuas e palha em 112×112 e o sobrado de telhado roxo em 160×160 (35 gerações ao todo; objetos `da4ac978-0f49-43be-90ed-cae240cc6aa9`, `50773506-6048-4c57-9f5b-25c06c0874d7` e `f25cbcc2-990e-42c9-b814-818786e8a279`, ainda em revisão no site). Os 4 candidatos de cada entraram como variantes.

## Escopo

- As artes `client/assets/props/pixellab_cottage_small`, `pixellab_fisher_hut` e `pixellab_townhouse` (`1.png` a `4.png`), os quadros 0 a 3 de cada objeto baixados sem mexer na revisão do site e recortados pelos pixels.
- Os tipos de peça 200 a 202, com o bloqueio e as luzes de cada variante, na migração `20270311000004_pixellab_house_sizes`.

## Requisitos

- **RF-01:** Os tipos, na categoria Casas (1), com 4 variantes cada:

  | Id | Slug | Nome | Artes |
  | --- | --- | --- | --- |
  | 200 | `pixellab_cottage_small` | Casa pequena PixelLab (teste) | 84×82, 81×82, 86×83, 86×82 |
  | 201 | `pixellab_fisher_hut` | Cabana de pescador PixelLab (teste) | 102×96, 103×100, 107×104, 106×98 |
  | 202 | `pixellab_townhouse` | Sobrado PixelLab (teste) | 133×123, 133×126, 134×136, 131×127 |

- **RF-02:** O bloqueio de cada variante é o retângulo fechado em volta do pé, de y −2 a −12 na casa pequena e a −14 nas outras, com 80% da largura da arte. À noite, cada janela e cada lanterna da arte acende com a luz `ffcf70`, no ponto marcado sobre a arte (raio de 5 a 8, pelo tamanho).

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra as 3 casas na categoria Casas, com as 4 variantes.
- [ ] O Domador para no pé de cada variante e passa atrás dela.
- [ ] À noite, as janelas e as lanternas acendem.
- [x] `GET /v1/catalog` traz os tipos 200 a 202, os 12 bloqueios e as 35 luzes.
