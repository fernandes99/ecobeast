class_name TeamRow
extends Control
## Um cartão da tela Ecobeasts (.specs/hub-start/20-ecobeasts-screen.md): o degradê da cor do
## 1º Elemento, o rosto no disco com o aro do XP e o selo do nível, o nome com o "LÍDER", as
## estrelas dos Genes, os Elementos, o estado, a barra de HP com os números e o medalhão do
## papel. Vazio, é a vaga tracejada.

signal tapped
signal hold_started(finger_y: float)

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const ItemIconScene := preload("res://ui/components/item_icon.tscn")

const HEIGHT := 108.0
const RADIUS := 26
const EDGE := 3
const STEP := 7
const SHEEN_ALPHA := 0.09
const FACE_INSET := 9.0
const FACE_RING := 8.0
const FACE_LEFT := 14.0
const XP_WIDTH := 6.0
const BADGE := 34.0
const BADGE_INSET := 2.4
const BADGE_FONT := 17
const INFO_LEFT := 20.0
const NAME_FONT := 30
const NAME_GLYPH := 36.0
const TAG_FONT := 14
const TAG_GAP := 10.0
const STAR_RATIO := 0.6
const STARS := 5
const MARK_MAX := 30.0
const MARK_MIN := 22.0
const STATUS_FONT := 15
const HP_HEIGHT := 8.0
const HP_BOTTOM := 9.0
const HP_FONT := 15
const HP_GAP := 10.0
const HP_SAMPLE := "000/000"
const SEAL_WIDTH := 104.0
const SEAL_RIGHT := 12.0
const SEAL_RADIUS := 25.0
const SEAL_RING := 2.5
const SEAL_TINT := 0.16
const SEAL_ICON := 28.0
const SEAL_FONT := 15
const SEAL_GAP := 12.0
const TINT := 0.45
const TINT_END := 0.72
const GLOW := 12
const LIFTED_SHADOW := 22
const VACANT_FONT := 24
const VACANT_HINT_FONT := 16
const VACANT_HINT := "Toque para trazer do Santuário"
const DASH := 12.0
const DASH_GAP := 8.0
const DASH_WIDTH := 2.5
const NO_STATUS := -1
const HELD_ICON_SIZE := 32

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
var _sheen := TextureRect.new()
var _frame := Panel.new()
var _frame_style := StyleBoxFlat.new()
var _content := Control.new()
var _face := CreatureFace.new()
var _badge := Control.new()
var _level := Label.new()
var _name := Label.new()
var _tag := PanelContainer.new()
var _marks := HBoxContainer.new()
var _stars := Control.new()
var _hp_text := Label.new()
var _role_icon := RoleIcon.new()
var _role_name := Label.new()
var _vacant := Control.new()
var _vacant_label := Label.new()
var _vacant_hint := Label.new()
var _star_count := 0
var _role_color := UiPalette.HUD_ICE
var _seal_center := Vector2.ZERO
var _seal_radius := SEAL_RADIUS
var _hp_track := Rect2()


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
	_tag.visible = is_leader and creature != null
	_layout()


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
	for layer: TextureRect in [_gradient, _sheen]:
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_SCALE
		layer.mouse_filter = MOUSE_FILTER_IGNORE
		_fill.add_child(layer)
		layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var sheen := Gradient.new()
	sheen.set_color(0, Color(Color.WHITE, SHEEN_ALPHA))
	sheen.set_color(1, Color(Color.WHITE, 0.0))
	sheen.set_offset(1, 0.5)
	var sheen_texture := GradientTexture2D.new()
	sheen_texture.gradient = sheen
	sheen_texture.fill_from = Vector2(0, 0)
	sheen_texture.fill_to = Vector2(0, 1)
	sheen_texture.width = 4
	sheen_texture.height = 64
	_sheen.texture = sheen_texture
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
	_text(_level, BADGE_FONT, UiPalette.HUD_ICE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level.size = Vector2(BADGE, BADGE)
	_content.add_child(_level)
	_text(_name, NAME_FONT, Color.WHITE)
	_name.clip_text = true
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_content.add_child(_name)
	var tag_style := StyleBoxFlat.new()
	tag_style.bg_color = UiPalette.HUD_COIN_FILL
	tag_style.border_color = UiPalette.HUD_GOLD
	tag_style.set_border_width_all(2)
	tag_style.set_corner_radius_all(12)
	tag_style.content_margin_left = 9
	tag_style.content_margin_right = 9
	tag_style.anti_aliasing = true
	_tag.add_theme_stylebox_override(&"panel", tag_style)
	_tag.mouse_filter = MOUSE_FILTER_IGNORE
	var tag_label := Label.new()
	_text(tag_label, TAG_FONT, UiPalette.HUD_GOLD)
	tag_label.text = "LÍDER"
	_tag.add_child(tag_label)
	_tag.hide()
	_content.add_child(_tag)
	_marks.mouse_filter = MOUSE_FILTER_IGNORE
	_marks.add_theme_constant_override(&"separation", 8)
	_content.add_child(_marks)
	_stars.size_flags_vertical = SIZE_SHRINK_CENTER
	_stars.mouse_filter = MOUSE_FILTER_IGNORE
	_stars.draw.connect(_draw_stars)
	_text(_hp_text, HP_FONT, UiPalette.HUD_DIM)
	_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_content.add_child(_hp_text)
	_role_icon.icon_size = SEAL_ICON
	_content.add_child(_role_icon)
	_text(_role_name, SEAL_FONT, UiPalette.HUD_ICE)
	_role_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(_role_name)


func _build_vacant() -> void:
	_vacant.mouse_filter = MOUSE_FILTER_IGNORE
	_vacant.draw.connect(_draw_vacant)
	add_child(_vacant)
	_text(_vacant_label, VACANT_FONT, UiPalette.HUD_ICE)
	_vacant_label.text = "Vaga livre"
	_vacant.add_child(_vacant_label)
	_text(_vacant_hint, VACANT_HINT_FONT, UiPalette.HUD_DIM)
	_vacant_hint.text = VACANT_HINT
	_vacant.add_child(_vacant_hint)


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
	_tag.visible = _is_leader and filled
	if not filled:
		_layout()
		return
	var species := GameData.get_species(creature.species_id)
	_face.set_species(creature.species_id)
	_face.modulate = CreatureFace.FAINTED_TINT if creature.current_hp <= 0 else Color.WHITE
	_level.text = str(creature.level)
	_name.text = creature.display_name(species)
	_hp_text.text = "%d/%d" % [maxi(creature.current_hp, 0), creature.stats.hp]
	_star_count = UiPalette.GENE_RANK_STARS.get(creature.genes_rank_slug, 0)
	_paint_gradient(species)
	_fill_marks(species)
	var role := GameData.get_species_role(creature.species_id)
	_role_icon.set_role(role.slug if role != null else "")
	_role_name.text = role.name if role != null else "?"
	_role_color = UiPalette.ROLE_COLORS.get(role.slug, UiPalette.HUD_ICE) if role != null else UiPalette.HUD_ICE
	_role_name.add_theme_color_override(&"font_color", _role_color)
	_paint_frame()
	_layout()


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
	for element_id: int in species.element_ids:
		var icon := ElementIcon.new()
		icon.size_flags_vertical = SIZE_SHRINK_CENTER
		icon.set_element(element_id)
		_marks.add_child(icon)
	var held := GameData.get_item(creature.held_item_id) if creature.held_item_id > 0 else null
	if held != null:
		var icon: ItemIcon = ItemIconScene.instantiate()
		icon.icon_size = HELD_ICON_SIZE
		icon.size_flags_vertical = SIZE_SHRINK_CENTER
		icon.set_item(held)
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
	_glow_style.shadow_color = Color(UiPalette.HUD_BLUE_BRIGHT, UiPalette.HUD_GLOW_ALPHA) if lit else Color.TRANSPARENT
	_glow_style.shadow_size = LIFTED_SHADOW if _is_lifted else (GLOW if _is_selected else 0)


func _layout() -> void:
	for part: Control in [_glow, _frame, _content, _vacant]:
		part.position = Vector2.ZERO
		part.size = size
	_fill.position = Vector2(EDGE, EDGE)
	_fill.size = size - Vector2(EDGE * 2, EDGE + STEP)
	var height := size.y - STEP
	var face_box := _face_rect()
	var inner := face_box.grow(-FACE_RING)
	_face.position = inner.position
	_face.size = inner.size
	_badge.position = face_box.end - Vector2(BADGE - 6.0, BADGE - 2.0)
	_level.position = _badge.position + Vector2(0, -1)
	var left := face_box.end.x + INFO_LEFT
	_layout_vacant(face_box, left, height)
	if creature == null:
		return
	var column := size.x - SEAL_RIGHT - SEAL_WIDTH
	var right := column - SEAL_GAP
	_seal_radius = minf(SEAL_RADIUS, height * 0.25)
	_seal_center = Vector2(column + SEAL_WIDTH / 2.0, height * 0.4 + 2.0)
	var icon := minf(SEAL_ICON, _seal_radius * 1.15)
	_role_icon.size = Vector2(icon, icon)
	_role_icon.position = _seal_center - _role_icon.size / 2.0
	_role_name.size = Vector2(SEAL_WIDTH, SEAL_FONT * 1.4)
	_role_name.position = Vector2(column, _seal_center.y + _seal_radius + 2.0)
	var name_top := 4.0 + maxf(height - 81.0, 0.0) * 0.15
	var tag_width := 0.0
	if _tag.visible:
		_tag.reset_size()
		tag_width = _tag.get_combined_minimum_size().x + TAG_GAP
	var name_width := BLACK.get_string_size(_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_FONT).x + 2.0
	_name.position = Vector2(left, name_top)
	_name.size = Vector2(clampf(name_width, 40.0, right - left - tag_width), NAME_FONT * 1.4)
	_tag.position = Vector2(_name.position.x + _name.size.x + TAG_GAP, name_top + NAME_FONT * 0.7 - _tag.get_combined_minimum_size().y / 2.0)
	var hp_top := height - HP_HEIGHT - HP_BOTTOM
	var name_bottom := name_top + NAME_GLYPH
	var mark := clampf(hp_top - name_bottom - 6.0, MARK_MIN, MARK_MAX)
	for child: Node in _marks.get_children():
		var element := child as ElementIcon
		if element != null:
			element.icon_size = int(mark)
	var star := mark * STAR_RATIO
	_stars.custom_minimum_size = Vector2(star * STARS, star)
	_marks.position = Vector2(left, (name_bottom + hp_top) / 2.0 - mark / 2.0)
	_marks.size = Vector2(right - left, mark)
	var number := Vector2(BLACK.get_string_size(HP_SAMPLE, HORIZONTAL_ALIGNMENT_LEFT, -1, HP_FONT).x, HP_FONT * 1.4)
	_hp_track = Rect2(left, hp_top, maxf(right - left - number.x - HP_GAP, 40.0), HP_HEIGHT)
	_hp_text.size = number
	_hp_text.position = Vector2(right - number.x, hp_top + HP_HEIGHT / 2.0 - number.y / 2.0 - 1.0)
	_content.queue_redraw()
	_stars.queue_redraw()


func _layout_vacant(face_box: Rect2, left: float, height: float) -> void:
	_vacant_label.reset_size()
	_vacant_hint.reset_size()
	var label := _vacant_label.get_combined_minimum_size().y
	var hint := _vacant_hint.get_combined_minimum_size().y
	var top := (height - label - hint) / 2.0 + 2.0
	_vacant_label.position = Vector2(left, top)
	_vacant_hint.position = Vector2(left, top + label - 4.0)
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
	_content.draw_circle(center, radius - 2.0, UiPalette.HUD_BLUE_DISC if creature != null else UiPalette.HUD_BLUE, true, -1.0, true)
	if creature != null:
		var ring := radius - 2.0 - XP_WIDTH / 2.0
		var maxed := creature.next_level_xp < 0
		draw_ring(_content, center, ring, XP_WIDTH, creature.xp_ratio(), UiPalette.HUD_GOLD if maxed else UiPalette.XP_LINE)
	_content.draw_circle(center, radius - FACE_RING + 1.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	if creature == null:
		return
	draw_bar(_content, _hp_track, UiPalette.HUD_TRACK, 1.0)
	var ratio := clampf(float(creature.current_hp) / maxi(creature.stats.hp, 1), 0.0, 1.0)
	draw_bar(_content, _hp_track, hp_color(ratio), ratio)
	_content.draw_circle(_seal_center, _seal_radius, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_content.draw_circle(_seal_center, _seal_radius - SEAL_RING, UiPalette.HUD_NAVY.lerp(_role_color, SEAL_TINT), true, -1.0, true)
	_content.draw_arc(_seal_center, _seal_radius - SEAL_RING, 0.0, TAU, 48, _role_color, SEAL_RING, true)


func _draw_badge() -> void:
	var center := Vector2(BADGE, BADGE) / 2.0
	_badge.draw_circle(center, BADGE / 2.0, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	_badge.draw_circle(center, BADGE / 2.0 - 1.5, UiPalette.HUD_BLUE, true, -1.0, true)
	_badge.draw_circle(center, BADGE / 2.0 - BADGE_INSET - 1.5, UiPalette.HUD_NAVY, true, -1.0, true)


func _draw_stars() -> void:
	var star := _stars.size.y
	for index: int in STARS:
		var center := Vector2(star * index + star / 2.0, star / 2.0)
		draw_star(_stars, center, star * 0.5, UiPalette.HUD_GOLD if index < _star_count else UiPalette.HUD_STAR_OFF)


func _draw_vacant() -> void:
	var rect := Rect2(Vector2.ONE * DASH_WIDTH, size - Vector2.ONE * DASH_WIDTH * 2.0)
	_dashed(rounded_outline(rect, RADIUS))
	var face_box := _face_rect().grow(-FACE_RING)
	var center := face_box.get_center()
	var radius := face_box.size.x / 2.0
	var circle := PackedVector2Array()
	for index: int in 48:
		circle.append(center + Vector2.from_angle(TAU * index / 48.0) * radius)
	_dashed(circle)
	var arm := radius * 0.38
	_vacant.draw_line(center - Vector2(arm, 0), center + Vector2(arm, 0), UiPalette.HUD_BLUE_BRIGHT, 4.0, true)
	_vacant.draw_line(center - Vector2(0, arm), center + Vector2(0, arm), UiPalette.HUD_BLUE_BRIGHT, 4.0, true)


func _dashed(points: PackedVector2Array) -> void:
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


## O arco de pontas redondas que enche no sentido horário a partir do alto.
static func draw_ring(canvas: CanvasItem, center: Vector2, radius: float, width: float, ratio: float, color: Color) -> void:
	if ratio <= 0.0:
		return
	var start := -PI / 2.0
	var end := start + TAU * ratio
	canvas.draw_arc(center, radius, start, end, maxi(int(64 * ratio), 4), color, width, true)
	if ratio < 1.0:
		canvas.draw_circle(center + Vector2.from_angle(start) * radius, width / 2.0, color, true, -1.0, true)
		canvas.draw_circle(center + Vector2.from_angle(end) * radius, width / 2.0, color, true, -1.0, true)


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
