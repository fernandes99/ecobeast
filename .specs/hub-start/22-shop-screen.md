# 22. A Loja nova

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [18-blue-hud](18-blue-hud.md) (a paleta azul) e [20-ecobeasts-screen](20-ecobeasts-screen.md) (o topo, o Voltar e os cartões)
- **Substitui:** a folha creme da [16-figma-shop](16-figma-shop.md)
- **Prévia:** [mockups/shop-screen.png](mockups/shop-screen.png)

## Contexto

Em 2026-12-05, depois da tela Ecobeasts, o dono mandou dois exemplos de loja de jogo mobile e pediu a Loja "seguindo o mesmo padrão de design do hub e a tela de ecobeast". Os exemplos têm o topo com as moedas, um banner grande de oferta, o filtro em pílulas e a grade de cartões com o ícone grande e o preço. Bolas, "Revive" e "Ultra Bola" dos exemplos não entram: a Loja usa os itens e os ícones do Ecobeast.

Hoje há 6 itens à venda, em duas categorias: Esferas (Esfera de Vínculo, Reforçada e Suprema) e Cura (Tônico Leve, Tônico Forte e Bálsamo Puro).

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| O banner mostra um item em destaque, sem oferta | "Será um banner de destaque que vai mostrar alguma oferta no futuro, mas hoje não vamos ter nenhuma oferta ainda, é só um banner de destaque por enquanto." |
| O detalhe tem um contador para comprar mais de um | "eu quero facilitar para comprar +1 de um item, coloca um contador no modal" |

## Escolhas de Claude (_a revisar_)

- **O item do destaque** muda a cada dia: o número do dia (desde 1970, pelo relógio do aparelho) escolhe um dos itens à venda que o Domador pode comprar, na ordem do catálogo. É só exibição, no cliente; quando houver ofertas, elas ocupam o mesmo banner.
- **3 colunas**, e não 4: com 6 itens, a grade fica em 2 linhas cheias e os ícones ficam em 128 px (4× o desenho de 32).
- **A cor da categoria** (o contorno, o brilho do ícone e o fundo do cartão): Esferas em turquesa (`#2FC4D8`), Cura em vermelho (`#E5545A`). Uma categoria nova sem cor usa `HUD_BLUE_BRIGHT`.
- **O "×N"** no canto do cartão mostra quantos o Domador já tem; some quando é 0.
- **O botão Mochila** no rodapé abre a Mochila, no lugar do rodapé da tela Ecobeasts.
- **O Comprar** continua no detalhe (tocar no cartão), sem botão no cartão, para a compra não sair por um toque sem querer. O Comprar dourado do banner abre o mesmo detalhe.

## Requisitos

### A navegação

- **RF-01:** o botão Loja da barra do Hub abre a tela por cima do Hub (`Router.push(&"shop")`, com a chave `push` em `HubScreen.TABS`), como a tela Ecobeasts. O modo de aba (`in_tab`), a folha creme e a Home desfocada saem.
- **RF-02:** a tela sempre tem o Voltar, e o Voltar do aparelho também volta (ou fecha o detalhe, se ele estiver aberto). A Loja aberta por uma construção de Explorar é a mesma tela.

### O topo

- **RF-03:** como na tela Ecobeasts: o título "Loja" em Nunito Black 44 `HUD_ICE` no meio e, à direita, a pílula das moedas (a moeda e o saldo), com a borda `HUD_BLUE_BRIGHT` e o miolo `HUD_COIN_FILL`.
- **RF-04:** o fundo é o degradê de `HUD_NAVY_DEEP`, no alto, para `HUD_NAVY`, embaixo.

### O destaque

- **RF-05:** um cartão de 656 × 300, cantos de 32, com a borda `HUD_GOLD` e um brilho dourado leve, e o degradê azul do destaque da tela Ecobeasts.
- **RF-06:** na esquerda, o ícone do item em 160 px (5× o desenho de 32, nítido), sobre raios claros e um brilho na cor da categoria, com algumas faíscas.
- **RF-07:** na direita, a etiqueta dourada "DESTAQUE", o nome em Nunito Black 42, a descrição em `HUD_DIM` e o botão dourado com a moeda e o preço, que abre o detalhe do item.

### O filtro

- **RF-08:** pílulas de 56 px lado a lado: a Todos e uma por categoria com item à venda, com a bolinha da cor da categoria. A aberta fica em `HUD_BLUE_BRIGHT` com brilho; as outras em `HUD_BLUE_DISC` com o texto `HUD_DIM`.

### A grade

- **RF-09:** 3 colunas a 16 px uma da outra. O cartão tem 320 de altura, cantos de 26, o contorno na cor da categoria, o contorno `HUD_NAVY_DEEP` por fora e o degrau escuro embaixo, como os cartões da tela Ecobeasts.
- **RF-10:** o fundo do cartão é um degradê da cor da categoria (a cerca de 42%) para `HUD_NAVY`. O ícone fica em 128 px sobre um brilho redondo da cor da categoria.
- **RF-11:** embaixo do ícone, o nome em até 2 linhas, centralizado, e a pílula escura do preço com a moeda. Sem moedas para o item, o preço fica em `HUD_DOWN`.
- **RF-12:** a grade rola entre o filtro e o rodapé, com um degradê para o fundo no fim. Em telas baixas (1280), o destaque fica e a grade rola.

