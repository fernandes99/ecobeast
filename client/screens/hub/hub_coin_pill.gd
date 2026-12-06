class_name HubCoinPill
extends Control
## A pílula das moedas no topo da Home azul (.specs/hub-start/18-blue-hud.md): a borda azul
## viva, o miolo quase preto, a moeda na esquerda e o número branco. Tocar abre a aba Loja.

signal pressed

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const COIN := preload("res://assets/ui/hud_icons/coin.png")

const SIZE := Vector2(144.0, 46.0)
const EDGE := 2
const FILL_INSET := 3.0
const COIN_ICON := Rect2(7.0, 7.0, 32.0, 32.0)
const VALUE_TEXT := Rect2(46.0, 0.0, 92.0, 46.0)
const VALUE_FONT := 18
const VALUE_FONT_MIN := 12

var _value := Label.new()


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var fill := _capsule(UiPalette.HUD_COIN_FILL, 0)
	fill.position = Vector2.ONE * FILL_INSET
	fill.size = SIZE - Vector2.ONE * FILL_INSET * 2.0
	add_child(fill)
	var border := _capsule(Color.TRANSPARENT, EDGE)
	border.size = SIZE
	add_child(border)
	var coin := TextureRect.new()
	coin.texture = COIN
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin.mouse_filter = MOUSE_FILTER_IGNORE
	coin.position = COIN_ICON.position
	coin.size = COIN_ICON.size
	add_child(coin)
	_value.mouse_filter = MOUSE_FILTER_IGNORE
	_value.add_theme_font_override(&"font", BLACK)
	_value.add_theme_font_size_override(&"font_size", VALUE_FONT)
	_value.add_theme_color_override(&"font_color", Color.WHITE)
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_value.clip_text = true
	_value.position = VALUE_TEXT.position
	_value.size = VALUE_TEXT.size
	add_child(_value)


func set_coins(coins: int) -> void:
	_value.text = NumberFormat.thousands(coins)
	var font_size := VALUE_FONT
	while font_size > VALUE_FONT_MIN and BLACK.get_string_size(_value.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > VALUE_TEXT.size.x - 8.0:
		font_size -= 1
	_value.add_theme_font_size_override(&"font_size", font_size)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()


static func _capsule(color: Color, border: int) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = UiPalette.HUD_BLUE_BRIGHT
	style.set_border_width_all(border)
	style.set_corner_radius_all(int(SIZE.y / 2.0))
	style.anti_aliasing = true
	panel.add_theme_stylebox_override(&"panel", style)
	return panel
