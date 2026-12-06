class_name TeamRow
extends Control
## Um cartão da tela Ecobeasts (.specs/hub-start/20-ecobeasts-screen.md): o degradê da cor do
## 1º Elemento, o rosto no disco azul com o selo do nível, o nome, as estrelas dos Genes, os
## Elementos, o estado, a barra de HP, o selo do papel e o "LÍDER". Vazio, é a vaga tracejada.

signal tapped
signal hold_started(finger_y: float)

const BLACK := preload("res://ui/theme/fonts/nunito_black.tres")

const HEIGHT := 108.0
const RADIUS := 26
const EDGE := 3
const STEP := 7
const FACE_INSET := 9.0
const FACE_RING := 7.0
const FACE_LEFT := 14.0
const BADGE := 34.0
const BADGE_INSET := 2.4
const BADGE_FONT := 17
const INFO_LEFT := 24.0
const NAME_FONT := 32
const NAME_TOP := 6.0
const STAR := 19.0
const STARS := 5
const MARKS_TOP := 50.0
const ELEMENT_ICON := 32
const STATUS_FONT := 16
const HP_TOP := 86.0
const HP_WIDTH := 300.0
const HP_HEIGHT := 9.0
const PILL_HEIGHT := 48.0
const PILL_RIGHT := 18.0
const PILL_FONT := 22
const ROLE_ICON := 28.0
const LEADER_FONT := 16
const LEADER_TOP := 4.0
const TINT := 0.45
const TINT_END := 0.72
const GLOW := 12
const LIFTED_SHADOW := 22
const VACANT_FONT := 26
const DASH := 12.0
const DASH_GAP := 8.0
const DASH_WIDTH := 2.5
const NO_STATUS := -1

var creature: CreatureInstance = null
## Segurar levanta o cartão. Sem isso, um toque longo conta como toque.
var can_hold: bool = false

var _is_leader := false
var _is_lifted := false
var _is_selected := false
var _is_pressing := false
var _press_position := Vector2.ZERO
var _hold_timer := Timer.new()
var _glow := Panel.new()
var _glow_style := StyleBoxFlat.new()
var _fill := Panel.new()
var _gradient := TextureRect.new()
var _frame := Panel.new()
var _frame_style := StyleBoxFlat.new()
var _content := Control.new()
var _face := CreatureFace.new()
var _badge := Control.new()
var _level := Label.new()
var _name := Label.new()
var _marks := HBoxContainer.new()
var _stars := Control.new()
var _pill := PanelContainer.new()
var _role_icon := RoleIcon.new()
var _role_name := Label.new()
var _leader := Label.new()
var _vacant := Control.new()
var _vacant_label := Label.new()
var _star_count := 0


func _init() -> void:
	custom_minimum_size = Vector2(0, HEIGHT)
	mouse_filter = MOUSE_FILTER_PASS
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_hold_timer.wait_time = 0.3
	_hold_timer.one_shot = true
	_hold_timer.timeout.connect(_on_hold_timeout)
	add_child(_hold_timer)
	_build_card()
	_build_content()
	_build_vacant()
	resized.connect(_layout)


func _ready() -> void:
	_refresh()


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			_press(button.position)
		elif _is_pressing:
			_end_press()
			if not button.canceled:
				tapped.emit()
		return
	var motion := event as InputEventMouseMotion
	if motion != null and _is_pressing and motion.position.distance_to(_press_position) > TapPanel.TAP_SLOP:
		_end_press()


func set_creature(value: CreatureInstance) -> void:
	creature = value
	if is_node_ready():
		_refresh()


func set_leader(is_leader: bool) -> void:
	_is_leader = is_leader
	_leader.visible = is_leader and creature != null


func set_selected(is_selected: bool) -> void:
	_is_selected = is_selected
	_paint_frame()


func set_lifted(is_lifted: bool) -> void:
	_is_lifted = is_lifted
	z_index = 1 if is_lifted else 0
	_paint_frame()


func _press(point: Vector2) -> void:
	_is_pressing = true
	_press_position = point
	modulate = UiPalette.PRESSED_TINT
	if can_hold:
		_hold_timer.start()


func _end_press() -> void:
	_is_pressing = false
	_hold_timer.stop()
	modulate = Color.WHITE


func _on_hold_timeout() -> void:
	_end_press()
	hold_started.emit(global_position.y + _press_position.y)


# --- Montagem ---


