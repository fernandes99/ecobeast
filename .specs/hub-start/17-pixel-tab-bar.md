# 17. A barra de abas em pixel art

- **Status:** desfeita em 2026-12-05, a pedido do dono: a Home voltou à HUD da [15-figma-hud-v2](15-figma-hud-v2.md), e o `client/assets/ui/pixel_hud/` saiu do jogo (o `make_pixel_hud.py` e as peças do template continuam em `art-source/pixel-hud/`, com o `PixelNinePatch` guardado lá como `pixel_nine_patch.gd`)
- **Depende de:** [15-figma-hud-v2](15-figma-hud-v2.md)

## Contexto

Em 2026-12-05, o dono testou no Figma uma HUD em pixel art de verdade (frame `161:143` do arquivo Ecobeast-Brainstorm, a captura em `art-source/pixel-hud/figma-frame.png`). O frame usa as peças do template de UI "Cozy Fantasy" do PixelLab (`f90fcbe4-42bb-4b66-b3d3-0cab6510f02b`), que já estava na conta dele.

Ele aprovou só a parte de baixo, numa prévia montada pelas peças em 9-slice. Ela tem:

- o painel de madeira com a moldura de ferro e o enfeite dourado, mais alto e cortado embaixo, como se continuasse fora da tela;
- os botões Explorar e Batalha em cima do painel.

No fim, ele pediu tudo sem texto, como no protótipo. O topo e a equipe da Home continuam os da fase 15.

## As peças

O `art-source/pixel-hud/make_pixel_hud.py` lê as peças do template em `art-source/pixel-hud/source/` e grava em `client/assets/ui/pixel_hud/`:

| Arquivo | Peça do template | Tamanho | Margens do 9-slice (esq., cima, dir., baixo) |
| --- | --- | --- | --- |
| `panel.png` | Panel, sem o enfeite | 161 × 87 | 18, 20, 18, 18 |
| `ornament.png` | O enfeite dourado do Panel | 36 × 20 | — |
| `button.png` | Button | 81 × 33 | 10, 9, 10, 11 |
| `slot.png` | Icon button, sem a espada | 33 × 33 | 6, 7, 6, 6 |

- O script limpa as peças pela regra do 9-slice: as bordas e o miolo saem de uma faixa de 1 px sem enfeite, e o miolo do painel continua sendo a madeira.
- Os ícones das abas e dos botões são os do atlas (`assets/ui/hud_icons/`), sem virar pixel art: o dono preferiu mantê-los como estão, reduzidos com o filtro suave e os mipmaps.

## Requisitos

- **RF-01 (a escala):**
  - Toda peça é desenhada com cada pixel da arte em 3 unidades da tela lógica, ajustado pelo `PixelSnap.zoom` para um número inteiro de pixels reais.
  - O 9-slice é o `PixelNinePatch` (`ui/components/`). Os cantos ficam fixos, as bordas esticam e o miolo pode repetir a arte, como a madeira do painel.
- **RF-02 (o painel):**
  - Ele ocupa a largura da tela, com 72 pixels da arte à vista acima da área segura.
  - Ele continua 24 pixels abaixo da borda, então a moldura de baixo fica fora da tela.
  - O enfeite fica no meio da borda de cima.
- **RF-03 (as abas):**
  - São 5 vagas de 36 pixels da arte, a 44 uma da outra, centralizadas, 22 abaixo do alto do painel.
  - Cada vaga tem o ícone de 24, sem nome.
  - A aba aberta troca a vaga escura pelo botão de madeira, com 42 pixels e 5 mais alta, e o ícone de 28.
- **RF-04 (o Explorar e a Batalha):**
  - São dois botões de madeira de 76 × 30 pixels da arte, a 10 um do outro, centralizados e 13 acima do painel.
  - Cada botão tem o ícone de 32 no meio, passando da borda de cima: o mapa no Explorar, as espadas na Batalha. Eles ficam sem nome.
  - Apertado, o botão desce 1 pixel da arte. Desligado (sem equipe), fica cinza.
  - Eles só aparecem na Home, como antes, e o Explorar mantém o pulo leve a cada 3 s.
- **RF-05 (a Home):**
  - As páginas passam por trás da moldura de cima do painel, para os cantos chanfrados mostrarem a página e não o fundo.
  - A equipe sobe para ficar acima dos botões.
- **RF-06 (a fonte, para depois):** A HUD fica sem texto por enquanto. Quando ela voltar a ter texto em pixel art, a escolha do dono é:
  - a Silkscreen Bold nos títulos e botões, no tamanho 8;
  - a Micro 5 nos textos pequenos, no tamanho 11.

  As duas fontes estão em `art-source/pixel-hud/fonts/`, com a licença OFL.

## Critérios de aceite

- [x] O dono aprova a prévia da parte de baixo.
- [ ] O dono confere no celular.
