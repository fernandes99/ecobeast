class_name TeamShowcase
extends Control
## O destaque da tela Ecobeasts (.specs/hub-start/20-ecobeasts-screen.md): o front grande sobre
## os brilhos dos Elementos, os ícones deles, o "Guardar", o nome, o nível, o Temperamento
## discreto, o Vínculo e o "Detalhes ›". Tocar fora do "Guardar" abre o detalhe.

signal store_pressed
signal details_pressed

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const HOME_ICON := preload("res://ui/icons/home.svg")

const HEIGHT := 476.0
const MIN_HEIGHT := 300.0
const RADIUS := 32
const EDGE := 3
const STEP := 8
const SIDE := 30.0
const ELEMENT_ICON := 48
const TOP := 24.0
const ART := Rect2(0.2, 0.04, 0.6, 0.6)
const ART_SHADOW := Vector2(0.36, 0.05)
const SHADOW_ALPHA := 0.45
const GLOWS_ONE: Array[Vector3] = [Vector3(0.5, 0.36, 0.62)]
const GLOWS_TWO: Array[Vector3] = [Vector3(0.3, 0.36, 0.5), Vector3(0.72, 0.3, 0.5)]
const BOTTOM_SHADE := 0.55
const BOTTOM_SHADE_ALPHA := 0.92
const NAME_FONT := 52
const LEVEL_FONT := 28
const TEMPERAMENT_FONT := 20
const MARK := 14.0
const BOND_FONT := 24
const BOND_BAR := Vector2(250.0, 10.0)
const DETAILS_FONT := 22
const STORE_HEIGHT := 50.0
const STORE_FONT := 20
const STORE_ICON := 24
const HEART := 20.0

var _creature: CreatureInstance = null
var _press_position := Vector2.ZERO
var _is_pressing := false
var _frame := Panel.new()
var _fill := Panel.new()
var _base := TextureRect.new()
var _glows: Array[TextureRect] = []
var _art_shadow := Control.new()
var _art := TextureRect.new()
var _shade := TextureRect.new()
var _overlay := Control.new()
var _elements := HBoxContainer.new()
var _store := Button.new()
var _name := Label.new()
var _level := Label.new()
var _temperament := HBoxContainer.new()
var _bond := HBoxContainer.new()
var _bond_value := Label.new()
var _bond_bar := Control.new()
var _details := Label.new()
var _bond_ratio := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_build_card()
	_build_overlay()
	resized.connect(_layout)


func set_creature(creature: CreatureInstance) -> void:
	_creature = creature
	_refresh()


func set_store_enabled(enabled: bool) -> void:
	_store.disabled = not enabled


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if button.pressed:
		_is_pressing = true
		_press_position = button.position
		modulate = UiPalette.PRESSED_TINT
	elif _is_pressing:
		_is_pressing = false
		modulate = Color.WHITE
		if not button.canceled and button.position.distance_to(_press_position) <= TapPanel.TAP_SLOP and _creature != null:
			details_pressed.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _is_pressing:
		_is_pressing = false
		modulate = Color.WHITE


# --- Montagem ---


func _build_card() -> void:
	var mask := StyleBoxFlat.new()
	mask.bg_color = Color.WHITE
	mask.set_corner_radius_all(RADIUS)
	mask.anti_aliasing = true
	_fill.add_theme_stylebox_override(&"panel", mask)
	_fill.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fill)
	_base.texture = _vertical([UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY], [0.0, 1.0])
	_stretch(_base)
	_fill.add_child(_base)
	for index: int in 2:
		var glow := TextureRect.new()
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_SCALE
		glow.mouse_filter = MOUSE_FILTER_IGNORE
		_fill.add_child(glow)
		_glows.append(glow)
	_art_shadow.mouse_filter = MOUSE_FILTER_IGNORE
	_art_shadow.draw.connect(_draw_art_shadow)
	_fill.add_child(_art_shadow)
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.add_child(_art)
	var clear := Color(UiPalette.HUD_NAVY_DEEP, 0.0)
	var dark := Color(UiPalette.HUD_NAVY_DEEP, BOTTOM_SHADE_ALPHA)
	_shade.texture = _vertical([clear, dark], [1.0 - BOTTOM_SHADE, 1.0])
	_stretch(_shade)
	_fill.add_child(_shade)
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = UiPalette.HUD_NAVY_DEEP
	frame.set_border_width_all(EDGE)
	frame.border_width_bottom = STEP
	frame.set_corner_radius_all(RADIUS)
	frame.anti_aliasing = true
	_frame.add_theme_stylebox_override(&"panel", frame)
	_frame.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_frame)


