# 01. A primeira casa de teste

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [free-props](../free-props/) (as peças soltas) e [day-night](../day-night/) (as luzes das peças)

## Escopo

- A arte `client/assets/props/pixellab_cottage/1.png`, a casa baixa de telhado verde gerada pelo Pro Flash (objeto `b3226812-a272-44f2-af93-c023ebaeed0d` no PixelLab), recortada pelos pixels (58×51).
- O tipo de peça 192, com o bloqueio e a luz, na migração `20270311000000_pixellab_cottage`.

## Requisitos

- **RF-01:** O tipo de peça 192 é `pixellab_cottage`, "Casa PixelLab (teste)", com 1 variante, na categoria Casas (1).
- **RF-02:** O bloqueio padrão (variante 0) é o retângulo fechado de (−26, −2) a (26, −12) em volta do pé, e a luz fica no meio da janela, em (8, −14), com raio 6 e a cor `ffcf70` das janelas das outras casas.

## Critérios de aceite

- [ ] A ferramenta Peças do F2 mostra a Casa PixelLab (teste) na categoria Casas.
- [ ] O Domador para no pé da casa e passa atrás dela.
- [ ] À noite, a janela acende.
- [x] `GET /v1/catalog` traz o tipo 192, o bloqueio e a luz dele.
