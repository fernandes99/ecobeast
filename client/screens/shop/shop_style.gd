class_name ShopStyle
extends RefCounted
## As peças da Loja azul (.specs/hub-start/22-shop-screen.md): a cor da categoria, a moeda,
## o texto e os botões azul e dourado, no estilo da tela Ecobeasts.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const BOLD := preload("res://ui/theme/fonts/figtree_bold.tres")
const COIN := preload("res://assets/ui/hud_icons/coin_pixel.png")
const PEARL := preload("res://assets/ui/hud_icons/pearl.png")

const BAR_RADIUS := 22.0
const RING := 3.0
const SHADOW := 5.0
const GOLD_SHADOW_DARKEN := 0.3
const DISABLED_ALPHA := 0.4


## O ícone da moeda: &"coins" ou &"pearls" (premium-currency/03).
static func currency_icon(currency: StringName) -> Texture2D:
	return PEARL if currency == &"pearls" else COIN


static func category_color(category_id: int) -> Color:
	for category: ItemCategory in GameData.get_item_categories():
		if category.id == category_id:
			return UiPalette.SHOP_CATEGORY_COLORS.get(category.slug, UiPalette.HUD_BLUE_BRIGHT)
	return UiPalette.HUD_BLUE_BRIGHT


static func category_name(category_id: int) -> String:
	for category: ItemCategory in GameData.get_item_categories():
		if category.id == category_id:
			return category.name
	return ""


static func text(label: Label, font_size: int, color: Color, bold := false) -> void:
	label.add_theme_font_override(&"font", BOLD if bold else BLACK)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func coin(side: float, texture: Texture2D = COIN) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.custom_minimum_size = Vector2(side, side)
	picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return picture


## Uma fileira centralizada, que não pega o toque, para pôr dentro de um botão.
static func row(separation: int) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override(&"separation", separation)
	return box


## O cartão: o contorno escuro, o aro na cor dada, o degradê e o degrau embaixo.
static func card_box(ring_color: Color, body: Array[Color], corner: float, step: float) -> HudStyleBox:
	var box := HudStyleBox.make(body, corner, RING)
	box.outline_color = UiPalette.HUD_NAVY_DEEP
	box.ring = [ring_color]
	box.ring_width = RING
	box.shadow_color = UiPalette.HUD_NAVY_DEEP
	box.shadow_offset = Vector2(0, step)
	return box


## O botão azul do Voltar e do rodapé da tela Ecobeasts.
static func bar_button(button: Button, corner := BAR_RADIUS) -> void:
	style_button(button, _bar_box(UiPalette.HUD_BLUE_DISC, corner), _bar_box(UiPalette.HUD_NAVY, corner))


## O botão dourado do Comprar.
static func gold_button(button: Button, corner: float) -> void:
	var normal := _gold_box(UiPalette.HUD_COIN, corner)
	var pressed := _gold_box(UiPalette.HUD_COIN, corner)
	pressed.shift = Vector2(0, 2)
	var disabled_body: Array[Color] = [UiPalette.HUD_DISABLED]
	style_button(button, normal, pressed, _gold_box(disabled_body, corner))


static func style_button(button: Button, normal: StyleBox, pressed: StyleBox, disabled: StyleBox = null) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state: StringName in [&"normal", &"hover", &"focus"]:
		button.add_theme_stylebox_override(state, normal)
	button.add_theme_stylebox_override(&"pressed", pressed)
	button.add_theme_stylebox_override(&"hover_pressed", pressed)
	button.add_theme_stylebox_override(&"disabled", disabled if disabled != null else normal)


static func _bar_box(body: Color, corner: float) -> HudStyleBox:
	var box := HudStyleBox.make([body], corner, 2.0)
	box.outline_color = UiPalette.HUD_NAVY_DEEP
	box.ring = [UiPalette.HUD_BLUE]
	box.ring_width = RING
	box.shadow_color = UiPalette.HUD_NAVY_DEEP
	box.shadow_offset = Vector2(0, SHADOW)
	return box.with_margins(18, 8)


static func _gold_box(body: Array[Color], corner: float) -> HudStyleBox:
	var box := HudStyleBox.make(body, corner, RING)
	box.outline_color = UiPalette.HUD_COIN_EDGE
	box.shadow_color = UiPalette.HUD_COIN_EDGE.darkened(GOLD_SHADOW_DARKEN)
	box.shadow_offset = Vector2(0, SHADOW)
	return box.with_margins(18, 6)