func _build_card() -> void:
	_glow_style.bg_color = Color.TRANSPARENT
	_glow_style.set_corner_radius_all(RADIUS)
	_glow_style.anti_aliasing = true
	_glow.add_theme_stylebox_override(&"panel", _glow_style)
	_glow.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_glow)
	var mask := StyleBoxFlat.new()
	mask.bg_color = Color.WHITE
	mask.set_corner_radius_all(RADIUS)
	mask.anti_aliasing = true
	_fill.add_theme_stylebox_override(&"panel", mask)
	_fill.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fill)
	_gradient.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gradient.stretch_mode = TextureRect.STRETCH_SCALE
	_gradient.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.add_child(_gradient)
	_gradient.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_frame_style.draw_center = false
	_frame_style.set_corner_radius_all(RADIUS)
	_frame_style.anti_aliasing = true
	_frame.add_theme_stylebox_override(&"panel", _frame_style)
	_frame.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_frame)


func _build_content() -> void:
	_content.mouse_filter = MOUSE_FILTER_IGNORE
	_content.draw.connect(_draw_content)
	add_child(_content)
	_face.face_size = int(HEIGHT - FACE_INSET * 2.0 - FACE_RING * 2.0)
	_content.add_child(_face)
	_badge.mouse_filter = MOUSE_FILTER_IGNORE
	_badge.size = Vector2(BADGE, BADGE)
	_badge.draw.connect(_draw_badge)
	_content.add_child(_badge)
	_level.mouse_filter = MOUSE_FILTER_IGNORE
	_text(_level, BADGE_FONT, UiPalette.HUD_ICE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level.size = Vector2(BADGE, BADGE)
	_content.add_child(_level)
	_text(_name, NAME_FONT, Color.WHITE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_content.add_child(_name)
	_marks.mouse_filter = MOUSE_FILTER_IGNORE
	_marks.add_theme_constant_override(&"separation", 8)
	_content.add_child(_marks)
	_stars.custom_minimum_size = Vector2(STAR * STARS, STAR)
	_stars.size_flags_vertical = SIZE_SHRINK_CENTER
	_stars.mouse_filter = MOUSE_FILTER_IGNORE
	_stars.draw.connect(_draw_stars)
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = UiPalette.HUD_COIN_FILL
	pill_style.border_color = UiPalette.HUD_BLUE_DISC
	pill_style.set_border_width_all(2)
	pill_style.set_corner_radius_all(int(PILL_HEIGHT / 2.0))
	pill_style.content_margin_left = 14
	pill_style.content_margin_right = 18
	pill_style.anti_aliasing = true
	_pill.add_theme_stylebox_override(&"panel", pill_style)
	_pill.mouse_filter = MOUSE_FILTER_IGNORE
	var pill_row := HBoxContainer.new()
	pill_row.mouse_filter = MOUSE_FILTER_IGNORE
	pill_row.add_theme_constant_override(&"separation", 10)
	_pill.add_child(pill_row)
	_role_icon.icon_size = ROLE_ICON
	_role_icon.size_flags_vertical = SIZE_SHRINK_CENTER
	pill_row.add_child(_role_icon)
	_text(_role_name, PILL_FONT, Color.WHITE)
	_role_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pill_row.add_child(_role_name)
	_content.add_child(_pill)
	_text(_leader, LEADER_FONT, UiPalette.HUD_GOLD)
	_leader.text = "LÍDER"
	_leader.hide()
	_content.add_child(_leader)


func _build_vacant() -> void:
	_vacant.mouse_filter = MOUSE_FILTER_IGNORE
	_vacant.draw.connect(_draw_vacant)
	add_child(_vacant)
	_text(_vacant_label, VACANT_FONT, UiPalette.HUD_DIM)
	_vacant_label.text = "+ Vaga livre"
	_vacant_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_vacant_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_vacant.add_child(_vacant_label)
	_vacant_label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)


static func _text(label: Label, font_size: int, color: Color) -> void:
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", BLACK)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)


# --- Conteúdo ---


func _refresh() -> void:
	var filled := creature != null
	for part: Control in [_glow, _fill, _frame, _content]:
		part.visible = filled
	_vacant.visible = not filled
	_leader.visible = _is_leader and filled
	if not filled:
		return
	var species := GameData.get_species(creature.species_id)
	_face.set_species(creature.species_id)
	_face.modulate = CreatureFace.FAINTED_TINT if creature.current_hp <= 0 else Color.WHITE
	_level.text = str(creature.level)
	_name.text = creature.display_name(species)
	_star_count = UiPalette.GENE_RANK_STARS.get(creature.genes_rank_slug, 0)
	_paint_gradient(species)
	_fill_marks(species)
	var role := GameData.get_species_role(creature.species_id)
	_role_icon.set_role(role.slug if role != null else "")
	_role_name.text = role.name if role != null else "?"
	_paint_frame()
	_layout()
	_content.queue_redraw()


func _paint_gradient(species: CreatureSpecies) -> void:
	var first := GameData.get_element(species.element_ids[0]) if not species.element_ids.is_empty() else null
	var tint := UiPalette.HUD_NAVY.lerp(first.color, TINT) if first != null else UiPalette.HUD_NAVY
	var gradient := Gradient.new()
	gradient.set_color(0, tint)
	gradient.set_color(1, UiPalette.HUD_NAVY)
	gradient.set_offset(1, TINT_END)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 256
	texture.height = 4
	_gradient.texture = texture


func _fill_marks(species: CreatureSpecies) -> void:
	for child: Node in _marks.get_children():
		_marks.remove_child(child)
		if child != _stars:
			child.queue_free()
	_marks.add_child(_stars)
	_stars.queue_redraw()
	for element_id: int in species.element_ids:
		var icon := ElementIcon.new()
		icon.icon_size = ELEMENT_ICON
		icon.size_flags_vertical = SIZE_SHRINK_CENTER
		icon.set_element(element_id)
		_marks.add_child(icon)
	if creature.status_condition_id != NO_STATUS:
		var status: Dictionary = GameData.catalog.get_row("status_conditions", creature.status_condition_id)
		var chip := PanelContainer.new()
		chip.mouse_filter = MOUSE_FILTER_IGNORE
		chip.size_flags_vertical = SIZE_SHRINK_CENTER
		var style := StyleBoxFlat.new()
		style.bg_color = UiPalette.HUD_COIN_FILL
		style.set_corner_radius_all(12)
		style.content_margin_left = 10
		style.content_margin_right = 10
		style.anti_aliasing = true
		chip.add_theme_stylebox_override(&"panel", style)
		var label := Label.new()
		_text(label, STATUS_FONT, UiPalette.WARNING)
		label.text = status["name"]
		chip.add_child(label)
		_marks.add_child(chip)


func _paint_frame() -> void:
	var lit := _is_selected or _is_lifted
	_frame_style.border_color = UiPalette.HUD_BLUE_BRIGHT if lit else UiPalette.HUD_NAVY_DEEP
	_frame_style.set_border_width_all(EDGE)
	_frame_style.border_width_bottom = EDGE if lit else STEP
	_glow_style.shadow_color = Color(UiPalette.HUD_BLUE_BRIGHT, 0.55) if lit else Color.TRANSPARENT
	_glow_style.shadow_size = LIFTED_SHADOW if _is_lifted else (GLOW if _is_selected else 0)


func _layout() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	for part: Control in [_glow, _frame, _content, _vacant]:
		part.position = Vector2.ZERO
		part.size = size
	_fill.position = Vector2(EDGE, EDGE)
	_fill.size = size - Vector2(EDGE * 2, EDGE + STEP)
	var face_box := _face_rect()
	var inner := face_box.grow(-FACE_RING)
	_face.position = inner.position
	_face.size = inner.size
	_badge.position = face_box.end - Vector2(BADGE - 6.0, BADGE - 2.0)
	_level.position = _badge.position + Vector2(0, -1)
	var left := face_box.end.x + INFO_LEFT
	_pill.reset_size()
	var pill_size := Vector2(_pill.get_combined_minimum_size().x, PILL_HEIGHT)
	_pill.size = pill_size
	_pill.position = Vector2(rect.size.x - PILL_RIGHT - pill_size.x, (rect.size.y - STEP - pill_size.y) / 2.0 + 2.0)
	_name.position = Vector2(left, NAME_TOP)
	_name.size = Vector2(maxf(_pill.position.x - left - 8.0, 40.0), NAME_FONT * 1.4)
	_marks.position = Vector2(left, MARKS_TOP)
	_marks.size = Vector2(_pill.position.x - left, ELEMENT_ICON)
	_leader.reset_size()
	_leader.position = Vector2(rect.size.x - PILL_RIGHT - 4.0 - _leader.size.x, LEADER_TOP)
	_content.queue_redraw()
	_vacant.queue_redraw()


func _face_rect() -> Rect2:
	var side := size.y - STEP - FACE_INSET * 2.0 + 4.0
	return Rect2(FACE_LEFT, FACE_INSET - 2.0, side, side)


# --- Desenho ---


func _draw_content() -> void:
	var face_box := _face_rect()
	var center := face_box.get_center()
	var radius := face_box.size.x / 2.0
	_content.draw_circle(center, radius, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_content.draw_circle(center, radius - 2.0, UiPalette.HUD_BLUE, true, -1.0, true)
	_content.draw_circle(center, radius - FACE_RING + 1.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	if creature == null:
		return
	var left := face_box.end.x + INFO_LEFT
	var width := minf(HP_WIDTH, _pill.position.x - left - 16.0)
	var top := minf(HP_TOP, size.y - STEP - HP_HEIGHT - 8.0)
	var track := Rect2(left, top, width, HP_HEIGHT)
	draw_bar(_content, track, UiPalette.HUD_TRACK, 1.0)
	var ratio := clampf(float(creature.current_hp) / maxi(creature.stats.hp, 1), 0.0, 1.0)
	draw_bar(_content, track, hp_color(ratio), ratio)


func _draw_badge() -> void:
	var center := Vector2(BADGE, BADGE) / 2.0
	_badge.draw_circle(center, BADGE / 2.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_badge.draw_circle(center, BADGE / 2.0 - 1.5, UiPalette.HUD_BLUE, true, -1.0, true)
	_badge.draw_circle(center, BADGE / 2.0 - BADGE_INSET - 1.5, UiPalette.HUD_NAVY, true, -1.0, true)


func _draw_stars() -> void:
	for index: int in STARS:
		var center := Vector2(STAR * index + STAR / 2.0, STAR / 2.0)
		draw_star(_stars, center, STAR * 0.5, UiPalette.HUD_GOLD if index < _star_count else UiPalette.HUD_STAR_OFF)


func _draw_vacant() -> void:
	var rect := Rect2(Vector2.ONE * DASH_WIDTH, size - Vector2.ONE * DASH_WIDTH * 2.0)
	var points := rounded_outline(rect, RADIUS)
	var walked := 0.0
	for index: int in points.size():
		var from := points[index]
		var to := points[(index + 1) % points.size()]
		var length := from.distance_to(to)
		var at := 0.0
		while at < length:
			var phase := fmod(walked + at, DASH + DASH_GAP)
			var piece := minf((DASH - phase) if phase < DASH else (DASH + DASH_GAP - phase), length - at)
			if phase < DASH:
				_vacant.draw_line(from.lerp(to, at / length), from.lerp(to, (at + piece) / length), UiPalette.HUD_BLUE, DASH_WIDTH, true)
			at += maxf(piece, 0.01)
		walked += length


## A barra fina de cantos redondos, cheia até `ratio`.
static func draw_bar(canvas: CanvasItem, track: Rect2, color: Color, ratio: float) -> void:
	if ratio <= 0.0:
		return
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(int(track.size.y / 2.0))
	style.anti_aliasing = true
	canvas.draw_style_box(style, Rect2(track.position, Vector2(maxf(track.size.x * ratio, track.size.y), track.size.y)))


## A cor da vida, do verde ao laranja e ao vermelho, como o anel do `CreatureFace`.
static func hp_color(ratio: float) -> Color:
	if ratio > HpBar.MID_RATIO:
		return UiPalette.HP_HIGH
	if ratio > HpBar.LOW_RATIO:
		return UiPalette.HP_ORANGE
	return UiPalette.HP_LOW


static func draw_star(canvas: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index: int in 10:
		var angle := -PI / 2.0 + index * PI / 5.0
		var r := radius if index % 2 == 0 else radius * 0.45
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	canvas.draw_colored_polygon(points, color)


## Os pontos do contorno de um retângulo de cantos redondos, no sentido horário.
static func rounded_outline(rect: Rect2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var corners: Array[Vector2] = [
		Vector2(rect.end.x - radius, rect.position.y + radius),
		Vector2(rect.end.x - radius, rect.end.y - radius),
		Vector2(rect.position.x + radius, rect.end.y - radius),
		Vector2(rect.position.x + radius, rect.position.y + radius),
	]
	for corner: int in 4:
		var start := -PI / 2.0 + corner * PI / 2.0
		for step: int in 9:
			var angle := start + step * PI / 16.0
			points.append(corners[corner] + Vector2(cos(angle), sin(angle)) * radius)
	return points
