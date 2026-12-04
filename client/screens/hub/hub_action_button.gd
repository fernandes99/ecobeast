class_name HubActionButton
extends Button
## O botão redondo de ação da Home (hub-start/13): o aro dourado do protótipo do Figma, o
## miolo na cor da ação, o ícone pintado e o nome embaixo, em creme com o contorno marrom.
## Apertado, encolhe um pouco; desligado, fica cinza.

const BLACK := preload("res://ui/theme/fonts/nunito_black.tres")

const DISC := 124.0
const EDGE := 2.0
const RING := 8.0
const ICON := 76.0
const LABEL_HEIGHT := 40.0
const LABEL_GAP := 2.0
const FONT := 26
const OUTLINE := 8
const PRESSED_SCALE := 0.94
const DISABLED_TINT := Color(0.55, 0.55, 0.55)

var _art := Control.new()


static func make(title: String, icon_path: String, color: Color) -> HubActionButton:
	var button := HubActionButton.new()
	button._build(title, icon_path, color)
	return button


func _build(title: String, icon_path: String, color: Color) -> void:
	text = ""
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(DISC + 24.0, DISC + LABEL_GAP + LABEL_HEIGHT)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_art)
	var left := (custom_minimum_size.x - DISC) / 2.0
	_art.add_child(HudShape.disc(Rect2(left, 0, DISC, DISC), UiPalette.HUD_GOLD, EDGE))
	var inner := DISC - RING * 2.0
	_art.add_child(HudShape.disc(Rect2(left + RING, RING, inner, inner), color, EDGE))
	var icon := TextureRect.new()
	icon.texture = load(icon_path) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.position = Vector2(left + (DISC - ICON) / 2.0, (DISC - ICON) / 2.0)
	icon.size = Vector2(ICON, ICON)
	_art.add_child(icon)
	var label := Label.new()
	label.text = title
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", BLACK)
	label.add_theme_font_size_override(&"font_size", FONT)
	label.add_theme_color_override(&"font_color", UiPalette.HUD_CREAM)
	label.add_theme_constant_override(&"outline_size", OUTLINE)
	label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_BROWN)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(0, DISC + LABEL_GAP)
	label.size = Vector2(custom_minimum_size.x, LABEL_HEIGHT)
	_art.add_child(label)
	button_down.connect(func() -> void: _art.scale = Vector2.ONE * PRESSED_SCALE)
	button_up.connect(func() -> void: _art.scale = Vector2.ONE)
	resized.connect(func() -> void: _art.pivot_offset = Vector2(size.x / 2.0, DISC / 2.0))


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_READY:
		_paint_disabled()


func set_disabled_look(off: bool) -> void:
	disabled = off
	_paint_disabled()


func _paint_disabled() -> void:
	_art.modulate = DISABLED_TINT if disabled else Color.WHITE
