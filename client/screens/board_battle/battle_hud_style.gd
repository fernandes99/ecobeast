class_name BattleHudStyle
extends RefCounted
## As peças azuis da luta (board-battle/47), no padrão da Loja: o cartão com o aro do lado,
## o cartão da Técnica na cor do Elemento, o botão azul pequeno e a pílula do nível.

const SWAP_ICON := preload("res://ui/icons/swap.svg")

const CARD_RADIUS := 22.0
const CARD_STEP := 5.0
const CARD_PADDING := 12.0
const PANEL_RADIUS := 28.0
const PANEL_PADDING := 14.0
const SKILL_RADIUS := 20.0
const SKILL_STEP := 6.0
const SKILL_BODY_DARKEN: Array[float] = [0.35, 0.6]
const SKILL_RING_LIGHTEN := 0.15
const SKILL_SELECTED_RING := 6.0
const SKILL_PRESSED_SHIFT := 3.0
const BUTTON_RADIUS := 18.0
const PILL_RADIUS := 14.0
const DISABLED_ALPHA := 0.45
const LOG_ALPHA := 0.55
const LOG_RADIUS := 16


## O cartão azul de um lado da luta, com o aro na cor dele.
static func card(ring: Color, padding := CARD_PADDING) -> HudStyleBox:
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	return ShopStyle.card_box(ring, body, CARD_RADIUS, CARD_STEP).with_margins(padding, padding)


## O painel azul-marinho do bloco de baixo, que separa a interface do tabuleiro.
static func bottom_panel() -> HudStyleBox:
	var body: Array[Color] = [UiPalette.HUD_NAVY, UiPalette.HUD_NAVY_DEEP]
	var box := HudStyleBox.make(body, PANEL_RADIUS, 3.0)
	box.outline_color = UiPalette.HUD_NAVY_DEEP
	box.ring = [UiPalette.HUD_BLUE]
	box.ring_width = ShopStyle.RING
	return box.with_margins(PANEL_PADDING, PANEL_PADDING)


## O cartão da Técnica: o degradê escuro do Elemento e o aro claro; escolhida, o aro dourado.
static func skill_box(element_color: Color, selected: bool, pressed: bool) -> HudStyleBox:
	var body: Array[Color] = [element_color.darkened(SKILL_BODY_DARKEN[0]), element_color.darkened(SKILL_BODY_DARKEN[1])]
	var box := ShopStyle.card_box(UiPalette.HUD_GOLD if selected else element_color.lightened(SKILL_RING_LIGHTEN), body, SKILL_RADIUS, SKILL_STEP)
	if selected:
		box.ring_width = SKILL_SELECTED_RING
	if pressed:
		box.shift = Vector2(0, SKILL_PRESSED_SHIFT)
	return box.with_margins(10, 8)


## A Técnica vazia: o cartão azul apagado.
static func empty_skill_box() -> HudStyleBox:
	var body: Array[Color] = [UiPalette.HUD_NAVY, UiPalette.HUD_NAVY_DEEP]
	return ShopStyle.card_box(UiPalette.HUD_BLUE_DISC, body, SKILL_RADIUS, SKILL_STEP).with_margins(10, 8)


## O botão azul da luta (Passar, Mochila, Fugir, Trocar), com a fonte Figtree Black.
static func blue_button(button: Button, font_size: int) -> void:
	ShopStyle.bar_button(button, BUTTON_RADIUS)
	button.add_theme_font_override(&"font", ShopStyle.BLACK)
	button.add_theme_font_size_override(&"font_size", font_size)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	button.add_theme_color_override(&"font_disabled_color", Color(Color.WHITE, DISABLED_ALPHA))
	button.add_theme_color_override(&"icon_disabled_color", Color(Color.WHITE, DISABLED_ALPHA))


## O fundo do log por cima do tabuleiro: escuro e translúcido, sem aro.
static func log_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(UiPalette.HUD_NAVY_DEEP, LOG_ALPHA)
	box.set_corner_radius_all(LOG_RADIUS)
	box.set_content_margin_all(10)
	box.content_margin_left = 18
	box.content_margin_right = 18
	return box


## A pílula escura do nível.
static func pill() -> HudStyleBox:
	return HudStyleBox.make([UiPalette.HUD_NAVY_DEEP], PILL_RADIUS, 2.0).with_margins(10, 2)


static func label(text: String, font_size: int, color := Color.WHITE) -> Label:
	var result := Label.new()
	result.text = text
	ShopStyle.text(result, font_size, color)
	return result
