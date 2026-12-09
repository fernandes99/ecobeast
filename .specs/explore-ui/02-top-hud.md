# 02. O topo no visual da Home

- **Status:** feita (falta o dono conferir no celular)
- **Depende de:** [01](01-floating-joystick.md), [explore-hud](../explore-hud/) (o topo de hoje), [hub-start/31](../hub-start/) (o `HubQuestCard`)

## Contexto

O topo de Explorar tem três placas escuras de larguras diferentes, o quadro de missões recolhível e o minimapa de aro dourado. O dono escolheu a opção A das prévias: um cartão só para o bioma e a hora, o cartão de missão da Home e o minimapa com o aro azul ([README](README.md), `preview.png`).

## Escopo

- `client/screens/exploration/` (`exploration_screen.tscn` e `.gd`, `explore_plates.gd`, `map_toast.gd`; o `quest_tracker.gd` sai).
- `client/ui/components/minimap.gd` (o aro).

## Fora do escopo

- A tela de Missões, o mapa grande da ilha (`IslandMapPanel`) e o que o minimapa mostra por dentro.
- A parte de baixo ([03](03-bottom-hud.md)) e o aviso grande do bioma ([04](04-biome-banner-light.md)).

## Requisitos

**O botão de sair**

- **RF-01:** o botão de sair (e o Menu, na ilha casa) é um disco de 72 px como os botões redondos da Home (`HubActionButton`: o aro `HUD_BLUE_DISC` com o contorno `HUD_NAVY_DEEP`, o miolo `HUD_NAVY_DEEP`), com o ícone de hoje em `HUD_ICE` com 30 px. Apertado, encolhe a 94% e volta.

**O cartão do bioma e da hora**

- **RF-02:** as duas placas das `ExplorePlates` viram um cartão só, de 410 × 96 px, à direita do botão de sair: o miolo `HUD_NAVY_DEEP` a 60%, sem borda, cantos de 20 px (o do `HubQuestCard`). Em cima, o ícone do bioma (40 px, pixel art) e o nome dele em Figtree Black 30, `HUD_ICE`. Embaixo, o ícone da parte do dia (26 px), "hora · parte" em Figtree Extra Bold 20 na cor da parte (`UiPalette.HUD_PHASE_COLORS`), e o ícone e o nome do clima em `HUD_DIM`. O que cada texto diz não muda (`explore-hud/04`).
- **RF-03:** numa tela estreita, o cartão encolhe até caber entre o botão de sair e o minimapa, cortando o nome do clima com reticências antes do resto.
- **RF-04:** ao trocar de bioma, o ícone e o nome trocam com uma passagem: o conteúdo antigo apaga e sobe 6 px em 0,12 s, e o novo entra de 6 px abaixo em 0,12 s.

**O cartão de missão**

- **RF-05:** o `QuestTracker` sai, e no lugar dele (embaixo do botão de sair, alinhado à esquerda) fica um `HubQuestCard` com a primeira missão de `Session.quests` na ordem de hoje (as da ilha aberta primeiro). Pronta, mostra "Pronta!", como na Home. Tocar abre a tela de Missões, como o quadro faz hoje (`_open_quest_list`).
- **RF-06:** sem missão, o cartão some. Ele também some numa cena da história e com a caixa de fala aberta, como o quadro.
- **RF-07:** quando a missão do cartão avança ou fica pronta, o cartão dá um pulo (cresce a 104% e volta em 0,25 s). A chegada do cartão (ou a volta, depois de sumir) é um deslize de 12 px da esquerda com o aparecer, em 0,2 s.
- **RF-08:** a preferência `ViewSettings.quests_collapsed` deixa de ser lida por Explorar.

**O minimapa**

- **RF-09:** o aro dourado em pixel sai: o minimapa (162 px) ganha um aro liso de 7 px em `HUD_BLUE` com o contorno de 3 px em `HUD_NAVY_DEEP` (o `HudShape.disc` com `set_hole`), e o mapa por dentro recortado num círculo liso. O que aparece por dentro e o toque (abre o mapa grande) não mudam.
- **RF-09a:** o escuro do que não foi descoberto (`MinimapPalette.FOG`) enche o disco inteiro até o aro, sem sobrar faixa do mapa de Explorar aparecendo entre o miolo e o aro (pedido do dono, 2026-12-09: "quando não sabemos ao redor, coloque tudo até as bordas a escuridão dele").

**O aviso**

- **RF-10:** o `MapToast` troca o painel escuro de hoje pelo do cartão (`HUD_NAVY_DEEP` a 72%, cantos de 20 px), o texto em Figtree Extra Bold 22, `HUD_ICE` (o de erro em `HUD_DOWN`). Ele entra crescendo de 96% a 100% com o aparecer em 0,15 s (num contêiner, o deslize brigaria com a posição que ele dá) e sai apagando, como hoje.

## Critérios de aceite

- [ ] O topo fica igual à prévia: o botão de sair azul, o cartão do bioma e da hora e o minimapa de aro azul.
- [ ] Andando entre dois biomas, o ícone e o nome trocam com a passagem.
- [ ] Com uma missão aceita, o cartão mostra o título e a barra; tocar abre a tela de Missões; pronta, mostra "Pronta!".
- [ ] Sem missão, o cartão não aparece.
- [ ] Ao derrotar o Ecobeast de uma missão "Derrote" e voltar ao mapa, o cartão pula.
- [ ] Tocar no minimapa abre o mapa grande.
- [ ] Perto da borda do mapa, o escuro do não descoberto vai até o aro do minimapa, sem nenhum vão.
- [ ] Os avisos ("Missão pronta", os erros) aparecem no cartão novo e somem.
- [ ] Na ilha casa, o botão do Menu tem o mesmo visual.

## Desenho técnico

- **`ExplorePlates`:** continua a classe do topo (o relógio, o clima e o bioma já moram nela), mas monta um `PanelContainer` só, com as duas linhas, e o estilo de cartão. O `panel_style()` estático sai (o `MapToast` passa a ter o seu). A passagem do RF-04 é um `Tween` no `modulate:a` e no `position:y` da linha de cima.
- **`HubQuestCard`:** reaproveitado como está (`screens/hub/`), ganhando um `bump()` para o RF-07 (escala com o `pivot_offset` no meio). A tela guarda a missão mostrada (id, progresso e `done`) para saber quando chamar o `bump()` no `_refresh_quests`.
- **O botão de sair:** um `HubActionButton` não serve sem mudar o ícone e o tamanho; o mais simples é um `Button` com `StyleBoxEmpty` e dois `HudShape.disc`, como o `HubActionButton._build`, ou um `make_small(icon, side)` nele.
- **`Minimap`:** o `_ring` (a `TextureRect` do `MinimapArt.ring()`) vira um `HudShape.disc(...).set_hole(7)`, e o `_clip` recorta por um círculo liso (um `draw_circle` como máscara no `clip_children`, no lugar da `MinimapArt.mask()`), com o `_layer` do tamanho do disco por dentro do aro e o `draw_rect` do `FOG` cobrindo ele inteiro (RF-09a). Se o `IslandMapPanel` usar o `MinimapArt.ring()`, ele continua igual.
- **`QuestTracker`:** o arquivo sai, com o `_fit_quest_tracker` e o `width_for`. Conferir se o `ViewSettings.quests_collapsed` é usado em outro lugar antes de apagar a chave (ela pode ficar no arquivo sem uso).
- Atualizar "Interface de Explorar" e "Minimapa e mapa grande" no `client/SYSTEMS.md`.
