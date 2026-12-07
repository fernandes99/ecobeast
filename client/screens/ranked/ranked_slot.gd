class_name RankedSlot
extends Control
## Um Ecobeast do competitivo (competitive/06): o idle de frente da luta (ou o front.png) sobre o
## brilho da cor do Elemento principal e a sombra no chão, com o lugar, o ícone do Elemento, o
## nome e a pílula do nível.

signal pressed

const ICON := 36
const PLACE := 38.0
const LINE := 32.0
const LEVEL_HEIGHT := 32.0
const SHADOW := Vector2(0.32, 0.07)
const SHADOW_ALPHA := 0.45

var art_size := 190
var _glow := TextureRect.new()
var _shadow := Control.new()
var _art := CreatureIdle.new()
var _place := Control.new()
var _place_label := Label.new()
var _element := ElementIcon.new()
var _name := Label.new()
var _level := PanelContainer.new()
var _level_label := Label.new()
var _show_name := true


static func make(species_id: int, level: int, place: int, show_name: bool, art: int) -> RankedSlot:
	var slot := RankedSlot.new()
	slot.art_size = art
	slot._show_name = show_name
	slot.set_creature(species_id, level, place)
	return slot


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_glow)
	_shadow.mouse_filter = MOUSE_FILTER_IGNORE
	_shadow.draw.connect(_draw_shadow)
	add_child(_shadow)
	add_child(_art)
	_place.mouse_filter = MOUSE_FILTER_IGNORE
	_place.draw.connect(func() -> void:
		var center := _place.size / 2.0
		_place.draw_circle(center, PLACE / 2.0, UiPalette.HUD_COIN_EDGE, true, -1.0, true)
		_place.draw_circle(center, PLACE / 2.0 - 3.0, UiPalette.HUD_GOLD, true, -1.0, true))
	ShopStyle.text(_place_label, 22, UiPalette.HUD_BROWN)
	_place_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_place_label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_place.add_child(_place_label)
	add_child(_place)
	_element.icon_size = ICON
	_element.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_element)
	ShopStyle.text(_name, 24, Color.WHITE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.clip_text = true
	add_child(_name)
	_level.add_theme_stylebox_override(&"panel", ProfileHeroCard._pill_style(UiPalette.HUD_COIN_FILL, UiPalette.HUD_BLUE, LEVEL_HEIGHT, 12))
	_level.mouse_filter = MOUSE_FILTER_IGNORE
	ShopStyle.text(_level_label, 18, UiPalette.HUD_ICE, true)
	_level.add_child(_level_label)
	add_child(_level)
	resized.connect(_layout)


func _ready() -> void:
	_layout()


func set_creature(species_id: int, level: int, place: int) -> void:
	var species := GameData.get_species(species_id)
	var element_id := species.element_ids[0] if species != null and not species.element_ids.is_empty() else -1
	var element := GameData.get_element(element_id) if element_id >= 0 else null
	_glow.texture = TeamShowcase._radial(element.color if element != null else UiPalette.HUD_BLUE_BRIGHT)
	_art.set_species(species_id)
	_place.visible = place > 0
	_place_label.text = str(place)
	_element.visible = element_id >= 0
	if element_id >= 0:
		_element.set_element(element_id)
	_name.visible = _show_name
	_name.text = species.name if species != null else ""
	_level_label.text = "Nv. %d" % level
	custom_minimum_size = Vector2(art_size + 24, art_size + 14 + (LINE if _show_name else 0.0) + LEVEL_HEIGHT)
	_layout()


func make_tappable() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			modulate = UiPalette.PRESSED_TINT if event.pressed else Color.WHITE
			if not event.pressed:
				pressed.emit())


func _layout() -> void:
	var center_x := size.x / 2.0
	var floor_y := float(art_size)
	var glow := art_size * 1.25
	_glow.size = Vector2(glow, glow)
	_glow.position = Vector2(center_x, floor_y * 0.55) - _glow.size / 2.0
	_shadow.position = Vector2.ZERO
	_shadow.size = size
	_shadow.queue_redraw()
	var inner := art_size * 0.86
	_art.size = Vector2(inner, inner)
	_art.position = Vector2(center_x - inner / 2.0, floor_y - inner)
	_place.size = Vector2(PLACE, PLACE)
	_place.position = Vector2(2, 0)
	_element.size = Vector2(ICON, ICON)
	_element.position = Vector2(size.x - ICON - 2, 0)
	var y := floor_y + 14.0
	if _show_name:
		_name.size = Vector2(size.x + 24, LINE)
		_name.position = Vector2(-12, y)
		y += LINE
	_level.reset_size()
	_level.size = Vector2(_level.get_combined_minimum_size().x, LEVEL_HEIGHT)
	_level.position = Vector2(center_x - _level.size.x / 2.0, y)
	pivot_offset = size / 2.0


func _draw_shadow() -> void:
	var center := Vector2(_shadow.size.x / 2.0, float(art_size) - 2.0)
	var radius := Vector2(art_size * SHADOW.x, art_size * SHADOW.y)
	var points := PackedVector2Array()
	for step: int in 40:
		var angle := TAU * step / 40.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	_shadow.draw_colored_polygon(points, Color(UiPalette.HUD_NAVY_DEEP, SHADOW_ALPHA))