### O detalhe

- **RF-13:** tocar no cartão (ou no Comprar do destaque) escurece a tela e abre o detalhe por cima, com a borda na cor da categoria:
  - o ícone em 160 px num quadro escuro com o brilho da categoria;
  - a etiqueta da categoria, o nome, a descrição e o "Você tem N";
  - o contador: o "−", a quantidade e o "+", em botões de 64 px no estilo do Voltar;
  - o Fechar (no estilo do Voltar) e o Comprar dourado com a moeda e o preço total (o preço × a quantidade).
- **RF-14 (o contador):** começa em 1 a cada item aberto. O "−" para em 1, e o "+" para em 99 ou no que as moedas pagam (o que vier antes); o botão parado fica apagado. Segurar o "+" ou o "−" repete o toque. Sem moedas nem para 1, o contador fica em 1 e o Comprar apagado.
- **RF-14a (a compra):** o Comprar manda a quantidade numa chamada só. Depois, o detalhe mostra "Item comprado!" (1) ou "N itens comprados!" em verde, ou o erro em `HUD_DOWN`, e continua aberto, com o contador de volta a 1 (ou no máximo que as moedas pagam, se for menos). O saldo do topo, o "Você tem N" e o "×N" do cartão se atualizam.

### O rodapé

- **RF-15:** o rodapé da [23-blue-footer](23-blue-footer.md), com o Voltar e a Mochila, que abre a Mochila. (Antes da fase 23, o Voltar ficava no topo e a Mochila era um botão de 84 px.)

### As regras

- **RF-16:** o preço e as insígnias pedidas não mudam, e o servidor continua decidindo a compra.
- **RF-17 (o servidor):** o `POST /v1/me/shop/buy` ganha o campo opcional `quantity`, inteiro de 1 a 99 (sem ele, 1). O servidor cobra o preço × a quantidade, numa transação, e soma a quantidade na Mochila. Sem moedas para o total, recusa com o erro de hoje, sem comprar nenhum. Fora de 1 a 99, responde 400.

## Fora do escopo

- Ofertas de verdade (pacotes, desconto, prazo): pedem regra no servidor e vêm numa fase própria, no mesmo banner.
- Uma segunda moeda (cristais, premium).
- O Refúgio e a Mochila como telas novas.

## Critérios de aceite

- [x] O dono aprova a prévia.
- [ ] O botão Loja do Hub abre a tela nova, e o Voltar volta para a Home.
- [x] A tela fica como a prévia, com os itens e o saldo reais.
- [ ] O filtro, o detalhe e a compra funcionam, e o saldo e o "×N" se atualizam.
- [ ] O contador compra N de uma vez, cobra N × o preço e não passa do que as moedas pagam.
- [x] Os e2e da Loja cobrem a `quantity` (o padrão 1, N, sem moedas para o total e fora de 1 a 99).
- [ ] A Loja de uma construção de Explorar abre a mesma tela.
- [ ] O dono confere no celular.

## Como ficou

- A tela é montada por código, como a tela Ecobeasts. O cartão, o destaque e o detalhe usam o `HudStyleBox` pelo `ShopStyle.card_box`: o contorno `HUD_NAVY_DEEP`, o aro na cor (a da categoria, ou `HUD_GOLD` no destaque), o degradê e o degrau embaixo.
- As moedas da Home, que abriam a aba da Loja, também abrem a tela nova.
- O "−" e o "+" do contador são desenhados por código, porque a Nunito não tem o sinal de menos. O contador para de repetir quando chega ao limite.
- A grade rola sem a barra de rolagem à vista, com uma folga de 4 px dos lados e 12 px embaixo para o contorno e o degrau dos cartões não serem cortados.
- O servidor valida a `quantity` com uma regra só (`IsIn` de 1 a 99), para a mensagem "A quantidade vai de 1 a 99." não sair repetida.
- **Conferido:** os 23 e2e da Loja; os scripts compilam sem aviso novo; a tela renderizada com o catálogo e o jogador reais, em 720 × 1560 e em 720 × 1280 (a grade rola), com o detalhe aberto e o contador em 2. A compra pelo toque não foi feita no teste, para não gastar moedas da conta.

## Arquivos

- `client/screens/shop/shop_screen.gd` e `.tscn`: o topo, o destaque, o filtro, a grade e o rodapé.
- `client/screens/shop/shop_item_card.gd`: o cartão novo.
- `client/screens/shop/shop_item_panel.gd`: o detalhe azul, com o contador.
- `client/core/autoload/session.gd`, `client/core/services/game_service.gd` e `api_game_service.gd`: `buy_item(item_id, quantity)`.
- `server/src/inventory/inventory.dto.ts`, `inventory.service.ts` e `server/test/shop.e2e-spec.ts`: a `quantity`.
- `client/screens/shop/shop_feature.gd` (novo): o destaque.
- `client/screens/shop/shop_style.gd` (novo): as peças comuns (o botão azul, o dourado, o cartão com o aro na cor, a moeda e a cor da categoria).
- `client/ui/theme/palette.gd`: as cores das categorias.
- `client/screens/hub/hub_screen.gd`: o botão Loja e as moedas da Home passam a abrir a tela; a aba `sheet` sai.
- `client/ui/components/backdrop_blur.gdshader`: apagado (só a folha creme usava).
