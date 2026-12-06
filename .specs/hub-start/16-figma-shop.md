# 16. A Loja do Figma

- **Status:** substituída pela [22-shop-screen](22-shop-screen.md) (a Loja azul)
- **Depende de:** [14-tab-pages](14-tab-pages.md), [15-figma-hud-v2](15-figma-hud-v2.md)

## Contexto

Em 2026-12-05, o dono desenhou a Loja no Figma (frame `STORE-HUD`, nó `148:820`, a captura em `art-source/figma-hud/shop-hud.png`). Ela troca a Loja da fase 14, que tinha o título, os cartões em lista e o Comprar em cada cartão.

No Figma, a Loja é uma folha creme por cima da Home desfocada:

- não tem o título;
- as moedas ficam em cima da linha da folha;
- os itens ficam numa grade de 4 colunas;
- o filtro tem a pílula Todos.

O frame tem 720 × 1560, com as medidas valendo 1:1.

## A paleta

A Loja usa as 5 cores da fase 15 e mais duas do Figma, no `UiPalette`:

| Cor | Nome | Uso |
| --- | --- | --- |
| `#6B5F4E` | `HUD_INK` | Os textos da Loja (o filtro, o nome e o preço do item) |
| `#DFCFB9` | `HUD_PILL` | As pílulas do filtro e o botão Fechar |

## Requisitos

- **RF-01 (a folha):**
  - Com a Loja aberta na barra, a Home fica atrás, desfocada, sem o topo, a equipe e os atalhos.
  - A folha creme começa a 27,4% da altura da tela (428 px no frame), com o filete marrom de 8 px na borda de cima. Ela desce até o fim da tela, e a barra de abas fica por cima dela, sem o filete nem o fundo próprio.
  - A pílula das moedas (`HubCoins`) fica em tamanho 1,475× e centralizada, em cima do filete.
- **RF-02 (o painel):**
  - O painel `#F3E7D7`, de cantos 24, fica 62 px abaixo do filete, a 24 px das bordas, e termina 32 px acima do painel da barra de abas.
  - O filtro são pílulas de 48 px, uma ao lado da outra e a 13 px entre si: a Todos e uma por categoria com item à venda.
    - A pílula aberta fica inteira, e as outras a 50%.
  - Embaixo, a grade de 4 colunas rola, com o degradê para o painel nos últimos 78 px.
- **RF-03 (o cartão do item):**
  - O cartão creme tem 148 × 218, cantos 24, e fica a 12 px dos vizinhos.
  - Em cima, o quadro `#F3E7D7` de 116 × 94 com o ícone do item em 64 px, o dobro do desenho de 32 px. O Figma tem 54 px, mas a pixel art só fica nítida em múltiplos inteiros.
  - Embaixo, o nome do item em até 2 linhas e o preço com a moeda, centralizados.
  - Sem moedas para o item, o preço fica vermelho.
- **RF-04 (comprar):**
  - O Figma não tem o Comprar. Tocar no cartão abre o detalhe do item por cima da Loja, com:
    - o ícone em 96 px;
    - o nome, a descrição e o "Você tem N";
    - o Fechar e o Comprar dourado com o preço.
  - A compra mostra o "Item comprado!" ou o erro no próprio detalhe, que continua aberto para comprar de novo.
  - O Voltar do aparelho fecha o detalhe.
- **RF-05 (fora do Hub):**
  - A Loja aberta por uma construção de Explorar não tem a Home atrás. A folha começa logo abaixo da área segura (60 px), com o creme do painel em cima, e o Voltar fica embaixo da folha, no lugar da barra.
- **RF-06 (as regras):** As regras de antes não mudam: o preço, as insígnias pedidas e a compra pelo servidor.

## Critérios de aceite

- [ ] O dono vê a prévia da Loja ao lado do Figma e aprova.
- [ ] O dono confere no celular.
