# 25. A Mochila azul

- **Status:** concluída (falta o dono conferir no jogo)
- **Depende de:** [22-shop-screen](22-shop-screen.md) (o cartão, o detalhe e as pílulas) e [23-blue-footer](23-blue-footer.md) (o rodapé)
- **Prévia:** [mockups/bag-screen.png](mockups/bag-screen.png)

## Contexto

Em 2026-12-06, o dono pediu: "Vamos deixar agora a mochila com a interface melhor e seguindo esse padrão. Busque referencias para melhorar a interface da mochila". As referências de inventário de jogo mobile repetem a grade de quadrados com o ícone e a quantidade, o filtro por categoria e o detalhe ao tocar, com o botão de ação; alguns jogos de criaturas mostram a equipe dentro da Mochila. Entre três caminhos (igual à Loja, a equipe fixa no topo, ou a lista azul), o dono escolheu o igual à Loja e aprovou a prévia ("Pode aplicar").

Antes, a Mochila era uma lista com títulos de categoria, no tema escuro antigo, aberta como aba dentro do Hub, e o Usar abria um painel com a equipe.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| A Mochila segue a Loja: a grade de 3 colunas, as pílulas e o detalhe ao tocar | "Vai com o 1, manda a prévia." |

## Escolhas de Claude (_a revisar_)

- **O topo** repete a Loja, com as moedas à direita, para a Loja do rodapé não ser surpresa.
- **A escolha do Ecobeast** fica dentro do próprio detalhe: o Usar troca o conteúdo pelos cartões da tela Ecobeasts (`TeamRow`), com o rosto, as estrelas, os Elementos e o HP. Depois de usar, o detalhe volta com a mensagem e o "Você tem N" novo.
- **A categoria Missão** ganha o roxo `#A673FF`.
- **O botão Loja do rodapé** volta para a Loja quando a Mochila foi aberta por ela, para não empilhar uma tela sobre a outra.

## Requisitos

- **RF-01 (a navegação):** a aba Mochila da barra do Hub abre a tela por cima do Hub (`"push"` em `HubScreen.TABS`), como a Loja e a tela Ecobeasts; o modo de aba (`in_tab`) sai. Explorar, a sala de um prédio, a Liga e a Loja continuam abrindo a mesma tela.
- **RF-02 (o topo):** o fundo em degradê de `HUD_NAVY_DEEP` para `HUD_NAVY`, o título "Mochila" no meio e a pílula das moedas à direita, como na Loja.
- **RF-03 (o filtro):** as pílulas Todos e uma por categoria que o Domador tem, com a bolinha na cor da categoria (`UiPalette.SHOP_CATEGORY_COLORS`).
- **RF-04 (a grade):** 3 colunas de `BagItemCard`, na ordem do catálogo: o cartão da Loja (o aro e o degradê da cor da categoria, o ícone de 128 sobre o brilho e o nome em até 2 linhas), com a pílula escura do "×N" embaixo no lugar do preço; um item de missão tem a chave no canto ([item-icons 05](../item-icons/05-quest-mark.md)). A grade rola até 16 px acima do rodapé.
- **RF-05 (o detalhe):** tocar num cartão abre o `BagItemPanel`: o ícone num quadro com o brilho da categoria, a etiqueta da categoria, o nome, a descrição e o "Você tem N". Um item de Cura tem o Fechar e o Usar dourado; os outros só o Fechar, com uma linha dizendo onde servem (a Esfera "Só dá para usar numa luta.", o de Missão "Serve para uma missão.").
- **RF-06 (usar):** o Usar troca o conteúdo do detalhe por "Usar <item> em:" e os cartões da equipe (`TeamRow`), com o Voltar. Tocar num Ecobeast chama `Session.use_item`; enquanto espera, nada mais responde. Com sucesso, o detalhe volta com "<item> usado em <nome>." em verde e a quantidade nova (com 0, o Usar se apaga); com erro, a mensagem do servidor em vermelho, na escolha.
- **RF-07 (vazia):** sem nenhum item, as pílulas somem e a tela mostra a mochila num círculo, "A Mochila está vazia" e "Esferas e Tônicos comprados na Loja aparecem aqui."
- **RF-08 (o rodapé):** o `HudFooter` com o Voltar e a Loja.
- **RF-09 (o voltar):** o Voltar do aparelho sai da escolha para o detalhe, fecha o detalhe e, por fim, volta à tela de antes.

## Critérios de aceite

- [x] A tela fica como a prévia, com os dados reais (conferido na captura).
- [ ] O dono confere no celular, usando um Tônico.

## Como ficou

- A tela é `screens/bag/bag_screen.gd`, montada por código; o cartão é o `BagItemCard`, e o detalhe com a escolha é o `BagItemPanel`.
- `Router.previous_id()` diz qual tela está embaixo; a Loja do rodapé volta quando é a `shop`.
- O `BagTargetPanel` saiu. O `BagItemRow` continua na Mochila da luta, e o `BagTargetRow` na troca do Santuário.
