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

var _art: Control = null


static func make(title: String, icon_path: String) -> HubActionButton:
	var button := HubActionButton.new()
	button._build(title, icon_path)
	return button


func _build(title: String, icon_path: String) -> void:
	tooltip_text = title
	size_flags_horizontal = SIZE_SHRINK_CENTER
	_art = dress(self, load(icon_path) as Texture2D, DISC, ICON)


## Veste um botão como o disco da Home (o aro azul, o miolo quase preto e o ícone), de
## `side` px, que encolhe ao apertar; devolve o nó do desenho.
static func dress(button: Button, icon_texture: Texture2D, side: float, icon_size: Vector2, tint := Color.WHITE) -> Control:
	button.text = ""
	button.icon = null
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(side, side)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var art := Control.new()
	art.mouse_filter = MOUSE_FILTER_IGNORE
	art.size = Vector2(side, side)
	art.pivot_offset = art.size / 2.0
	button.add_child(art)
	art.add_child(HudShape.disc(Rect2(0, 0, side, side), UiPalette.HUD_BLUE_DISC, EDGE, UiPalette.HUD_NAVY_DEEP))
	var inset := side * INNER_INSET / DISC
	var inner := side - inset * 2.0
	art.add_child(HudShape.disc(Rect2(inset, inset, inner, inner), UiPalette.HUD_NAVY_DEEP))
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = icon_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	icon.modulate = tint
	icon.position = ((Vector2(side, side) - icon_size) / 2.0).round()
	icon.size = icon_size
	art.add_child(icon)
	button.button_down.connect(func() -> void: art.scale = Vector2.ONE * PRESSED_SCALE)
	button.button_up.connect(func() -> void: art.scale = Vector2.ONE)
	return art


func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_READY:
		_paint_disabled()


func set_disabled_look(off: bool) -> void:
	disabled = off
	_paint_disabled()


func _paint_disabled() -> void:
	if _art != null:
		_art.modulate = DISABLED_TINT if disabled else Color.WHITE
