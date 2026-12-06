# 23. O rodapé das telas azuis

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [20-ecobeasts-screen](20-ecobeasts-screen.md) e [22-shop-screen](22-shop-screen.md)

## Contexto

Em 2026-12-06, o dono mandou o recorte de um rodapé do Figma (arquivo "Ecobeast Brainstorm", nó `180:641`) e os estilos do botão, e pediu: "Na tela dos ecobeast e loja, eu quero que siga esse padrão no footer: Tenha esse botão de voltar, e a possibilidade de inserir +2 botões ao lado com esse mesmo estilo."

A conta do Figma ligada ao Claude não tem acesso ao arquivo. As medidas saíram do recorte, que está em 1:1 com o frame de 720, e do painel de estilos que ele mandou.

## Requisitos

- **RF-01 (a faixa):** presa ao pé da tela, de ponta a ponta, na cor `HUD_FOOTER` (`#042A56`), com os cantos de cima de 24. Ela tem 21 px acima dos botões e 20 px abaixo, mais a área segura de baixo.
- **RF-02 (o botão):** 64 px de altura com cantos 16 e o miolo `HUD_BUTTON` (`#104BAB`). O contorno de 4 px por dentro é um degradê do branco a 30% no alto até sumir embaixo. A sombra com spread de 4 px é o aro sólido `HUD_BUTTON_EDGE` (`#04173F`) por fora. Apertado, o miolo escurece.
- **RF-03 (o Voltar):** o botão quadrado na esquerda, a 28 px da borda, com a seta de haste `HUD_ARROW` (`#C4E8FB`), desenhada por código. Ele faz o que o Voltar do topo fazia, e o Voltar do topo sai.
- **RF-04 (os outros botões):** até 2, alinhados à direita, a 28 px da borda e 16 px um do outro, com 203 px de largura (crescem se o nome não couber) e o nome em Nunito Black 30 branco.
- **RF-05 (a tela Ecobeasts):** o Voltar, o Santuário e o Bestiário. Os botões antigos de ícone e nome saem.
- **RF-06 (a Loja):** o Voltar e a Mochila.
- **RF-07:** o conteúdo da tela termina 16 px acima da faixa; a grade da Loja rola até ali.

## Critérios de aceite

- [x] O rodapé fica como o recorte do Figma, nas duas telas (conferido na captura com os dados reais).
- [ ] O dono confere no celular.

## Como ficou

- O componente é o `HudFooter` (`ui/components/hud_footer.gd`): `back` é o Voltar, e `add_button(texto)` põe um botão à direita e devolve o `Button` (mais de 2 é erro). O estilo do botão é o `HudFooter.style_button`, com o `HudStyleBox` (o contorno de fora `HUD_BUTTON_EDGE`, o aro com o degradê e o miolo).
- As cores novas estão em `UiPalette`: `HUD_FOOTER`, `HUD_BUTTON`, `HUD_BUTTON_EDGE` e `HUD_ARROW`.
- Na tela Ecobeasts, o espaço do rodapé é o `FooterSpace` da coluna, com a altura da faixa mais 16 px; o `TeamScreen._fit` desconta essa altura.

## Arquivos

- `client/ui/components/hud_footer.gd` (novo).
- `client/ui/theme/palette.gd`: as 4 cores.
- `client/screens/team/team_screen.gd` e `.tscn`: o rodapé novo, sem o Voltar do topo.
- `client/screens/shop/shop_screen.gd`: o rodapé novo, sem o Voltar do topo.
