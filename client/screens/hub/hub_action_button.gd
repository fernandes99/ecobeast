class_name HubActionButton
extends Button
## O botão redondo de ação da Home (.specs/hub-start/18-blue-hud.md): o aro azul com o
## contorno quase preto, o miolo quase preto e o ícone pintado, sem nome, embaixo à
## direita. Apertado, encolhe um pouco; desligado, fica cinza.

const DISC := 112.0
const EDGE := 3.0
const INNER_INSET := 7.0
const ICON := Vector2(77.0, 70.0)
const PRESSED_SCALE := 0.94
const DISABLED_TINT := Color(0.55, 0.55, 0.55)

var _art := Control.new()


static func make(title: String, icon_path: String) -> HubActionButton:
	var button := HubActionButton.new()
	button._build(title, icon_path)
	return button


func _build(title: String, icon_path: String) -> void:
	text = ""
	tooltip_text = title
	focus_mode = FOCUS_NONE
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(DISC, DISC)
	size_flags_horizontal = SIZE_SHRINK_CENTER
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_art.pivot_offset = Vector2(DISC, DISC) / 2.0
	add_child(_art)
	_art.add_child(HudShape.disc(Rect2(0, 0, DISC, DISC), UiPalette.HUD_BLUE_DISC, EDGE, UiPalette.HUD_NAVY_DEEP))
	var inner := DISC - INNER_INSET * 2.0
	_art.add_child(HudShape.disc(Rect2(INNER_INSET, INNER_INSET, inner, inner), UiPalette.HUD_NAVY_DEEP))
	var icon := TextureRect.new()
	icon.texture = load(icon_path) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.position = (Vector2(DISC, DISC) - ICON) / 2.0
	icon.size = ICON
	_art.add_child(icon)
	button_down.connect(func() -> void: _art.scale = Vector2.ONE * PRESSED_SCALE)
	button_up.connect(func() -> void: _art.scale = Vector2.ONE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_READY:
		_paint_disabled()


func set_disabled_look(off: bool) -> void:
	disabled = off
	_paint_disabled()


func _paint_disabled() -> void:
	_art.modulate = DISABLED_TINT if disabled else Color.WHITE