func _build_overlay() -> void:
	_overlay.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_overlay)
	_elements.mouse_filter = MOUSE_FILTER_IGNORE
	_elements.add_theme_constant_override(&"separation", 10)
	_overlay.add_child(_elements)
	_style_store()
	_store.pressed.connect(store_pressed.emit)
	_overlay.add_child(_store)
	TeamRow._text(_name, NAME_FONT, Color.WHITE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_overlay.add_child(_name)
	TeamRow._text(_level, LEVEL_FONT, UiPalette.HUD_GOLD)
	_overlay.add_child(_level)
	_temperament.mouse_filter = MOUSE_FILTER_IGNORE
	_temperament.add_theme_constant_override(&"separation", 6)
	_overlay.add_child(_temperament)
	_bond.mouse_filter = MOUSE_FILTER_IGNORE
	_bond.add_theme_constant_override(&"separation", 8)
	_bond.alignment = BoxContainer.ALIGNMENT_END
	var heart := Control.new()
	heart.custom_minimum_size = Vector2(HEART, HEART)
	heart.size_flags_vertical = SIZE_SHRINK_CENTER
	heart.mouse_filter = MOUSE_FILTER_IGNORE
	heart.draw.connect(_draw_heart.bind(heart))
	_bond.add_child(heart)
	var bond_name := Label.new()
	TeamRow._text(bond_name, BOND_FONT, UiPalette.HUD_BOND)
	bond_name.text = "Vínculo"
	_bond.add_child(bond_name)
	TeamRow._text(_bond_value, BOND_FONT, Color.WHITE)
	_bond.add_child(_bond_value)
	_overlay.add_child(_bond)
	_bond_bar.mouse_filter = MOUSE_FILTER_IGNORE
	_bond_bar.draw.connect(_draw_bond_bar)
	_overlay.add_child(_bond_bar)
	TeamRow._text(_details, DETAILS_FONT, UiPalette.HUD_BLUE_BRIGHT)
	_details.text = "Detalhes ›"
	_overlay.add_child(_details)


func _style_store() -> void:
	_store.text = "Guardar"
	_store.icon = HOME_ICON
	_store.add_theme_constant_override(&"icon_max_width", STORE_ICON)
	_store.add_theme_constant_override(&"h_separation", 8)
	_store.focus_mode = FOCUS_NONE
	_store.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_store.add_theme_font_override(&"font", BLACK)
	_store.add_theme_font_size_override(&"font_size", STORE_FONT)
	var normal := StyleBoxFlat.new()
	normal.bg_color = UiPalette.HUD_COIN_FILL
	normal.border_color = UiPalette.HUD_BLUE_DISC
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(int(STORE_HEIGHT / 2.0))
	normal.content_margin_left = 18
	normal.content_margin_right = 20
	normal.anti_aliasing = true
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.border_color = UiPalette.HUD_BLUE_BRIGHT
	for state: StringName in [&"normal", &"hover", &"focus", &"disabled"]:
		_store.add_theme_stylebox_override(state, normal)
	_store.add_theme_stylebox_override(&"pressed", pressed)
	_store.add_theme_stylebox_override(&"hover_pressed", pressed)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		_store.add_theme_color_override(state, Color.WHITE)
	_store.add_theme_color_override(&"font_disabled_color", UiPalette.HUD_DIM)
	for state: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_hover_pressed_color", &"icon_focus_color"]:
		_store.add_theme_color_override(state, Color.WHITE)
	_store.add_theme_color_override(&"icon_disabled_color", UiPalette.HUD_DIM)


static func _stretch(rect: TextureRect) -> void:
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


static func _vertical(colors: Array[Color], offsets: Array[float]) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray(colors)
	gradient.offsets = PackedFloat32Array(offsets)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 4
	texture.height = 256
	texture.fill_from = Vector2(0, 0)
	texture.fill_to = Vector2(0, 1)
	return texture


static func _radial(color: Color) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(color, UiPalette.HUD_GLOW_ALPHA), Color(color, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 256
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	return texture


# --- Conteúdo ---


func _refresh() -> void:
	_overlay.visible = _creature != null
	_art.texture = null
	for glow: TextureRect in _glows:
		glow.hide()
	if _creature == null:
		return
	var species := GameData.get_species(_creature.species_id)
	var path := CreaturePortrait.SPRITE_PATH % species.slug
	_art.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
	for index: int in mini(species.element_ids.size(), _glows.size()):
		_glows[index].texture = _radial(GameData.get_element(species.element_ids[index]).color)
		_glows[index].show()
	for child: Node in _elements.get_children():
		child.queue_free()
	for element_id: int in species.element_ids:
		var icon := ElementIcon.new()
		icon.icon_size = ELEMENT_ICON
		icon.set_element(element_id)
		_elements.add_child(icon)
	_name.text = _creature.display_name(species)
	_level.text = "Nv. %d" % _creature.level
	_fill_temperament()
	_bond_ratio = clampf(_creature.bond / 255.0, 0.0, 1.0)
	_bond_value.text = "%d%%" % roundi(_bond_ratio * 100.0)
	_layout()


func _fill_temperament() -> void:
	for child: Node in _temperament.get_children():
		child.queue_free()
	var temperament := GameData.get_temperament(_creature.temperament_id)
	if temperament == null:
		return
	var label := Label.new()
	TeamRow._text(label, TEMPERAMENT_FONT, UiPalette.HUD_DIM)
	label.text = temperament.name
	_temperament.add_child(label)
	if temperament.is_neutral():
		return
	_add_stat_mark(temperament.increased_stat_id, true)
	_add_stat_mark(temperament.decreased_stat_id, false)


func _add_stat_mark(stat_id: int, up: bool) -> void:
	var color := UiPalette.HUD_UP if up else UiPalette.HUD_DOWN
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(6, 0)
	gap.mouse_filter = MOUSE_FILTER_IGNORE
	_temperament.add_child(gap)
	var mark := Control.new()
	mark.custom_minimum_size = Vector2(MARK, MARK)
	mark.size_flags_vertical = SIZE_SHRINK_CENTER
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	mark.draw.connect(func() -> void:
		var points := PackedVector2Array([Vector2(0, MARK), Vector2(MARK, MARK), Vector2(MARK / 2.0, 0)]) if up else PackedVector2Array([Vector2(0, 0), Vector2(MARK, 0), Vector2(MARK / 2.0, MARK)])
		mark.draw_colored_polygon(points, color))
	_temperament.add_child(mark)
	var label := Label.new()
	TeamRow._text(label, TEMPERAMENT_FONT, color)
	label.text = GameData.get_row("stats", stat_id).get("short_name", "")
	_temperament.add_child(label)


func _layout() -> void:
	var box := size
	_frame.position = Vector2.ZERO
	_frame.size = box
	_overlay.position = Vector2.ZERO
	_overlay.size = box
	_fill.position = Vector2(EDGE, EDGE)
	_fill.size = box - Vector2(EDGE * 2, EDGE + STEP)
	var inner := _fill.size
	var glows := GLOWS_TWO if _glows[1].visible else GLOWS_ONE
	for index: int in glows.size():
		var glow := glows[index]
		var side := inner.x * glow.z * 2.0
		_glows[index].size = Vector2(side, side)
		_glows[index].position = Vector2(inner.x * glow.x, inner.y * glow.y) - Vector2(side, side) / 2.0
	var bottom := box.y - STEP
	_elements.position = Vector2(SIDE - 6.0, TOP)
	_store.reset_size()
	_store.size = Vector2(_store.get_combined_minimum_size().x, STORE_HEIGHT)
	_store.position = Vector2(box.x - SIDE + 4.0 - _store.size.x, TOP)
	_level.reset_size()
	_temperament.reset_size()
	_name.reset_size()
	_temperament.position = Vector2(SIDE, bottom - 30.0 - _temperament.get_combined_minimum_size().y)
	_level.position = Vector2(SIDE, _temperament.position.y - 4.0 - _level.size.y)
	_name.size = Vector2(box.x * 0.55, _name.get_combined_minimum_size().y)
	_name.position = Vector2(SIDE, _level.position.y + 6.0 - _name.size.y)
	_details.reset_size()
	_details.position = Vector2(box.x - SIDE - _details.size.x, bottom - 28.0 - _details.size.y)
	_bond_bar.size = BOND_BAR
	_bond_bar.position = Vector2(box.x - SIDE - BOND_BAR.x, _details.position.y - 14.0 - BOND_BAR.y)
	_bond.reset_size()
	var bond_size := _bond.get_combined_minimum_size()
	_bond.size = bond_size
	_bond.position = Vector2(box.x - SIDE - bond_size.x, _bond_bar.position.y - 10.0 - bond_size.y)
	_bond_bar.queue_redraw()
	var art_top := inner.y * ART.position.y
	var art_bottom := minf(inner.y * (ART.position.y + ART.size.y), _name.position.y + 12.0)
	_art.size = Vector2(inner.x * ART.size.x, maxf(art_bottom - art_top, 40.0))
	_art.position = Vector2((inner.x - _art.size.x) / 2.0, art_top)
	_art_shadow.position = Vector2.ZERO
	_art_shadow.size = inner
	_art_shadow.queue_redraw()


# --- Desenho ---


func _draw_art_shadow() -> void:
	if _art.texture == null:
		return
	var inner := _art_shadow.size
	var center := Vector2(inner.x * 0.5, _art.position.y + _art.size.y * 0.96)
	var radius := Vector2(minf(inner.x * ART_SHADOW.x / 2.0, _art.size.y * 0.5), inner.y * ART_SHADOW.y)
	var points := PackedVector2Array()
	for step: int in 48:
		var angle := TAU * step / 48.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	_art_shadow.draw_colored_polygon(points, Color(UiPalette.HUD_NAVY_DEEP, SHADOW_ALPHA))


func _draw_bond_bar() -> void:
	var track := Rect2(Vector2.ZERO, _bond_bar.size)
	TeamRow.draw_bar(_bond_bar, track, UiPalette.HUD_TRACK, 1.0)
	TeamRow.draw_bar(_bond_bar, track, UiPalette.HUD_BOND, _bond_ratio)


func _draw_heart(heart: Control) -> void:
	var s := heart.size.x
	var r := s * 0.27
	heart.draw_circle(Vector2(s * 0.29, s * 0.34), r, Color.WHITE, true, -1.0, true)
	heart.draw_circle(Vector2(s * 0.71, s * 0.34), r, Color.WHITE, true, -1.0, true)
	heart.draw_colored_polygon(PackedVector2Array([Vector2(s * 0.04, s * 0.42), Vector2(s * 0.96, s * 0.42), Vector2(s * 0.5, s * 0.92)]), Color.WHITE)
