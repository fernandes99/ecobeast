class_name HubCapsule
extends Control
## A base das cápsulas da faixa do topo da Home (hub-start/32, RF-01): o fundo escuro sem
## borda, o ícone grande saindo pela esquerda, os números brancos e o "+" dourado na ponta.

const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")

const HEIGHT := 44.0
const FILL_ALPHA := 0.72
const ICON := Rect2(-16.0, -4.0, 52.0, 52.0)
const TEXT_X := 42.0
const VALUE_FONT := 24
const VALUE_OUTLINE := 4
const PLUS_GAP := 14.0
const PLUS_RIGHT := 6.0

var _fill := Panel.new()
var _plus := HubPlus.new()


## As filhas chamam no começo do `_init` delas.
func _build_capsule() -> void:
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	style.set_corner_radius_all(int(HEIGHT / 2.0))
	style.anti_aliasing = true
	_fill.add_theme_stylebox_override(&"panel", style)
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fill)
	add_child(_plus)


## O ícone da HUD, maior que a cápsula, com o pé passando um pouco dela.
func _add_icon(texture: Texture2D, rect := ICON) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.position = rect.position
	icon.size = rect.size
	add_child(icon)
	return icon


func _add_label(font_size: int, color: Color, outline: int) -> Label:
	var label := Label.new()
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", EXTRA_BOLD)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	if outline > 0:
		label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_NAVY_DEEP)
		label.add_theme_constant_override(&"outline_size", outline)
	add_child(label)
	return label


func _add_value() -> Label:
	return _add_label(VALUE_FONT, Color.WHITE, VALUE_OUTLINE)


## Põe o texto e devolve a largura dele.
static func _write(label: Label, text: String) -> float:
	label.text = text
	label.reset_size()
	return label.size.x


## O rótulo centrado na altura da cápsula, começando em `x`.
static func _put(label: Label, x: float) -> void:
	label.position = Vector2(x, (HEIGHT - label.size.y) / 2.0)


## A largura da cápsula com o conteúdo terminando em `content_end` e o "+" depois.
func _fit(content_end: float) -> void:
	var width := content_end + PLUS_GAP + HubPlus.SIDE + PLUS_RIGHT
	custom_minimum_size = Vector2(width, HEIGHT)
	_fill.size = custom_minimum_size
	_plus.position = Vector2(width - PLUS_RIGHT - HubPlus.SIDE, (HEIGHT - HubPlus.SIDE) / 2.0)
