# 04. O aviso do bioma e a luz do Domador

- **Status:** feita (falta o dono conferir no celular)
- **Depende de:** [02](02-top-hud.md), [explore-hud/04](../explore-hud/04-top-info.md) (o bioma e a hora do topo), [day-night](../day-night/) (a luz da noite)

## Contexto

Da opção B, o dono quis o aviso grande do bioma: "ao trocar de bioma vai aparecer também o simbolo da troca". E pediu: "deixa a luz do personagem maior" ([README](README.md), `preview-biome.png`).

## Escopo

- `client/screens/exploration/` (`exploration_screen.gd` e um componente novo para o aviso).

## Fora do escopo

- O cartão do topo, que continua mostrando o bioma ([02](02-top-hud.md)).
- As luzes das peças, dos vagalumes e da lava, e a luz da noite da sala de um prédio.

## Requisitos

**O aviso do bioma**

- **RF-01:** ao entrar num hexágono de bioma diferente do anterior, e na entrada do mapa, aparece no meio da largura, logo abaixo do cartão de missão (ou do cartão do bioma, sem missão): o ícone do bioma com 56 px (pixel art), o nome do bioma em maiúsculas em Figtree Black 46, `HUD_ICE`, com o contorno `HUD_NAVY_DEEP` de 8, e, embaixo, "hora · parte · clima" em Figtree Extra Bold 21, `HUD_GOLD`, com o contorno de 5; atrás do nome e da linha de baixo, uma faixa de 110 px de altura na largura toda, `HUD_NAVY_DEEP` a 70% no meio, sumindo para os dois lados.
- **RF-02:** ele entra apagado e 16 px acima, chegando em 0,3 s (`TRANS_CUBIC`, `EASE_OUT`), fica 1,8 s e sai apagando em 0,4 s.
- **RF-03:** voltar a um bioma mostrado há menos de 20 s não mostra o aviso de novo. Trocar de bioma com o aviso à vista troca o conteúdo e recomeça a contagem, sem sair e entrar.
- **RF-04:** o aviso não pega o toque (o joystick e o mapa embaixo dele funcionam) e não aparece numa cena da história, com a caixa de fala aberta nem durante a apresentação do mapa sorteado. Os biomas de água (os do `HexTile.blocks_walking`) contam como os outros, para o Domador sobre uma ponte.

**A luz do Domador**

- **RF-05:** o raio da luz do Domador à noite (`TAMER_LIGHT_RADIUS`) passa de 36 para 56 px da arte, a mesma cor e a mesma altura.

## Critérios de aceite

- [ ] Ao abrir um mapa, o aviso do bioma de partida aparece e some sozinho.
- [ ] Andando do Boreal para a Planície, o aviso "PLANÍCIE" aparece, com a hora e o clima.
- [ ] Indo e voltando várias vezes na beira entre dois biomas, o aviso não pisca a cada passo.
- [ ] O joystick funciona com o aviso à vista.
- [ ] À noite, o círculo de luz em volta do Domador fica visivelmente maior.

## Desenho técnico

- **`BiomeBanner`** (`screens/exploration/biome_banner.gd`, `Control` com `MOUSE_FILTER_IGNORE`, ancorado no topo do `SafeArea`): `show_biome(slug, name, icon, line)`, guardando a hora de cada bioma mostrado num `Dictionary[String, int]` para o RF-03. A faixa é uma `TextureRect` com um `GradientTexture2D` horizontal de três pontos.
- A tela chama o banner no `_show_biome()` quando o bioma do hexágono muda (o `ExplorePlates` já sabe o nome e o ícone; a linha de baixo usa os mesmos textos dele), e no fim da entrada do mapa (`_begin`), depois da apresentação.
- **A luz:** só a constante `TAMER_LIGHT_RADIUS` muda; conferir que o `DayLightLayer` aceita o raio sem cortar (o shader recebe o raio por luz).
- Atualizar "Interface de Explorar" e "Dia e noite" no `client/SYSTEMS.md`.
