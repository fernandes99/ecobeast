class_name HubTile
extends Button
## Um ladrilho da barra de baixo da Home (.specs/hub-start/31-home-showcase.md, RF-09): o
## ícone e o nome num quadrado azul-marinho de borda azul, no meio da sua faixa, com o selo
## de alerta no canto. Apertado, afunda um pouco.

const EXTRA_BOLD := preload("res://ui/theme/fonts/figtree_extra_bold.tres")

const TILE := Vector2(148.0, 124.0)
const RADIUS := 26.0
const EDGE := 3.0
const FILL_ALPHA := 0.84
const SHINE_HEIGHT := 37.0
const SHINE_ALPHA := 0.05
const ICON := 62.0
const ICON_CENTER_Y := 48.0
const NAME_FONT := 20
const NAME_OUTLINE := 4
const NAME_CENTER_Y := 104.0
const BADGE := 26.0
const BADGE_CENTER := Vector2(TILE.x - 10.0, 8.0)
const PRESSED_SCALE := 0.95

var _art := Control.new()
var _badge := HudIcon.make(HudIcon.Kind.ALERT, BADGE)


static func make(title: String, icon: Texture2D) -> HubTile:
	var tile := HubTile.new()
	tile._build(title, icon)
	return tile


func _build(title: String, icon_texture: Texture2D) -> void:
	text = ""
	tooltip_text = title
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	size_flags_horizontal = SIZE_EXPAND_FILL
	custom_minimum_size = TILE
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.size = TILE
	_art.pivot_offset = TILE / 2.0
	add_child(_art)
	var body := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	style.border_color = UiPalette.HUD_BLUE_DISC
	style.set_border_width_all(int(EDGE))
	style.set_corner_radius_all(int(RADIUS))
	style.anti_aliasing = true
	body.add_theme_stylebox_override(&"panel", style)
	body.mouse_filter = MOUSE_FILTER_IGNORE
	body.size = TILE
	_art.add_child(body)
	var shine := Panel.new()
	var shine_style := StyleBoxFlat.new()
	shine_style.bg_color = Color(Color.WHITE, SHINE_ALPHA)
	shine_style.set_corner_radius_all(int(RADIUS - EDGE))
	shine_style.anti_aliasing = true
	shine.add_theme_stylebox_override(&"panel", shine_style)
	shine.mouse_filter = MOUSE_FILTER_IGNORE
	shine.position = Vector2(EDGE, EDGE)
	shine.size = Vector2(TILE.x - EDGE * 2.0, SHINE_HEIGHT)
	_art.add_child(shine)
	var icon := TextureRect.new()
	icon.texture = icon_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.size = Vector2(ICON, ICON)
	icon.position = Vector2((TILE.x - ICON) / 2.0, ICON_CENTER_Y - ICON / 2.0)
	_art.add_child(icon)
	var label := Label.new()
	label.text = title
	label.add_theme_font_override(&"font", EXTRA_BOLD)
	label.add_theme_font_size_override(&"font_size", NAME_FONT)
	label.add_theme_color_override(&"font_color", UiPalette.HUD_ICE)
	label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_NAVY_DEEP)
	label.add_theme_constant_override(&"outline_size", NAME_OUTLINE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = MOUSE_FILTER_IGNORE
	_art.add_child(label)
	label.reset_size()
	label.size.x = TILE.x
	label.position = Vector2(0.0, NAME_CENTER_Y - label.size.y / 2.0).round()
	_badge.position = BADGE_CENTER - Vector2(BADGE, BADGE) / 2.0
	_badge.hide()
	_art.add_child(_badge)
	resized.connect(func() -> void: _art.position = ((size - TILE) / 2.0).round())
	button_down.connect(func() -> void: _art.scale = Vector2.ONE * PRESSED_SCALE)
	button_up.connect(func() -> void: _art.scale = Vector2.ONE)


func set_alert(on: bool) -> void:
	_badge.visible = on
