# 32. A faixa dos recursos no topo da Home e os ícones em pixel art

- **Status:** aplicada em 2026-12-11; falta o dono conferir no celular
- **Depende de:** [31-home-showcase](31-home-showcase.md) (o topo de hoje), [energy/02](../energy/02-energy-hud.md) (a energia na Home) e [premium-currency/02](../premium-currency/02-pearl-hud.md) (as Pérolas na Home)
- **Prévias:** [mockups/top-resources.png](mockups/top-resources.png) (a Home aprovada) e [mockups/top-resources-clock.png](mockups/top-resources-clock.png) (os jeitos do relógio da energia: aba, na linha, pílula e duas linhas)

## Contexto

Em 2026-12-11, com as Pérolas e a energia na Home, o dono pediu: "eu gostaria de melhorar a interface no hub, acredito que onde a energia esta mostrando ficou bem ruim a posição". A energia ficava solta embaixo das moedas, entre o cartão da missão e o pergaminho, e a barra de XP passava por baixo das moedas.

Claude mostrou três caminhos (A, uma faixa com os recursos no alto; B, a energia na fila das moedas; C, a energia como selo no Explorar). O dono gostou da posição da A, mas não do visual, e foi escolhendo nas prévias seguintes até a versão final. Depois, ele mandou os ícones novos em pixel art (Refúgio, Loja, Mochila, Ecobeasts e a moeda) e pediu também as espadas e o presente da folha anterior.

## Decisões do dono

| Decisão | Motivo |
| --- | --- |
| Os recursos ficam numa faixa no alto da tela, e o perfil desce para baixo dela | "Gostei da posição da recomendação" |
| Cada parte é uma cápsula escura, sem borda, com o ícone grande saindo pela esquerda | Ele escolheu a A3 e pediu "remover a borda branca" |
| As moedas e as Pérolas ficam juntas numa cápsula só, com um "+" redondo dourado, com o sinal centralizado | "deixar a perola e o gold juntos e o sinal de + assim (só que o simbolo tem que estar centralizado)" |
| O relógio da energia fica na mesma linha, dentro da cápsula, só com o tempo ("06:12") | "coloca apenas o texto de do tempo 06:12, não precisa falar '+1', pode usar a versão 2. na mesma linha" |
| Os ícones da moeda, da Loja, do Refúgio, dos Ecobeasts, da Mochila, da Batalha e o do baú viram os de pixel art dele | "faça uma prévia trocando os ícones", "troque também das espadas" e "troque o ícone de bau pelo ícone de presente" |
| O pergaminho das Missões e o mapa do Explorar também viram os dele | "Atualize depois o ícone de missão e de explorar com esses aqui", com os dois ícones |

## Escolhas de Claude (_a revisar_; ao mudar uma, atualize aqui)

| Escolha | Motivo |
| --- | --- |
| A moeda nova vale em todo o jogo (Home, Loja e Perfil), e não só na Home | Duas moedas diferentes no jogo confundem. O dono não respondeu à pergunta e disse "pode aplicar" |
| O "+" da energia abre o painel da energia, o mesmo de tocar nela | É lá que fica a recarga com Pérolas ([energy/03](../energy/03-energy-refill.md)) |
| O "+" do dinheiro abre os pacotes de Pérolas (`PearlPacksPanel`) por cima da Home; tocar nas moedas abre a Loja, e nas Pérolas, a Loja no filtro Pérolas | As moedas não se compram. Tocar nos números continua fazendo o que fazia |
| A fileira dos efeitos do Domador (`TamerEffectsRow`) desce para baixo do cartão da missão, alinhada à esquerda | Embaixo das moedas, ela ficaria por cima do nome do Domador |
| A cápsula da energia tem a largura do conteúdo: cresce com o relógio e encolhe com a energia cheia | Sem o relógio, ela ficaria com um buraco antes do "+" |
| Os ícones novos entram com o sufixo `_pixel`, sem apagar os antigos. As telas que usavam os antigos das abas (Mochila, Refúgio, Explorar, Missões, Perfil e Batalha) continuam com eles | O pedido foi a Home. Trocar as outras telas é outra conversa com o dono |

## Requisitos

As medidas são da tela de 720 × 1280 do Godot, somadas à área segura.

- **RF-01 (a faixa):**
  - A faixa fica a 22 px do alto, com cápsulas de 44 px de altura: o fundo `HUD_NAVY_DEEP` a 72%, cantos de 22 e sem borda.
  - Na esquerda, a 34 px da borda, fica a cápsula da energia. Na direita, a do dinheiro, seguida da engrenagem de hoje, com o botão a 22 px da borda e o desenho a 30.
  - O ícone de cada cápsula tem 52 px e sai 16 px pela esquerda dela.
  - Os números são brancos, em Figtree ExtraBold de 24 px, com contorno `HUD_NAVY_DEEP` de 4 px.
