class_name ShowcaseControls
extends Control
## A placa, as setas e os pontos da vitrine da Home (.specs/hub-start/31-home-showcase.md,
## RF-03 e RF-04). Fica no palco da Home, por cima da vitrine, presa aos pés do Ecobeast.

signal plate_pressed
signal step(direction: int)

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const BOLD := preload("res://ui/theme/fonts/figtree_bold.tres")

const PLATE := Vector2(300.0, 84.0)
const PLATE_ABOVE_FEET := 503.0
const PLATE_RADIUS := 20
const PLATE_ALPHA := 0.6
const ICON := 36
const ICON_LEFT := 16.0
const ICON_TOP := 12.0
const NAME_LEFT := 62.0
const NAME_FONT := 30
const LEVEL_FONT := 21
const LEVEL_RIGHT := 22.0
const TEXT_MIDDLE := 31.0
const BAR_SIDE := 22.0
const HP_BAR := 6.0
const XP_BAR := 4.0
const HP_FROM_BOTTOM := 24.0
const XP_FROM_BOTTOM := 13.0
const TRACK_ALPHA := 0.15

const DOT := 10.0
const DOT_STEP := 22.0
const DOTS_GAP := 20.0
const DOT_OFF_ALPHA := 0.35

const ARROW := 52.0
const ARROW_FROM_EDGE := 60.0
const ARROW_ABOVE_FEET := 190.0
const ARROW_ALPHA := 0.6
const CHEVRON := Vector2(9.0, 16.0)
const CHEVRON_WIDTH := 5.0

var _plate := TapPanel.new()
var _element := ElementIcon.new()
var _name := Label.new()
var _level := Label.new()
var _bars := Control.new()
var _dots := Control.new()
var _arrows: Array[Button] = []
var _hp_ratio := 0.0
var _xp_ratio := 0.0
var _index := 0
var _count := 0
var _feet := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(UiPalette.HUD_NAVY_DEEP, PLATE_ALPHA)
	style.set_corner_radius_all(PLATE_RADIUS)
	style.anti_aliasing = true
	_plate.add_theme_stylebox_override(&"panel", style)
	_plate.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_plate.custom_minimum_size = PLATE
	_plate.pressed.connect(plate_pressed.emit)
	add_child(_plate)
	var inside := Control.new()
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	_plate.add_child(inside)
	_element.icon_size = ICON
	_element.mouse_filter = MOUSE_FILTER_IGNORE
	_element.position = Vector2(ICON_LEFT, ICON_TOP)
	inside.add_child(_element)
	_text(_name, BLACK, NAME_FONT, UiPalette.HUD_ICE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	inside.add_child(_name)
	_text(_level, BOLD, LEVEL_FONT, UiPalette.HUD_DIM)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	inside.add_child(_level)
	_bars.mouse_filter = MOUSE_FILTER_IGNORE
	_bars.draw.connect(_draw_bars)
	inside.add_child(_bars)
	_dots.mouse_filter = MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_dots)
	add_child(_dots)
	for direction: int in [-1, 1]:
		_arrows.append(_make_arrow(direction))
	resized.connect(_layout)


func set_creature(creature: CreatureInstance, index: int, count: int) -> void:
	_index = index
	_count = count
	_plate.visible = creature != null
	_dots.visible = count > 1
	for arrow: Button in _arrows:
		arrow.visible = count > 1
	if creature != null:
		var species := GameData.get_species(creature.species_id)
		_element.visible = not species.element_ids.is_empty()
		if _element.visible:
			_element.set_element(species.element_ids[0])
		_name.text = creature.display_name(species)
		_level.text = "Nv. %d" % creature.level
		_hp_ratio = clampf(float(creature.current_hp) / maxi(creature.stats.hp, 1), 0.0, 1.0)
		_xp_ratio = creature.xp_ratio()
	_bars.queue_redraw()
	_dots.queue_redraw()
	_layout()


## Os pés do Ecobeast, na altura deste palco.
func place(feet: float) -> void:
	_feet = feet
	_layout()


