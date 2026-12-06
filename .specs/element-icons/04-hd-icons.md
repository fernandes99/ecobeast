# 04. Os ícones em alta e a pílula nova

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [03-small-icons](03-small-icons.md)

## Contexto

Em 2026-12-04, o dono mandou um print da tela Ecobeasts e pediu: "Consegue ajustar os ícones dos elementos? Eles estão péssimos...".

A pixel art de 32 e 40 px saía da arte grande do dono pela redução por área. O anel quase preto ficava grosso, o desenho do meio ficava minúsculo e, com a tela do celular sem escala inteira, o ícone ficava quadriculado ao lado do texto e dos rostos lisos. Na prévia, o dono escolheu a arte em alta, com o filtro suave e um pouco maior que a pílula. A borda da pílula e o anel do ícone ficam na cor do Elemento, mais escura (a versão F da prévia).

## Requisitos

- **RF-01:** `client/assets/ui/elements/<slug>/icon_hd.png` existe para os 15 Elementos, com 96×96 px. Ele é recortado pelo `make_icons.py` das imagens do dono em `source/`, da fileira ou da imagem grande, como na [01](01-icons.md), e reduzido pelo Lanczos. O anel escuro de fora vira a cor do Elemento (`elements.color_hex`, copiada no script) vezes 0,55. A borda do anel tem 17% do raio na fileira e 6% na imagem grande, e entram nela os pixels com brilho abaixo de 55, em degradê até 20. O `.import` vem com os mipmaps ligados.
- **RF-02:** O `ElementIcon` mostra o `icon_hd.png` em qualquer tamanho, com o filtro "Linear com mipmaps" (`snap` desligado no `PixelArtRect`). Saem o `icon.png`, o `icon_small.png`, a escolha entre 40 e 32 e o `filter_for`. Quem põe o ícone num botão (o F1 e o seletor de espécie do F2) usa o mesmo filtro.
- **RF-03:** A pílula de Elemento (`ElementBadge`) mostra o ícone com 40 px, um pouco maior que a pílula de 32 px de altura, centrado na altura dela e saindo 4 px em cima e em baixo, encostado na ponta da esquerda. Ela ganha uma borda de 2 px na cor do Elemento vezes 0,55. A altura da pílula não muda com o ícone maior.

## Critérios de aceite

- [ ] As pílulas da tela Ecobeasts, da luta e do Santuário mostram o ícone liso, com o anel e a borda na cor escura do Elemento.
- [ ] As Técnicas da luta, o balão do log, o filtro do Santuário, a Batalha e o F1 mostram o ícone em alta, sem quadriculado.
