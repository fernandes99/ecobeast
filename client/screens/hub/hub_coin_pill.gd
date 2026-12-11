class_name HubCoinPill
extends Control
## A pílula de uma moeda no topo da Home (.specs/hub-start/31-home-showcase.md, RF-07): o
## fundo azul-marinho translúcido, sem borda, o ícone na esquerda e o número branco. Há
## duas, lado a lado: a das moedas e a das Pérolas (premium-currency/02). Tocar abre a Loja.
## A `HubEnergy` usa uma terceira, com o raio (energy/02).

signal pressed

const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")
const COIN := preload("res://assets/ui/hud_icons/coin.png")
const PEARL := preload("res://assets/ui/hud_icons/pearl.png")
const ENERGY := preload("res://assets/ui/hud_icons/energy.png")

const SIZE := Vector2(120.0, 42.0)
const FILL_ALPHA := 0.6
const COIN_ICON := Rect2(8.0, 6.0, 30.0, 30.0)
const VALUE_TEXT := Rect2(44.0, 0.0, 60.0, 42.0)
const VALUE_FONT := 22
const VALUE_FONT_MIN := 14

var _value := Label.new()


func _init(icon: Texture2D = COIN) -> void:
	custom_minimum_size = SIZE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var fill := Panel.new()
	fill.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	style.set_corner_radius_all(int(SIZE.y / 2.0))
	style.anti_aliasing = true
	fill.add_theme_stylebox_override(&"panel", style)
	fill.size = SIZE
	add_child(fill)
	var coin := TextureRect.new()
	coin.texture = icon
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin.mouse_filter = MOUSE_FILTER_IGNORE
	coin.position = COIN_ICON.position
	coin.size = COIN_ICON.size
	add_child(coin)
	_value.mouse_filter = MOUSE_FILTER_IGNORE
	_value.add_theme_font_override(&"font", EXTRA_BOLD)
	_value.add_theme_font_size_override(&"font_size", VALUE_FONT)
	_value.add_theme_color_override(&"font_color", Color.WHITE)
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_value.clip_text = true
	_value.position = VALUE_TEXT.position
	_value.size = VALUE_TEXT.size
	add_child(_value)


func set_value(value: int) -> void:
	set_text(NumberFormat.thousands(value))


func set_text(text: String) -> void:
	_value.text = text
	var font_size := VALUE_FONT
	while font_size > VALUE_FONT_MIN and EXTRA_BOLD.get_string_size(_value.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > VALUE_TEXT.size.x:
		font_size -= 1
	_value.add_theme_font_size_override(&"font_size", font_size)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()
