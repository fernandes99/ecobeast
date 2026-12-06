class_name RefugeRow
extends Control
## Um cartão da equipe no Refúgio azul (.specs/hub-start/26-refuge-screen.md): o degradê da
## cor do 1º Elemento, o rosto com o anel de HP e o selo do nível, o nome, a etiqueta do
## estado, as barras de HP e de PP com os números e o selo à direita: o "+" vermelho de quem
## precisa de cura, o ✓ verde de quem está pronto.

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")

const HEIGHT := 132.0
const RADIUS := 26.0
const STEP := 7.0
const TINT := 0.4
const FACE := 92
const FACE_LEFT := 16.0
const BADGE := 34.0
const BADGE_EDGE := 3.0
const BADGE_FONT := 17
const INFO_LEFT := 128.0
const INFO_RIGHT := 112.0
const NAME_TOP := 14.0
const NAME_HEIGHT := 40.0
const NAME_FONT := 28
const STATUS_GAP := 12.0
const STATUS_TOP := 9.0
const STATUS_FONT := 15
const STATUS_RADIUS := 12
const STATUS_ALPHA := 0.25
const BAR_HEIGHT := 10.0
const BAR_LABEL := 34.0
const BAR_NUMBERS := 74.0
const BAR_FONT := 16
const BAR_TEXT_DROP := 4.0
const HP_TOP := 62.0
const PP_TOP := 92.0
const SEAL := 64.0
const SEAL_RIGHT := 24.0
const SEAL_EDGE := 3.0
const SEAL_DARKEN := 0.55
const SEAL_LINE := 6.0
const CROSS := Vector2(26.0, 8.0)
const CHECK: Array[Vector2] = [Vector2(-12.0, 1.0), Vector2(-3.0, 10.0), Vector2(13.0, -9.0)]
const NO_STATUS := -1

var creature: CreatureInstance = null

var _face := CreatureFace.new()
var _badge := Control.new()
var _level := Label.new()
var _name := Label.new()
var _status := PanelContainer.new()
var _status_label := Label.new()
var _bars := Control.new()
var _seal := Control.new()
var _back := Panel.new()
var _hp := Vector2i.ZERO
var _pp := Vector2i.ZERO


func _init() -> void:
	custom_minimum_size.y = HEIGHT
	mouse_filter = MOUSE_FILTER_IGNORE
	_back.mouse_filter = MOUSE_FILTER_IGNORE
	_back.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_back)
	_face.face_size = FACE
	_face.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_face)
	_badge.size = Vector2(BADGE, BADGE)
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	_badge.draw.connect(_draw_badge)
	add_child(_badge)
	ShopStyle.text(_level, BADGE_FONT, Color.WHITE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level.size = _badge.size
	_badge.add_child(_level)
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	add_child(_name)
	var status_style := StyleBoxFlat.new()
	status_style.bg_color = Color(UiPalette.HUD_DOWN, STATUS_ALPHA)
	status_style.set_corner_radius_all(STATUS_RADIUS)
	status_style.content_margin_left = 10
	status_style.content_margin_right = 10
	_status.add_theme_stylebox_override(&"panel", status_style)
	_status.mouse_filter = MOUSE_FILTER_IGNORE
	ShopStyle.text(_status_label, STATUS_FONT, UiPalette.HUD_DOWN)
	_status.add_child(_status_label)
	add_child(_status)
	_bars.mouse_filter = MOUSE_FILTER_IGNORE
	_bars.draw.connect(_draw_bars)
	add_child(_bars)
	_seal.mouse_filter = MOUSE_FILTER_IGNORE
	_seal.draw.connect(_draw_seal)
	add_child(_seal)
	resized.connect(_layout)


func set_creature(value: CreatureInstance) -> void:
	creature = value
	var species := GameData.get_species(creature.species_id)
	var tint := UiPalette.HUD_NAVY
	if not species.element_ids.is_empty():
		tint = UiPalette.HUD_NAVY.lerp(GameData.get_element(species.element_ids[0]).color, TINT)
	var body: Array[Color] = [tint, UiPalette.HUD_NAVY]
	_back.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, RADIUS, STEP))
	_face.set_creature(creature)
	_level.text = str(creature.level)
	_name.text = creature.display_name(species)
	_hp = Vector2i(creature.current_hp, creature.stats.hp)
	_pp = Vector2i.ZERO
	for slot: SkillSlot in creature.skills:
		_pp += Vector2i(slot.current_pp, GameData.get_skill(slot.skill_id).max_pp)
	_status.visible = creature.status_condition_id != NO_STATUS
	if _status.visible:
		_status_label.text = GameData.catalog.get_row("status_conditions", creature.status_condition_id)["name"]
	_bars.queue_redraw()
	_seal.queue_redraw()
	_layout()


