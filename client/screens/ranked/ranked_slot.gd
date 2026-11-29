class_name RankedSlot
extends Control

## Um Ecobeast do competitivo (competitive/05): o corpo inteiro sobre o degradê circular da cor
## do Elemento principal, com o lugar, o ícone do Elemento, o nome e o nível.

signal pressed

const FRONT_PATH := "res://assets/creatures/%s/front.png"
const GLOW_LIGHTEN := 0.35
const GLOW_STOPS: Array[Vector2] = [Vector2(0.0, 0.48), Vector2(0.62, 0.22), Vector2(1.0, 0.0)]
const ICON := 40
const PLACE := 40
const LINE := 34

var art_size := 190
var _glow := TextureRect.new()
var _art := TextureRect.new()
var _place := PanelContainer.new()
var _place_label := RankedUi.outlined("", 24, UiPalette.RANKED_MEDAL_EDGE)
var _element := ElementIcon.new()
var _name := RankedUi.outlined("", 24)
var _level := PanelContainer.new()
var _level_label := RankedUi.outlined("", 20)
var _show_name := true


static func make(species_id: int, level: int, place: int, show_name: bool, art: int) -> RankedSlot:
	var slot := RankedSlot.new()
	slot.art_size = art
	slot._show_name = show_name
	slot.set_creature(species_id, level, place)
	return slot


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for node: TextureRect in [_glow, _art]:
		node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		node.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(node)
	var place_style := StyleBoxFlat.new()
	place_style.bg_color = UiPalette.RANKED_GLORY_BORDER
	place_style.set_corner_radius_all(PLACE / 2)
	_place.add_theme_stylebox_override(&"panel", place_style)
	_place.mouse_filter = MOUSE_FILTER_IGNORE
	_place_label.remove_theme_constant_override(&"outline_size")
	_place.add_child(_place_label)
	add_child(_place)
	_element.icon_size = ICON
	add_child(_element)
	add_child(_name)
	var level_style := StyleBoxFlat.new()
	level_style.bg_color = UiPalette.RANKED_ICON_BOX
	level_style.set_corner_radius_all(14)
	level_style.content_margin_left = 14
	level_style.content_margin_right = 14
	_level.add_theme_stylebox_override(&"panel", level_style)
	_level.mouse_filter = MOUSE_FILTER_IGNORE
	_level.add_child(_level_label)
	add_child(_level)
	resized.connect(_layout)
	_level.minimum_size_changed.connect(_layout)
	_name.minimum_size_changed.connect(_layout)


func _ready() -> void:
	_layout()


func set_creature(species_id: int, level: int, place: int) -> void:
	var species := GameData.get_species(species_id)
	var element_id := species.element_ids[0] if species != null and not species.element_ids.is_empty() else -1
	var element := GameData.get_element(element_id) if element_id >= 0 else null
	_glow.texture = glow_texture(element.color if element != null else UiPalette.TEXT_SECONDARY)
	var path := FRONT_PATH % (species.slug if species != null else "")
	_art.texture = load(path) as Texture2D if species != null and ResourceLoader.exists(path) else null
	_place.visible = place > 0
	_place_label.text = str(place)
	_element.visible = element_id >= 0
	if element_id >= 0:
		_element.set_element(element_id)
	_name.visible = _show_name
	_name.text = species.name if species != null else ""
	_level_label.text = "Nv. %d" % level
	var height := art_size + LINE + (LINE if _show_name else 0) + 8
	custom_minimum_size = Vector2(art_size + 30, height)
	_layout()


## O círculo da cor do Elemento, clareada, forte no meio e sumindo na borda (RF-07).
static func glow_texture(color: Color) -> GradientTexture2D:
	var light := color.lerp(Color.WHITE, GLOW_LIGHTEN)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array(GLOW_STOPS.map(func(stop: Vector2) -> float: return stop.x))
	gradient.colors = PackedColorArray(GLOW_STOPS.map(func(stop: Vector2) -> Color: return Color(light, stop.y)))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 128
	texture.height = 128
	return texture


func make_tappable() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			pressed.emit())


func _layout() -> void:
	var center_x := size.x / 2.0
	var glow := art_size * 1.3
	_glow.size = Vector2(glow, glow)
	_glow.position = Vector2(center_x - glow / 2.0, art_size / 2.0 - glow / 2.0 + 6)
	_art.size = Vector2(art_size, art_size)
	_art.position = Vector2(center_x - art_size / 2.0, 6)
	_place.size = Vector2(PLACE, PLACE)
	_place.position = Vector2(4, 0)
	_element.size = Vector2(ICON, ICON)
	_element.position = Vector2(size.x - ICON - 4, 0)
	var y := art_size + 10.0
	if _show_name:
		_name.size = Vector2(size.x + 40, LINE)
		_name.position = Vector2(-20, y)
		y += LINE
	_level.size = _level.get_combined_minimum_size()
	_level.position = Vector2(center_x - _level.size.x / 2.0, y)
	pivot_offset = size / 2.0
