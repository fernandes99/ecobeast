# 02. Pixel art da interface em pixels inteiros

- **Status:** concluída (aprovada pelo dono em 2026-12-05)
- **Depende de:** [01-mipmaps](01-mipmaps.md), item-icons, element-icons, arenas-league, explore-hud, hub-start/11

## Contexto

A interface mostra a pixel art em múltiplos inteiros da tela lógica de 720×1280 (96 px para um ícone de 32), mas a tela real quase nunca é múltipla de 720: num celular de 1080 px, a escala é 1,5, e o múltiplo inteiro vira 4,5 pixels reais por pixel da arte ([README](README.md)). O mapa já resolve isso no `HexMapView._level_scale`, com o zoom em pixels reais inteiros.

## Escopo

- `PixelSnap` (`client/ui/pixel_snap.gd`), a conta: a escala da tela de um nó e o zoom em unidades lógicas por pixel da arte que deixa cada pixel com um número inteiro de pixels reais, o mais perto do pedido.
- `PixelArtRect` (`client/ui/components/pixel_art_rect.gd`), um `Control` que desenha uma textura de pixel art centrada nesse zoom, com o tamanho mínimo seguindo o desenho, refeito quando a janela muda de tamanho.
- Nos ícones do jogo:
  - `ItemIcon`: o sprite vira `PixelArtRect`, e o tamanho do ícone segue o do desenho.
  - `ElementIcon`: passa a estender `PixelArtRect` e escolhe, entre a versão de 40 e a de 32, a que fica mais perto do tamanho pedido.
  - `ElementBadge`, `DayPhaseBadge`, a marca de capturado do Bestiário (`CodexCell`), os ícones de bioma e da parte do dia de Explorar (`ExplorePlates`), o ícone da placa da apresentação (`ExploreIntroScreen`) e o escudo da Glória (`RankedUi.glory_block`).
  - O ícone do log da luta (`ChatIcon`): o do Elemento em pixels inteiros, e o balão de conversa, que não é pixel art, reduzido como antes.
  - `BadgeIcon`: o símbolo no zoom inteiro mais perto de 80% do círculo.
  - O filtro de Elemento do Santuário: o ícone vira um `ElementIcon` dentro do botão.
- No Domador: as prévias do Perfil, da Aparência, do avatar da Home (`HubProfile`) e do nível novo do Domador (`TamerLevelOverlay`) usam o zoom inteiro mais perto da escala de hoje.

## Fora do escopo

- As janelas de desenvolvimento (F1, F2, F6) e os botões com ícone dentro delas.
- O mapa, as salas e a luta, que já arredondam o zoom.
- Ilustrações reduzidas (front, rosto, ícone de Técnica), que usam o filtro suave ([01](01-mipmaps.md)).
- A posição em pixels reais: com o mesmo número inteiro de pixels para cada pixel da arte, o deslocamento não muda a largura de nenhum.

## Requisitos

- **RF-01:** `PixelSnap.zoom(nó, pedido)` devolve `k / escala`, com `k` o inteiro (pelo menos 1) mais perto de `pedido × escala`, e a escala é a da janela sobre a tela lógica (`Viewport.get_final_transform()`).
- **RF-02:** o `PixelArtRect` desenha a textura com o filtro mais próximo, no tamanho da arte vezes o zoom, centrada no próprio retângulo, e o tamanho mínimo é esse desenho; sem textura, o tamanho mínimo é o lado pedido.
- **RF-03:** com `snap` desligado, o `PixelArtRect` cabe a textura no lado pedido com o filtro suave, como a `TextureRect` de antes.
- **RF-04:** quando a janela muda de tamanho, o `PixelArtRect` e as prévias do Domador refazem o zoom.
- **RF-05:** o `ElementIcon` usa a versão (40 ou 32) cujo tamanho final fica mais perto do pedido, a de 40 no empate.

## Critérios de aceite

- [ ] Com a janela do jogo em 405×720 (escala 0,5625) e em 1080×1920 (escala 1,5), o ícone de item na Mochila, a pílula de Elemento, a insígnia no Estojo e o Domador do Perfil têm todos os pixels da arte do mesmo tamanho.
- [ ] Em 720×1280 e em 1440×2560, nada muda de tamanho em relação a antes.
- [ ] O F1, o F2 e o F6 abrem como antes.

## Desenho técnico

- Criar `client/ui/pixel_snap.gd` e `client/ui/components/pixel_art_rect.gd`.
- Alterar `item_icon.gd`/`.tscn`, `element_icon.gd`, `element_badge.tscn`, `day_phase_badge.tscn`, `badge_icon.gd`, `screens/codex/codex_cell.tscn`, `screens/exploration/explore_plates.gd`, `screens/explore_intro/explore_intro_screen.gd`, `screens/ranked/ranked_ui.gd`, `screens/board_battle/board_battle_screen.gd`/`.tscn` (`ChatIcon`), `screens/storage/storage_screen.gd`, `screens/hub/hub_profile.gd`, `screens/profile/profile_screen.gd`, `screens/appearance/appearance_screen.gd` e `screens/board_battle/tamer_level_overlay.gd`.
- `ElementIcon.texture_of` e `filter_for` ficam para os botões do F1 e do F2.