## Pronto: o HP e o PP cheios e sem estado. A mesma conta acende o Curar todos.
static func needs_healing(target: CreatureInstance) -> bool:
	if target.current_hp < target.stats.hp or target.status_condition_id != NO_STATUS:
		return true
	for slot: SkillSlot in target.skills:
		if slot.current_pp < GameData.get_skill(slot.skill_id).max_pp:
			return true
	return false


func _layout() -> void:
	var face_top := (size.y - FACE) / 2.0
	_face.position = Vector2(FACE_LEFT, face_top)
	_badge.position = Vector2(FACE_LEFT + FACE - BADGE + 6.0, face_top + FACE - BADGE + 2.0)
	_name.position = Vector2(INFO_LEFT, NAME_TOP)
	_name.size = Vector2(_name.get_combined_minimum_size().x, NAME_HEIGHT)
	_status.position = Vector2(_name.position.x + _name.size.x + STATUS_GAP, NAME_TOP + STATUS_TOP)
	_status.size = _status.get_combined_minimum_size()
	_bars.position = Vector2(INFO_LEFT, 0.0)
	_bars.size = Vector2(size.x - INFO_LEFT - INFO_RIGHT, size.y)
	_seal.size = Vector2(SEAL, SEAL)
	_seal.position = Vector2(size.x - SEAL_RIGHT - SEAL, (size.y - SEAL) / 2.0)


func _draw_badge() -> void:
	var center := _badge.size / 2.0
	_badge.draw_circle(center, BADGE / 2.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_badge.draw_circle(center, BADGE / 2.0 - BADGE_EDGE, UiPalette.HUD_BLUE, true, -1.0, true)


func _draw_bars() -> void:
	if creature == null:
		return
	_draw_bar(HP_TOP, "HP", _hp, _hp_color())
	_draw_bar(PP_TOP, "PP", _pp, UiPalette.HUD_GEAR)


func _draw_bar(top: float, label: String, value: Vector2i, color: Color) -> void:
	var baseline := top + BAR_HEIGHT + BAR_TEXT_DROP
	_bars.draw_string(BLACK, Vector2(0.0, baseline), label, HORIZONTAL_ALIGNMENT_LEFT, -1, BAR_FONT, UiPalette.HUD_DIM)
	var track := Rect2(BAR_LABEL, top, _bars.size.x - BAR_LABEL - BAR_NUMBERS, BAR_HEIGHT)
	_bars.draw_rect(track, UiPalette.HUD_TRACK)
	var ratio := clampf(float(value.x) / maxf(value.y, 1.0), 0.0, 1.0)
	if ratio > 0.0:
		_bars.draw_rect(Rect2(track.position, Vector2(track.size.x * ratio, BAR_HEIGHT)), color)
	var numbers := "%d/%d" % [value.x, value.y]
	_bars.draw_string(BLACK, Vector2(track.end.x, baseline), numbers, HORIZONTAL_ALIGNMENT_RIGHT, BAR_NUMBERS, BAR_FONT, Color.WHITE)


func _hp_color() -> Color:
	var ratio := float(_hp.x) / maxf(_hp.y, 1.0)
	if ratio <= CreatureFace.HP_STOPS[0]:
		return UiPalette.HP_LOW
	if ratio <= CreatureFace.HP_STOPS[1]:
		return UiPalette.HP_ORANGE
	return UiPalette.HP_HIGH


func _draw_seal() -> void:
	if creature == null:
		return
	var tired := needs_healing(creature)
	var color := UiPalette.HUD_DOWN if tired else UiPalette.HUD_UP
	var center := _seal.size / 2.0
	var radius := SEAL / 2.0
	_seal.draw_circle(center, radius, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_seal.draw_circle(center, radius - SEAL_EDGE, color.darkened(SEAL_DARKEN), true, -1.0, true)
	_seal.draw_arc(center, radius - SEAL_EDGE - 1.0, 0.0, TAU, 48, color, SEAL_EDGE, true)
	if tired:
		_seal.draw_rect(Rect2(center - CROSS / 2.0, CROSS), color)
		var upright := Vector2(CROSS.y, CROSS.x)
		_seal.draw_rect(Rect2(center - upright / 2.0, upright), color)
	else:
		var points := PackedVector2Array()
		for point: Vector2 in CHECK:
			points.append(center + point)
		_seal.draw_polyline(points, color, SEAL_LINE, true)
