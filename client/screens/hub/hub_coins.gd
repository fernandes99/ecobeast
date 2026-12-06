class_name HubCoins
extends Control
## A pílula das moedas no topo da Home (.specs/hub-start/15-figma-hud-v2.md): o disco
## dourado com a moeda, a cápsula dourada, o número creme no fundo escuro de lados cortados
## e o "+" dourado num disco marrom, que ainda não faz nada. Tocar abre a aba Loja. Na
## Loja do Figma, ela fica maior (`zoom`, 16-figma-shop.md).

signal pressed

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const COIN := preload("res://assets/ui/hud_icons/coin.png")

const SIZE := Vector2(143.0, 47.0)
const EDGE := 2.0
const CAPSULE_TOP := 7.8
const CAPSULE_HEIGHT := 31.1
const COIN_BACK := Rect2(5.2, 5.2, 36.3, 36.3)
const COIN_ICON := Rect2(7.8, 7.8, 31.1, 31.1)
const VALUE_BACK := Rect2(42.0, 11.7, 75.1, 23.3)
## Os círculos que cortam o fundo do número: o da moeda e o do "+", um pouco maiores.
const VALUE_CUT_LEFT := Vector3(-18.7, 11.7, 22.0)
const VALUE_CUT_RIGHT := Vector3(86.0, 11.7, 16.6)
## Com o meio no meio da faixa escura; a altura é a que o Godot dava ao texto de 26 px.
const VALUE_TEXT := Rect2(42.0, 5.0, 73.0, 37.0)
const VALUE_FONT := 16
const VALUE_FONT_MIN := 11
const VALUE_MAX_WIDTH := 66.0
const PLUS := Rect2(115.0, 11.0, 22.0, 22.0)
const PLUS_ARM := 6.5
const PLUS_WIDTH := 2.6

var _value := Label.new()
var _zoom := 1.0


func _init(zoom := 1.0) -> void:
	_zoom = zoom
	custom_minimum_size = SIZE * zoom
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	add_child(HudShape.make(HudShape.Kind.COIN_PILL, _at(Rect2(Vector2.ZERO, SIZE)), UiPalette.HUD_GOLD, EDGE * zoom).set_capsule(CAPSULE_TOP * zoom, CAPSULE_HEIGHT * zoom))
	add_child(HudShape.disc(_at(COIN_BACK), UiPalette.HUD_BROWN))
	add_child(HudShape.make(HudShape.Kind.NOTCHED, _at(VALUE_BACK), UiPalette.HUD_DARK).set_cuts(VALUE_CUT_LEFT * zoom, VALUE_CUT_RIGHT * zoom))
	var coin := TextureRect.new()
	coin.texture = COIN
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin.mouse_filter = MOUSE_FILTER_IGNORE
	coin.position = _at(COIN_ICON).position
	coin.size = _at(COIN_ICON).size
	add_child(coin)
	_value.mouse_filter = MOUSE_FILTER_IGNORE
	_value.add_theme_font_override(&"font", BLACK)
	_value.add_theme_font_size_override(&"font_size", roundi(VALUE_FONT * zoom))
	_value.add_theme_color_override(&"font_color", UiPalette.HUD_CREAM)
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_value.clip_text = true
	_value.position = _at(VALUE_TEXT).position
	_value.size = _at(VALUE_TEXT).size
	add_child(_value)
	add_child(HudShape.disc(_at(PLUS), UiPalette.HUD_BROWN))
	var plus := Control.new()
	plus.mouse_filter = MOUSE_FILTER_IGNORE
	plus.position = _at(PLUS).position
	plus.size = _at(PLUS).size
	plus.draw.connect(func() -> void:
		var center := plus.size / 2.0
		var arm := PLUS_ARM * _zoom
		plus.draw_line(center - Vector2(arm, 0), center + Vector2(arm, 0), UiPalette.HUD_GOLD, PLUS_WIDTH * _zoom, true)
		plus.draw_line(center - Vector2(0, arm), center + Vector2(0, arm), UiPalette.HUD_GOLD, PLUS_WIDTH * _zoom, true))
	add_child(plus)


func set_coins(coins: int) -> void:
	_value.text = NumberFormat.thousands(coins)
	var font_size := roundi(VALUE_FONT * _zoom)
	while font_size > roundi(VALUE_FONT_MIN * _zoom) and BLACK.get_string_size(_value.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > VALUE_MAX_WIDTH * _zoom:
		font_size -= 1
	_value.add_theme_font_size_override(&"font_size", font_size)


func _at(rect: Rect2) -> Rect2:
	return Rect2(rect.position * _zoom, rect.size * _zoom)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()
