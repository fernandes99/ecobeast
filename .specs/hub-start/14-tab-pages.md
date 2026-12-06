# 14. As abas do Hub na linguagem do protótipo do Figma

- **Status:** substituída pelas telas azuis: a [20-ecobeasts-screen](20-ecobeasts-screen.md), a [22-shop-screen](22-shop-screen.md), a [25-bag-screen](25-bag-screen.md) e a [26-refuge-screen](26-refuge-screen.md)
- **Depende de:** [13-figma-hud](13-figma-hud.md)
- **Cores:** desde a [15-figma-hud-v2](15-figma-hud-v2.md), na paleta curta dela (o marrom `#542710`, o escuro `#382F2A` e o dourado liso `#FFBA31`)

## Contexto

A Home ganhou a HUD do protótipo do Figma na fase 13: dourado de corte seco, marrom `#542710`, creme e textos creme com contorno marrom. As outras 4 abas da barra (Loja, Refúgio, Ecobeasts e Mochila) continuaram no tema escuro antigo, com cartões azul-marinho e botões azuis, e destoam da barra creme embaixo delas.

O Figma só tem a Home. Em 2026-12-05, o dono pediu para adaptar as outras telas e escolheu começar pelas abas do Hub, uma por vez e com prévia antes de aplicar (a regra de sempre da HUD).

## A linguagem comum

As 4 abas usam as mesmas peças, montadas por código no `HudPage` (`client/ui/theme/hud_page.gd`, novo), para a próxima aba só reaproveitar:

- **O fundo da página:** o creme do painel da barra (`#F3E7D7`). Na prévia da Loja, o dono preferiu ele (B) ao céu da parte do dia da Home (A).
- **O título:** em Nunito Black 44, marrom (`#542710`) e sem contorno, no meio do topo. O creme com contorno da Home sumia no fundo creme. A mensagem embaixo da lista também é marrom, ou vermelha no erro.
- **O cartão:** creme claro (`#FFF7F0`), com a borda marrom escura (`#542710`) de 3 px, 7 px embaixo (o degrau dos botões de jogo) e cantos de 24.
- **A pílula de aba:** a escolhida é dourada (`#FFBA31`), com o texto creme de contorno marrom. As outras são creme, com o texto marrom. As duas têm a borda marrom.
- **O botão de ação:** a pílula na cor da ação (o verde do Explorar para comprar), com a borda marrom, o degrau embaixo que some ao apertar e o texto creme de contorno marrom. Desligado, fica cinza.
- **Os textos dentro do cartão:** o nome em Nunito Black marrom (`#542710`), e o resto no cinza-marrom escuro (`#382F2A`).
- **O ícone num cartão:** fica num disco dourado com o miolo `#F3E7D7` (o fundo da aba aberta), como o avatar da Home.
- **O nível de um Ecobeast:** é o selo dourado no canto do rosto, o mesmo das bolinhas da equipe da Home, no lugar do "Nv. N".
- **A barra de HP:** o trilho `#F3E7D7` com a borda marrom e os números escuros; o preenchimento continua do verde ao laranja e ao vermelho.

## Requisitos

- **RF-01 (o HudPage):** O `HudPage` dá o fundo da página, o título, o cartão, a pílula de aba, o botão de ação e os estilos de texto. Nenhuma tela repete as cores: elas vêm de `UiPalette`.
- **RF-02 (a Loja, refeita na [16-figma-shop](16-figma-shop.md)):**
  - O topo tem o título "Loja" e a pílula das moedas da Home (`HubCoins`), sem o "+" fazer nada.
  - As categorias são pílulas de aba.
  - Cada item é um cartão: o ícone no disco dourado, o nome, a descrição, o preço com a moeda dourada da HUD, o "Você tem N" e o Comprar verde.
  - As regras não mudam: o que está à venda, o preço, o botão desligado sem moedas e a mensagem depois da compra.
- **RF-03 (o Refúgio):** Cada Ecobeast da equipe é um cartão com o rosto e o selo do nível, o nome, a barra de HP e o PP. O Curar todos é o botão de ação verde-água do Refúgio (`ACTION_COLORS.heal`), cinza com a equipe já curada. As regras não mudam, nem a pergunta da Liga antes de curar.
- **RF-04 (Ecobeasts e Mochila):** Seguem a mesma linguagem, uma por vez, cada uma com prévia antes.

## Critérios de aceite

- [x] O dono escolhe o fundo na prévia da Loja: o creme (B).
- [x] A Loja fica na linguagem nova, com as regras de antes.
- [x] O Refúgio também, depois da prévia.
- [ ] A tela Ecobeasts e a Mochila também, cada uma depois da prévia.
- [ ] O dono confere no celular.
