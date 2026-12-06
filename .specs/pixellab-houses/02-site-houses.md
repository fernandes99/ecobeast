# 02. As casas do site

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-test-cottage.md](01-test-cottage.md)

## Contexto

O dono gerou 4 casas no site do PixelLab, no modo normal, com a descrição de estilo da [iniciativa](README.md#contexto), numa tela de 128×128 (objeto `41ad1740-ffe0-4b50-86ea-245ed89a22f6`, ainda em revisão no site), e pediu para pô-las no jogo.

## Escopo

- As artes `client/assets/props/pixellab_house_slate`, `_red`, `_timber` e `_dormers` (`1.png`), os 4 quadros do objeto baixados sem mexer na revisão do site e recortados pelos pixels.
- Os tipos de peça 193 a 196, com o bloqueio e as luzes, na migração `20270311000001_pixellab_houses`.

## Requisitos

- **RF-01:** Os tipos, todos com 1 variante e na categoria Casas (1):

  | Id | Slug | Nome | Arte |
  | --- | --- | --- | --- |
  | 193 | `pixellab_house_slate` | Casa PixelLab ardósia (teste) | 100×102 |
  | 194 | `pixellab_house_red` | Casa PixelLab telhado vermelho (teste) | 120×100 |
  | 195 | `pixellab_house_timber` | Casa PixelLab enxaimel (teste) | 117×99 |
  | 196 | `pixellab_house_dormers` | Casa PixelLab mansarda (teste) | 119×105 |

- **RF-02:** O bloqueio padrão (variante 0) de cada uma é o retângulo fechado de y −2 a −14 em volta do pé, com 80% da largura da arte (±40, ±48, ±46 e ±46). A luz `ffcf70` fica no meio de cada janela de vidro ciano, achada pelos pixels do vidro.

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra as 4 casas na categoria Casas.
- [ ] O Domador para no pé de cada casa e passa atrás dela.
- [ ] À noite, as janelas acendem.
- [x] `GET /v1/catalog` traz os tipos 193 a 196, os 4 bloqueios e as 7 luzes.