- **RF-02 (a energia):**
  - A cápsula mostra o raio, o "7/10" (ou só o número acima do máximo) e, abaixo do máximo, o tempo até o próximo ponto ("06:12"), em `HUD_GEAR` de 15 px, 10 px depois do número.
  - O "+" fica na ponta direita.
  - Tocar em qualquer parte dela abre o `EnergyPanel`, como hoje. O relógio e o pedido do jogador ao zerar continuam os da [energy/02](../energy/02-energy-hud.md).
- **RF-03 (o dinheiro):**
  - Uma cápsula só, com a moeda, o número das moedas, a Pérola (34 px, dentro da cápsula, 22 px depois do número), o número das Pérolas e o "+" na ponta.
  - A largura acompanha os números.
  - Tocar nas moedas abre a Loja; nas Pérolas, a Loja no filtro Pérolas; e no "+", o `PearlPacksPanel` por cima da Home, que se fecha no voltar.
- **RF-04 (o "+"):** um círculo de 32 px `HUD_GOLD`, com a borda `HUD_COIN_EDGE` de 2 px, e a cruz `HUD_BROWN` desenhada com duas barras de 14 × 4, centrada no círculo. Apertado, ele escurece, como os outros botões da Home.
- **RF-05 (o perfil):** o avatar, o nome, a barra de XP e o texto do XP de hoje (RF-07 da [fase 31](31-home-showcase.md)) descem para 18 px abaixo da faixa, a 44 px da esquerda. A barra de XP vai até 40 px da direita, sem dividir a linha com as moedas.
- **RF-06 (o que desce):** o cartão da missão fica 28 px abaixo do perfil, e a fileira dos efeitos do Domador logo embaixo dele. O pergaminho e o presente continuam embaixo da engrenagem, abaixo do perfil.
- **RF-07 (os ícones):** os ícones do dono ficam em `client/assets/ui/hud_icons/`, em PNG transparente de 200 × 200:
  - novos: `coin_pixel.png`, `tab_shop_pixel.png`, `tab_refuge_pixel.png`, `tab_team_pixel.png`, `tab_bag_pixel.png`, `scroll_pixel.png` e `map_pixel.png`;
  - que já estavam no projeto: `swords_pixel.png` e `gift.png`.
  - Na Home, os ladrilhos usam os `tab_*_pixel`, a Batalha usa o `swords_pixel` o atalho das Recompensas usa o `gift`, o atalho das Missões e o cartão da missão usam o `scroll_pixel`, e o Explorar usa o `map_pixel`. A moeda é a `coin_pixel` na Home, na Loja e no Perfil.
- **RF-08 (o que sai):** a `HubCoinPill` e o lugar antigo da energia, embaixo das moedas. A `HubCoins`, que já não tinha uso, é apagada.

## Na aplicação

- As cápsulas são filhas da `HubCapsule` (`screens/hub/hub_capsule.gd`), que monta o fundo e o "+" no `_build_capsule()`, chamado no começo do `_init` de cada filha: o `_init` da base não rodava sozinho.
- O relógio da energia ocupa sempre a largura de "00:00", para a cápsula não tremer a cada segundo.
- O círculo do "+" e o aro do avatar são desenhados com `draw_circle`, e não com o `StyleBoxFlat` de cantos de meio lado, que deixava um pixel mais claro na borda nos pontos de 90° (o dono viu no celular).
- A Batalha da Home usa o `swords_pixel`. O Perfil, a tela de Batalha e o desafio de Explorar seguem com o `swords.png`, como as abas antigas nas outras telas. Do mesmo jeito, a tela de Missões e o menu do Explorar seguem com o `scroll.png` e o `map.png`.

## Critérios de aceite

- [ ] A Home mostra a faixa como na [prévia](mockups/top-resources.png), com a energia abaixo e no máximo.
- [ ] O relógio conta e some quando a energia enche.
- [ ] O "+" da energia abre o painel da energia, e o do dinheiro abre os pacotes de Pérolas, que se fecham no voltar.
- [ ] Tocar nas moedas abre a Loja, e nas Pérolas, a Loja no filtro Pérolas.
- [ ] Os ícones novos aparecem nos ladrilhos, na Batalha, no presente, no pergaminho, no cartão da missão, no Explorar e na moeda da Home, da Loja e do Perfil.
- [ ] A chegada de um jogador novo continua escondendo o topo e mostrando-o no fim.
- [ ] O dono confere no celular.
