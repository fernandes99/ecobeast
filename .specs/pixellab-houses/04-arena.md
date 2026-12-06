# 04. A Arena

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [03-key-buildings.md](03-key-buildings.md)

## Contexto

O dono pediu a Arena no mesmo estilo do Refúgio e da Loja, pela mesma ferramenta (`create_1_direction_object`), com os detalhes da Arena na [tabela das construções-chave](../town-art/style-guide.md#as-construções-chave) do guia de estilo. A tela foi de 160×160 (15 gerações), para ela sair maior que as casas. Dos 4 candidatos (objeto `6eba07c4-aeb8-406b-a39f-ed35cc15f529`, ainda em revisão no site), o dono escolheu os quadros 1 (com torres e braseiros) e 3 (com varanda e bandeiras).

## Escopo

- As artes `client/assets/props/pixellab_arena/1.png` (o quadro 1, 149×141) e `2.png` (o quadro 3, 150×142), baixadas sem mexer na revisão do site e recortadas pelos pixels.
- O tipo de peça 199, com o bloqueio e as luzes, na migração `20270311000003_pixellab_arena`.

## Requisitos

- **RF-01:** O tipo de peça 199 é `pixellab_arena`, "Arena PixelLab (teste)", com 2 variantes, na categoria Prédios (2).
- **RF-02:** O bloqueio padrão (variante 0) é o retângulo fechado de (−60, −2) a (60, −16) em volta do pé. À noite, a variante 1 acende os 2 braseiros (`ff9a3c`, raio 16) e as 4 janelas, e a variante 2 as 2 janelas pequenas (`ffcf70`, raio 6).

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra a Arena na categoria Prédios, com as 2 variantes.
- [ ] O Domador para no pé da Arena e passa atrás dela.
- [ ] À noite, os braseiros e as janelas acendem.
- [x] `GET /v1/catalog` traz o tipo 199, o bloqueio e as 8 luzes.
