class_name HubExploreButton
extends Button
## O Explorar da vitrine da Home (.specs/hub-start/31-home-showcase.md, RF-05): largo e
## verde, com o mapa, "EXPLORAR" e o último destino. É o único botão que se anima: a Home
## faz o pulo, e o `shine()` passa uma faixa de brilho por ele.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const BOLD := preload("res://ui/theme/fonts/figtree_bold.tres")
const MAP := preload("res://assets/ui/hud_icons/map_pixel.png")

const SIZE := Vector2(396.0, 118.0)
const RADIUS := 30.0
const EDGE := 4.0
const HIGHLIGHT_ALPHA := 0.27
const HIGHLIGHT_WIDTH := 6.0
const ICON := Vector2(92.0, 92.0)
const ICON_LEFT := 26.0
const TEXT_LEFT := 136.0
const TITLE := "EXPLORAR"
const TITLE_FONT := 44
const TITLE_OUTLINE := 8
const TITLE_BASELINE := 54.0
const PLACE_FONT := 22
const PLACE_OUTLINE := 6
const PLACE_BASELINE := 88.0
const NO_PLACE := "Escolha o destino"
const SHINE := Vector2(46.0, 220.0)
const SHINE_ALPHA := 0.35
const SHINE_ANGLE := 0.35
const SHINE_SECONDS := 0.6
const PRESSED_SCALE := 0.96
const DISABLED_TINT := Color(0.55, 0.55, 0.55)

## O visual apagado, com ou sem o toque.
var looks_off := false
var _art := Control.new()
var _mask := Panel.new()
var _shine := ColorRect.new()
var _title := Label.new()
var _place := Label.new()
var _shine_tween: Tween = null


func _init() -> void:
	text = ""
	tooltip_text = "Explorar"
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	custom_minimum_size = SIZE
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.size = SIZE
	_art.pivot_offset = SIZE / 2.0
	add_child(_art)
	var body := Panel.new()
	var style := HudStyleBox.make(UiPalette.EXPLORE_FILL, RADIUS, EDGE)
	style.outline_color = UiPalette.EXPLORE_EDGE
	style.highlight_color = Color(Color.WHITE, HIGHLIGHT_ALPHA)
	style.highlight_width = HIGHLIGHT_WIDTH
	body.add_theme_stylebox_override(&"panel", style)
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.size = SIZE
	_art.add_child(body)
	var mask_style := StyleBoxFlat.new()
	mask_style.bg_color = Color.WHITE
	mask_style.set_corner_radius_all(int(RADIUS - EDGE))
	mask_style.anti_aliasing = true
	_mask.add_theme_stylebox_override(&"panel", mask_style)
	_mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_mask.mouse_filter = MOUSE_FILTER_IGNORE
	_mask.position = Vector2(EDGE, EDGE)
	_mask.size = SIZE - Vector2(EDGE, EDGE) * 2.0
	_art.add_child(_mask)
	_shine.color = Color(Color.WHITE, SHINE_ALPHA)
	_shine.mouse_filter = MOUSE_FILTER_IGNORE
	_shine.size = SHINE
	_shine.pivot_offset = SHINE / 2.0
	_shine.rotation = SHINE_ANGLE
	_shine.hide()
	_mask.add_child(_shine)
	var icon := TextureRect.new()
	icon.texture = MAP
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.size = ICON
	icon.position = Vector2(ICON_LEFT, (SIZE.y - ICON.y) / 2.0)
	_art.add_child(icon)
	_text(_title, BLACK, TITLE_FONT, TITLE_OUTLINE)
	_title.text = TITLE
	_art.add_child(_title)
	_text(_place, BOLD, PLACE_FONT, PLACE_OUTLINE)
	_art.add_child(_place)
	set_destination("")
	button_down.connect(func() -> void: _art.scale = Vector2.ONE * PRESSED_SCALE)
	button_up.connect(func() -> void: _art.scale = Vector2.ONE)


func set_destination(title: String) -> void:
	_place.text = title if not title.is_empty() else NO_PLACE
	_place_text()


## `tappable` deixa o toque passar com o visual apagado, como sem energia (energy/02).
func set_disabled_look(off: bool, tappable := false) -> void:
	disabled = off and not tappable
	looks_off = off
	_art.modulate = DISABLED_TINT if off else Color.WHITE


## A faixa de brilho atravessa o botão da esquerda para a direita.
func shine() -> void:
	if looks_off:
		return
	if _shine_tween != null:
		_shine_tween.kill()
	_shine.position = Vector2(-SHINE.x * 2.0, (_mask.size.y - SHINE.y) / 2.0)
	_shine.show()
	_shine_tween = create_tween()
	_shine_tween.tween_property(_shine, "position:x", _mask.size.x + SHINE.x, SHINE_SECONDS).set_trans(Tween.TRANS_SINE)
	_shine_tween.tween_callback(_shine.hide)


func _place_text() -> void:
	for label: Label in [_title, _place]:
		label.reset_size()
	_title.position = Vector2(TEXT_LEFT, TITLE_BASELINE - _baseline(_title))
	_place.position = Vector2(TEXT_LEFT + 2.0, PLACE_BASELINE - _baseline(_place))


static func _baseline(label: Label) -> float:
	var font := label.get_theme_font(&"font")
	var font_size := label.get_theme_font_size(&"font_size")
	return (label.size.y - font.get_height(font_size)) / 2.0 + font.get_ascent(font_size)


static func _text(label: Label, font: Font, font_size: int, outline: int) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", Color.WHITE)
	label.add_theme_color_override(&"font_outline_color", UiPalette.EXPLORE_EDGE)
	label.add_theme_constant_override(&"outline_size", outline)
	label.mouse_filter = MOUSE_FILTER_IGNORE
