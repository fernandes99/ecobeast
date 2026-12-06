# 03. O Refúgio e a Loja

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [02-site-houses.md](02-site-houses.md)

## Contexto

O dono pediu o Refúgio e a Loja no mesmo estilo das casas, gerados pela mesma ferramenta das casas do site (o objeto de 1 direção, `create_1_direction_object`, numa tela de 128×128, 10 gerações cada), com o texto delas e as cores, o emblema e os detalhes da [tabela das construções-chave](../town-art/style-guide.md#as-construções-chave) do guia de estilo, sem cruz e sem letras. Os 4 candidatos de cada (objetos `33c39e55-6870-4066-91cc-4c6a7d081878` e `50cf0872-d025-4cb6-9250-1bad2d3eac40`, ainda em revisão no site) entraram como variantes.

## Escopo

- As artes `client/assets/props/pixellab_refuge` e `pixellab_shop` (`1.png` a `4.png`), os quadros 0 a 3 de cada objeto baixados sem mexer na revisão do site e recortados pelos pixels.
- Os tipos de peça 197 e 198, com o bloqueio e as luzes de cada variante, na migração `20270311000002_pixellab_key_buildings`.

## Requisitos

- **RF-01:** Os tipos, na categoria Prédios (2), com 4 variantes cada:

  | Id | Slug | Nome | Artes |
  | --- | --- | --- | --- |
  | 197 | `pixellab_refuge` | Refúgio PixelLab (teste) | 110×121, 123×114, 117×104, 114×109 |
  | 198 | `pixellab_shop` | Loja PixelLab (teste) | 119×108, 118×109, 119×114, 117×109 |

- **RF-02:** O bloqueio de cada variante é o retângulo fechado de y −2 a −14 em volta do pé, com 80% da largura da arte. À noite, acendem com a luz `ffcf70` as 2 janelas de cada variante do Refúgio (raio 8) e a vitrine de cada variante da Loja (raio 10), com o ponto marcado sobre a arte.

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra o Refúgio e a Loja na categoria Prédios, com as 4 variantes.
- [ ] O Domador para no pé de cada variante e passa atrás dela.
- [ ] À noite, as janelas do Refúgio e a vitrine da Loja acendem.
- [x] `GET /v1/catalog` traz os tipos 197 e 198, os 8 bloqueios e as 12 luzes.