func _layout() -> void:
	var plate_top := _feet - PLATE_ABOVE_FEET
	_plate.size = PLATE
	_plate.position = Vector2((size.x - PLATE.x) / 2.0, plate_top).round()
	_level.reset_size()
	_level.position = Vector2(PLATE.x - LEVEL_RIGHT - _level.size.x, TEXT_MIDDLE - _level.size.y / 2.0)
	_name.reset_size()
	_name.size.x = _level.position.x - NAME_LEFT - 8.0
	_name.position = Vector2(NAME_LEFT, TEXT_MIDDLE - _name.size.y / 2.0)
	_bars.position = Vector2.ZERO
	_bars.size = PLATE
	var width := (_count - 1) * DOT_STEP + DOT
	_dots.size = Vector2(width, DOT)
	_dots.position = Vector2((size.x - width) / 2.0, plate_top + PLATE.y + DOTS_GAP - DOT / 2.0).round()
	var middle := _feet - ARROW_ABOVE_FEET
	_arrows[0].position = Vector2(ARROW_FROM_EDGE - ARROW / 2.0, middle - ARROW / 2.0).round()
	_arrows[1].position = Vector2(size.x - ARROW_FROM_EDGE - ARROW / 2.0, middle - ARROW / 2.0).round()


func _draw_bars() -> void:
	var left := BAR_SIDE
	var width := PLATE.x - BAR_SIDE * 2.0
	_bar(Rect2(left, PLATE.y - HP_FROM_BOTTOM, width, HP_BAR), _hp_ratio, TeamRow.hp_color(_hp_ratio))
	_bar(Rect2(left, PLATE.y - XP_FROM_BOTTOM, width, XP_BAR), _xp_ratio, UiPalette.HUD_BLUE_BRIGHT)


func _bar(track: Rect2, ratio: float, color: Color) -> void:
	_pill(track, Color(Color.WHITE, TRACK_ALPHA))
	if ratio > 0.0:
		_pill(Rect2(track.position, Vector2(maxf(track.size.x * ratio, track.size.y), track.size.y)), color)


func _pill(rect: Rect2, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(rect.size.y / 2.0))
	style.anti_aliasing = true
	_bars.draw_style_box(style, rect)


func _draw_dots() -> void:
	for dot: int in _count:
		var color := UiPalette.HUD_ICE if dot == _index else Color(Color.WHITE, DOT_OFF_ALPHA)
		_dots.draw_circle(Vector2(DOT / 2.0 + dot * DOT_STEP, DOT / 2.0), DOT / 2.0, color, true, -1.0, true)


func _make_arrow(direction: int) -> Button:
	var arrow := Button.new()
	arrow.custom_minimum_size = Vector2(ARROW, ARROW)
	arrow.size = Vector2(ARROW, ARROW)
	arrow.focus_mode = FOCUS_NONE
	arrow.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var disc := StyleBoxFlat.new()
	disc.bg_color = Color(UiPalette.HUD_NAVY_DEEP, ARROW_ALPHA)
	disc.set_corner_radius_all(int(ARROW / 2.0))
	disc.anti_aliasing = true
	var pressed := disc.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(UiPalette.HUD_NAVY_DEEP, 0.85)
	for state: StringName in [&"normal", &"hover", &"focus", &"disabled"]:
		arrow.add_theme_stylebox_override(state, disc)
	arrow.add_theme_stylebox_override(&"pressed", pressed)
	arrow.add_theme_stylebox_override(&"hover_pressed", pressed)
	var chevron := Control.new()
	chevron.mouse_filter = MOUSE_FILTER_IGNORE
	chevron.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	chevron.draw.connect(func() -> void:
		var center := chevron.size / 2.0
		var tip := Vector2(CHEVRON.x * direction, 0.0) / 2.0
		var back := Vector2(-CHEVRON.x * direction / 2.0, CHEVRON.y / 2.0)
		chevron.draw_polyline(PackedVector2Array([center + back - Vector2(0.0, CHEVRON.y), center + tip, center + back]), UiPalette.HUD_ICE, CHEVRON_WIDTH, true))
	arrow.add_child(chevron)
	arrow.pressed.connect(step.emit.bind(direction))
	add_child(arrow)
	return arrow


static func _text(label: Label, font: Font, font_size: int, color: Color) -> void:
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	label.mouse_filter = MOUSE_FILTER_IGNORE
