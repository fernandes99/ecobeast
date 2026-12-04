class_name HubProfile
extends Control
## O perfil no topo da Home (.specs/hub-start/11-hud-code.md): o avatar com o busto do
## Domador e, atrás dele, o painel com o nome em cima e o nível com a barra de XP embaixo,
## centralizados dentro do aro. Tocar abre o Perfil.

signal pressed

const BLACK := preload("res://ui/theme/fonts/nunito_black.tres")
const BOLD := preload("res://ui/theme/fonts/nunito_bold.tres")

const AVATAR := 104.0
const AVATAR_RADIUS := 20.0
const EDGE := 4.0
const AVATAR_RIM := 5.0
const RIM := 4.0
const FILET := 1.5
const BANNER_WIDTH := 320.0
const BANNER_HEIGHT := 78.0
const DROP := Vector2(0, 3)
const TAMER_SCALE := 3.0
const TAMER_TOP := 10.0
const TAMER_FEET_ART := 34.0
const GLARE_HEIGHT := 0.42

const NAME_FONT := 24
const LEVEL_FONT := 18
const XP_FONT := 14
const NAME_OUTLINE := 7
const LEVEL_OUTLINE := 7
const XP_OUTLINE := 5
## O texto começa a esta distância da moldura e para antes da ponta redonda do painel.
const TEXT_GAP := 14.0
const TEXT_END := 22.0
const LEVEL_WIDTH := 66.0
const BAR_HEIGHT := 18.0
## A altura dos algarismos no Nunito, em fração do tamanho da fonte: o número do XP é
## centralizado por ela, e não pela caixa da linha, que deixa o número baixo.
const DIGIT_HEIGHT := 0.705

var _tamer := TamerSprite.new()
var _name := Label.new()
var _level := Label.new()
var _bar := ProgressBar.new()
var _xp_text := ""
var _xp_label := Control.new()


func _init() -> void:
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var end_x := AVATAR / 2.0 + BANNER_WIDTH
	custom_minimum_size = Vector2(end_x, AVATAR + DROP.y)
	var top := (AVATAR - BANNER_HEIGHT) / 2.0
	add_child(_panel(container_style(BANNER_HEIGHT / 2.0 - 8.0, RIM), Rect2(AVATAR / 2.0, top, BANNER_WIDTH, BANNER_HEIGHT)))
	var border := EDGE + RIM + FILET
	var text_x := AVATAR + TEXT_GAP
	var right := end_x - border - TEXT_END
	style_label(_name, BLACK, NAME_FONT, NAME_OUTLINE)
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.clip_text = true
	_place(_name, Rect2(text_x, top + border + 2.0, right - text_x, 30.0))
	style_label(_level, BLACK, LEVEL_FONT, LEVEL_OUTLINE)
	_place(_level, Rect2(text_x, top + border + 31.0, LEVEL_WIDTH, 26.0))
	_build_bar(Rect2(text_x + LEVEL_WIDTH, top + border + 35.0, right - text_x - LEVEL_WIDTH, BAR_HEIGHT))
	add_child(_panel(container_style(AVATAR_RADIUS, AVATAR_RIM), Rect2(0, 0, AVATAR, AVATAR)))
	var depth := EDGE + AVATAR_RIM + FILET
	var inner := _panel(HudStyleBox.make(UiPalette.HUD_AVATAR, AVATAR_RADIUS - depth, 0.0), Rect2(depth, depth, AVATAR - depth * 2.0, AVATAR - depth * 2.0))
	inner.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	inner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(inner)
	_tamer.position.x = round(inner.size.x / 2.0)
	_fit_tamer()
	inner.add_child(_tamer)
	inner.add_child(_panel(HudStyleBox.make([UiPalette.HUD_GLARE], 0.0, 0.0), Rect2(0, 0, inner.size.x, inner.size.y * GLARE_HEIGHT)))


## O container da HUD: o contorno escuro, o aro azul vivo, o filete e o miolo azul.
static func container_style(radius: float, rim: float = RIM) -> HudStyleBox:
	var style := HudStyleBox.make(UiPalette.HUD_BODY, radius, EDGE)
	style.outline_color = UiPalette.HUD_EDGE
	style.ring = UiPalette.HUD_RIM
	style.ring_width = rim
	style.ring_outline = FILET
	style.ring_outline_color = UiPalette.HUD_FILET
	style.shadow_color = UiPalette.HUD_DROP
	style.shadow_offset = DROP
	return style


func _enter_tree() -> void:
	get_viewport().size_changed.connect(_fit_tamer)
	_fit_tamer()


func _exit_tree() -> void:
	get_viewport().size_changed.disconnect(_fit_tamer)


## O busto em pixels reais inteiros (ui-pixel-scale/02).
func _fit_tamer() -> void:
	var zoom := PixelSnap.zoom(self, TAMER_SCALE)
	_tamer.scale = Vector2(zoom, zoom)
	_tamer.position.y = TAMER_TOP + TAMER_FEET_ART * zoom


func set_player(player: Player) -> void:
	_name.text = player.name
	_level.text = "Nv. %d" % player.level
	_bar.value = player.level_ratio()
	_tamer.set_appearance(player.appearance)
	if player.is_max_level():
		_xp_text = "Máx."
	else:
		_xp_text = "%s / %s" % [NumberFormat.thousands(player.xp - player.level_xp), NumberFormat.thousands(player.next_level_xp - player.level_xp)]
	_xp_label.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		pressed.emit()


func _build_bar(rect: Rect2) -> void:
	var track := HudStyleBox.make([UiPalette.HUD_TRACK], rect.size.y / 2.0)
	track.outline_color = UiPalette.HUD_EDGE
	_bar.add_theme_stylebox_override(&"background", track)
	var fill := HudStyleBox.make(UiPalette.HUD_XP, rect.size.y / 2.0 - 3.0, 0.0)
	fill.inset = 3.0
	_bar.add_theme_stylebox_override(&"fill", fill)
	_bar.max_value = 1.0
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_place(_bar, rect)
	_xp_label.mouse_filter = MOUSE_FILTER_IGNORE
	_xp_label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_xp_label.draw.connect(_draw_xp)
	_bar.add_child(_xp_label)


func _draw_xp() -> void:
	var width := BOLD.get_string_size(_xp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, XP_FONT).x
	var area := _xp_label.size
	var baseline := Vector2(round((area.x - width) / 2.0), round((area.y + XP_FONT * DIGIT_HEIGHT) / 2.0))
	_xp_label.draw_string_outline(BOLD, baseline, _xp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, XP_FONT, XP_OUTLINE, UiPalette.HUD_OUTLINE)
	_xp_label.draw_string(BOLD, baseline, _xp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, XP_FONT, UiPalette.TEXT)


func _panel(style: StyleBox, rect: Rect2) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override(&"panel", style)
	panel.position = rect.position
	panel.size = rect.size
	return panel


func _place(control: Control, rect: Rect2) -> void:
	add_child(control)
	control.position = rect.position
	control.size = rect.size


## O texto da HUD: Nunito, contornado, com a sombra embaixo.
static func style_label(label: Label, font: Font, font_size: int, outline: int) -> void:
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_constant_override(&"outline_size", outline)
	label.add_theme_color_override(&"font_outline_color", UiPalette.HUD_OUTLINE)
	label.add_theme_color_override(&"font_shadow_color", UiPalette.HUD_SHADOW)
	label.add_theme_constant_override(&"shadow_offset_x", 0)
	label.add_theme_constant_override(&"shadow_offset_y", 2)

