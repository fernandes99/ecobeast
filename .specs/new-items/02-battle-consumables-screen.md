# 02. Os consumíveis da luta no jogo

- **Status:** feita; falta o dono conferir no jogo
- **Depende de:** [01-battle-consumables](01-battle-consumables.md)

## Contexto

Com a 01, o servidor aceita os 7 consumíveis. Esta fase os põe na Mochila da luta e na Mochila do Hub, com a escolha de alvo que cada um pede, e dá ao F5 o "Dar item" para o dono conferir tudo antes de os itens terem origem.

## Escopo

- A Mochila da luta (`screens/board_battle/`) e a do Hub, com as categorias novas.
- Os ícones dos 7 itens e a cor das 4 categorias.
- O botão "Dar item" no F5.

## Fora do escopo

- A Loja: os itens não têm `price`.

## Requisitos

- **RF-01 (a prévia):** antes de aplicar, Claude manda ao dono a prévia renderizada da Mochila com as categorias novas e das escolhas de alvo, e só aplica depois do ok.
- **RF-02 (os ícones):** os 7 ícones gerados no PixelLab em 32×32, no padrão do `item-icons`, com o dono escolhendo os candidatos (o custo em gerações é dito antes de gerar).
- **RF-03 (as escolhas de alvo):**
  - o Sopro de Volta lista só os caídos; os outros itens de cura, só quem está de pé;
  - o Néctar pede o Ecobeast e depois a Técnica, com o PP de cada uma;
  - os Pós, quem está no tabuleiro do lado do jogador, com "1/3" do item usado nele;
  - o Apito Manso, um selvagem no tabuleiro, como a Fruta;
  - a Fumaça de Fuga sai da luta direto, sem alvo.
- **RF-04 (o que se vê na luta):** o histórico mostra cada uso ("Ruvak ficou mais forte! (+10%)", "O selvagem se acalmou.", "Você fugiu com a fumaça!"), e o Ecobeast acalmado mostra um ícone de nota sobre a cabeça até a vez dele passar.
- **RF-05 (fora da luta):** a Mochila do Hub usa o Tônico Total, o Sopro de Volta e o Néctar; os itens de Luta aparecem com "Só na luta".
- **RF-06 (o F5):** "Dar item" abre a lista de todos os itens do catálogo, com a quantidade (1, 5 ou 10), e chama a rota de debug.

## Critérios de aceite

- [x] O dono aprovou a prévia e escolheu os ícones.
- [ ] Os 7 itens funcionam na luta selvagem, e a Fumaça e o Apito ficam apagados contra Domador.
- [ ] O Sopro de Volta levanta um Ecobeast caído pela Mochila do Hub.
- [ ] O F5 dá qualquer item.
- [ ] O jogo abre sem erro de script.
- [ ] O dono confere no jogo.

## Como ficou

- A Mochila da luta (`battle_items_panel.gd`) escolhe o alvo pelo item: o Sopro só nos caídos, o Pó só nos que estão em campo, o Néctar abre a lista das Técnicas com o PP, e o Apito pede tocar no inimigo do tabuleiro.
- Contra um Domador, a Fumaça e o Apito somem da lista em vez de ficarem apagados.
- Na Mochila do Hub, os itens de Luta mostram "Só dá para usar numa luta." no lugar de "Só na luta".
- O "Dar item" do F5 virou a aba Itens, com a lista de todos os itens e os botões 1, 5 e 10.
- O ícone do Apito nos estados é uma nota musical. Os 31 ícones saíram de 2 gerações do PixelLab (20 gerações, 4 candidatos por item, com 8 ícones atuais de referência e até 16 cores), escolhidos pelo dono em 2026-12-11, acabados pelo `tidy.py` e marcados `ecobeast-item-icons` no PixelLab.
