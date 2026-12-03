# 10. A HUD da Home em pixel art

- **Status:** desfeita em 2026-12-03, a pedido do dono: a Home voltou à HUD da [09-top-bar](09-top-bar.md), e o `HudArt`, o `make_hud.py` e `client/assets/ui/hud/` saíram (as pranchas continuam em `art-source/hud/`)
- **Depende de:** [09-top-bar](09-top-bar.md)

## Contexto

Em 2026-12-02, o dono mandou o esboço de uma Home de jogo mobile em pixel art (madeira, ouro, o Explorar verde de folhas, a Batalha de madeira, a barra de abas de tábuas) e pediu para a HUD "chegar mais próximo disso". As peças saíram do PixelLab, pela ferramenta de UI do MCP (`create_ui_asset`), com o esboço como referência de estilo, em três pranchas de 256×256: o topo, os botões e etiquetas, e as abas (`art-source/hud/ui_tool/`, com as configurações no `art-source/hud/GUIA.md`). Os ícones saíram primeiro do pixflux e do pixen; depois, o dono mandou a imagem da barra de baixo de um jogo mobile e pediu "todos os ícones devem ficar melhor", e eles foram refeitos pelo gerador de objetos do PixelLab (`create_1_direction_object`, 32×32, 64 candidatos por 10 gerações, em `art-source/hud/icons32/`), com o escolhido de cada um no `ICONS` do `make_hud.py`. A moeda e a engrenagem são candidatos de 16 px de um pedido anterior (`art-source/hud/icons16/`), com o contorno da madeira. A aba Ecobeasts continua com a Esfera de Vínculo dos itens: a bola da imagem de referência é do Pokémon.

O esboço tem 256 pixels de arte de largura, a mesma régua da tela do jogo (720) a 3 pixels por pixel da arte.

## Escopo

- `client/assets/ui/hud/` (novo): as peças recortadas e o `make_hud.py`, que as recorta das pranchas.
- `client/ui/components/hud_art.gd` (novo, `HudArt`): carrega uma peça, aumenta 3 vezes pelo vizinho mais próximo e monta o `StyleBoxTexture` com o 9-slice.
- `client/screens/hub/` (`hub_screen.gd` e `hub_screen.tscn`).
- `client/ui/theme/palette.gd` (as cores do texto sobre o pergaminho).

## Requisitos

- **RF-01:** Toda peça da HUD é pixel art em 1x em `assets/ui/hud/`, mostrada a 3 pixels da tela por pixel da arte (`HudArt.SCALE`), com o filtro mais próximo. Os painéis e os botões esticam pelo 9-slice, com as margens de cada peça em `HudArt.MARGINS`.
- **RF-02:** O topo perde a faixa escura: o avatar ganha a moldura dourada; o nome e a linha "Nv. N" com a barra de XP ficam dentro da placa de madeira; as moedas, numa pílula de madeira com a moeda em pixel art; e a engrenagem, num botão quadrado de madeira. A barra de XP é o encaixe escuro com o azul por dentro.
- **RF-03:** A placa da parte do dia fica na pílula de madeira escura. Os atalhos Missões e Mochila são o botão de madeira com o ícone em pixel art (o pergaminho e a mochila), e a bolinha das missões prontas é a vermelha da prancha.
- **RF-04:** A etiqueta do Ecobeast em destaque é o pergaminho, com o nome e o nível em tinta escura (`UiPalette.HUD_INK` e `HUD_INK_SOFT`), sem contorno. O nível de cada Ecobeast da equipe fica na pílula escura.
- **RF-05:** O Explorar e a Batalha ficam lado a lado, do mesmo tamanho: o Explorar no botão verde de folhas, com a bússola, e a Batalha no de madeira laranja, com as espadas. Apertado, o botão escurece e o texto desce; desligado, fica apagado.
- **RF-06:** A barra de abas é a tábua comprida, cada aba o quadro de madeira, e a escolhida, o pergaminho com a moldura dourada. Os ícones das abas são pixel art de 32×32 (a barraca, o prédio do Refúgio com a cruz, a casa e a mochila, e a Esfera de Vínculo na Ecobeasts), a 2 vezes, na aba escolhida também. Os atalhos usam o pergaminho e a mochila a 2 vezes, a bússola e as espadas ficam a 3 vezes, encostando na moldura do botão, e a moeda e a engrenagem, de 16 px, a 3 vezes.

## Fora do escopo

- A fonte de pixel (o jogo continua com a Nunito).
- O anel da equipe (o `CreatureFace` continua com a cor do Elemento e o anel de HP).
- O fundo de ilhas flutuantes do esboço.
- As outras telas (Loja, Refúgio, Ecobeasts, Mochila, Explorar).

## Critérios de aceite

- [x] O topo, a placa da parte do dia, os atalhos, a etiqueta, os níveis da equipe, o Explorar, a Batalha e a barra de abas usam as peças de `assets/ui/hud/`, em pixels nítidos.
- [x] O Explorar e a Batalha ficam lado a lado.
- [x] Na chegada (sem nome ou sem inicial), o topo, a placa, os atalhos, a equipe, os botões e a barra de abas continuam escondidos.
- [x] O jogo sem janela abre sem erro de script.

## Verificação

```bash
python client/assets/ui/hud/make_hud.py
godot --headless -d --path client --quit-after 240
```

Depois, no jogo, a Home de dia e de noite, o toque em cada parte do topo, a troca de aba e o Explorar desligado sem equipe.

## Tarefas

- [x] As pranchas no PixelLab e o `make_hud.py`.
- [x] O `HudArt`.
- [x] O topo, a placa, os atalhos e a bolinha.
- [x] A etiqueta, os níveis da equipe, o Explorar e a Batalha lado a lado.
- [x] A barra de abas e os ícones.
- [x] Atualizar o `CLAUDE.md`, o `client/CLAUDE.md` e o README da iniciativa.
- [x] A verificação.
