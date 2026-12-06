class_name HubCreatureCard
extends Control
## A etiqueta do Ecobeast em destaque na ilha da Home (.specs/hub-start/18-blue-hud.md, RF-08):
## os Elementos, o nome, o nível, o HP e a seta, com o bico apontando para ele. Tocar abre a
## tela do Ecobeast.

signal pressed

const BLACK := preload("res://ui/theme/fonts/figtree_black.tres")
const BOLD := preload("res://ui/theme/fonts/figtree_bold.tres")

const WIDTH := 300.0
const BODY := 78.0
const TAIL := 12.0
const TAIL_HALF := 11.0
const TAIL_MARGIN := 30.0
const RADIUS := 18
const EDGE := 2
const FILL_ALPHA := 0.92
const PAD := 14.0
const ICON := 30
const ICON_GAP := 4.0
const NAME_FONT := 21
const LEVEL_PILL := Vector2(66.0, 26.0)
const LEVEL_FONT := 15
## A fonte sobra embaixo das letras: os números sobem para o meio da pílula e da barra.
const LEVEL_NUDGE := 4.0
const HP_NUDGE := 6.0
const ARROW_AREA := 34.0
const ARROW_HALF := 7.0
const DIVIDER := Color(1.0, 1.0, 1.0, 0.1)
const BAR_Y := 54.0
const BAR_HEIGHT := 8.0
const BAR_TRACK := Color(1.0, 1.0, 1.0, 0.1)
const HP_TEXT_WIDTH := 64.0
const HP_FONT := 14
const HP_MID := 0.5
const HP_LOW := 0.2
const PRESSED := Color(0.8, 0.85, 0.95)
const TAP_SLOP := 24.0
const POP_SECONDS := 0.18
const FADE_SECONDS := 0.1

var _box := StyleBoxFlat.new()
var _icons := HBoxContainer.new()
var _name := Label.new()
var _level := Label.new()
var _hp := Label.new()
var _ratio := 1.0
var _tail_x := WIDTH / 2.0
var _press := Vector2.INF
var _tween: Tween = null


func _init() -> void:
	custom_minimum_size = Vector2(WIDTH, BODY + TAIL)
	size = custom_minimum_size
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_box.bg_color = Color(UiPalette.HUD_NAVY_DEEP, FILL_ALPHA)
	_box.border_color = UiPalette.HUD_BLUE_BRIGHT
	_box.set_border_width_all(EDGE)
	_box.set_corner_radius_all(RADIUS)
	_box.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	_box.shadow_size = 6
	_box.shadow_offset = Vector2(0.0, 3.0)
	_box.anti_aliasing = true
	_icons.mouse_filter = MOUSE_FILTER_IGNORE
	_icons.add_theme_constant_override(&"separation", int(ICON_GAP))
	_icons.position = Vector2(PAD, 12.0)
	add_child(_icons)
	_name.mouse_filter = MOUSE_FILTER_IGNORE
	_name.add_theme_font_override(&"font", BLACK)
	_name.add_theme_font_size_override(&"font_size", NAME_FONT)
	_name.add_theme_color_override(&"font_color", UiPalette.HUD_ICE)
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.clip_text = true
	add_child(_name)
	_level.mouse_filter = MOUSE_FILTER_IGNORE
	_level.add_theme_font_override(&"font", BLACK)
	_level.add_theme_font_size_override(&"font_size", LEVEL_FONT)
	_level.add_theme_color_override(&"font_color", UiPalette.HUD_ICE)
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level.position = _level_rect().position - Vector2(0.0, LEVEL_NUDGE)
	_level.size = LEVEL_PILL
	add_child(_level)
	_hp.mouse_filter = MOUSE_FILTER_IGNORE
	_hp.add_theme_font_override(&"font", BOLD)
	_hp.add_theme_font_size_override(&"font_size", HP_FONT)
	_hp.add_theme_color_override(&"font_color", Color(UiPalette.HUD_ICE, 0.75))
	_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp.position = Vector2(_bar_end(), BAR_Y + BAR_HEIGHT / 2.0 - 12.0 - HP_NUDGE)
	_hp.size = Vector2(HP_TEXT_WIDTH, 24.0)
	add_child(_hp)


func set_creature(creature: CreatureInstance, species: CreatureSpecies) -> void:
	for icon: Node in _icons.get_children():
		icon.queue_free()
	var icon_count := 0
	if species != null:
		for element_id: int in species.element_ids:
			var icon := ElementIcon.new()
			icon.icon_size = ICON
			icon.custom_minimum_size = Vector2(ICON, ICON)
			icon.mouse_filter = MOUSE_FILTER_IGNORE
			icon.set_element(element_id)
			_icons.add_child(icon)
			icon_count += 1
	var name_left := PAD + (icon_count * (ICON + ICON_GAP) + 4.0 if icon_count > 0 else 0.0)
	_name.position = Vector2(name_left, 8.0)
	_name.size = Vector2(_level_rect().position.x - 8.0 - name_left, 38.0)
	_name.text = creature.display_name(species)
	_level.text = "Nv. %d" % creature.level
	_ratio = float(creature.current_hp) / creature.stats.hp if creature.stats.hp > 0 else 0.0
	_hp.text = "%d/%d" % [creature.current_hp, creature.stats.hp]
	queue_redraw()


## O bico aponta para `x`, no espaço da etiqueta, sem sair dos cantos redondos.
func set_tail(x: float) -> void:
	_tail_x = clampf(x, TAIL_MARGIN, WIDTH - TAIL_MARGIN)
	pivot_offset = Vector2(_tail_x, BODY + TAIL)
	queue_redraw()


## A etiqueta cresce do bico.
func pop() -> void:
	if _tween != null:
		_tween.kill()
	show()
	scale = Vector2.ONE * 0.6
	modulate.a = 0.0
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)


func close() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null
	scale = Vector2.ONE
	modulate = Color.WHITE
	hide()


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if button.pressed:
		_press = button.position
		self_modulate = PRESSED
		queue_redraw()
		return
	var tapped := _press.is_finite() and button.position.distance_to(_press) <= TAP_SLOP
	_press = Vector2.INF
	self_modulate = Color.WHITE
	if tapped and Rect2(Vector2.ZERO, size).has_point(button.position):
		pressed.emit()


func _draw() -> void:
	draw_style_box(_box, Rect2(0.0, 0.0, WIDTH, BODY))
	var base := BODY - EDGE
	draw_colored_polygon(PackedVector2Array([Vector2(_tail_x - TAIL_HALF, base - 1.0), Vector2(_tail_x + TAIL_HALF, base - 1.0), Vector2(_tail_x, BODY + TAIL)]), _box.bg_color)
	draw_line(Vector2(_tail_x - TAIL_HALF - 1.0, BODY - EDGE / 2.0), Vector2(_tail_x, BODY + TAIL), UiPalette.HUD_BLUE_BRIGHT, EDGE, true)
	draw_line(Vector2(_tail_x + TAIL_HALF + 1.0, BODY - EDGE / 2.0), Vector2(_tail_x, BODY + TAIL), UiPalette.HUD_BLUE_BRIGHT, EDGE, true)
	_draw_pill(_level_rect(), UiPalette.HUD_BLUE)
	var bar := Rect2(PAD, BAR_Y, _bar_end() - PAD, BAR_HEIGHT)
	_draw_pill(bar, BAR_TRACK)
	if _ratio > 0.0:
		_draw_pill(Rect2(bar.position, Vector2(maxf(bar.size.x * clampf(_ratio, 0.0, 1.0), BAR_HEIGHT), BAR_HEIGHT)), _hp_color())
	var divider_x := WIDTH - ARROW_AREA
	draw_line(Vector2(divider_x, 14.0), Vector2(divider_x, BODY - 14.0), DIVIDER, 1.0)
	var center := Vector2(WIDTH - ARROW_AREA / 2.0, BODY / 2.0)
	draw_polyline(PackedVector2Array([center + Vector2(-ARROW_HALF / 2.0, -ARROW_HALF), center + Vector2(ARROW_HALF / 2.0, 0.0), center + Vector2(-ARROW_HALF / 2.0, ARROW_HALF)]), UiPalette.HUD_BLUE_BRIGHT, 3.0, true)


func _draw_pill(rect: Rect2, color: Color) -> void:
	var radius := rect.size.y / 2.0
	draw_rect(Rect2(rect.position + Vector2(radius, 0.0), Vector2(maxf(rect.size.x - radius * 2.0, 0.0), rect.size.y)), color)
	draw_circle(rect.position + Vector2(radius, radius), radius, color, true, -1.0, true)
	draw_circle(rect.position + Vector2(maxf(rect.size.x - radius, radius), radius), radius, color, true, -1.0, true)


func _hp_color() -> Color:
	if _ratio > HP_MID:
		return UiPalette.HP_HIGH
	if _ratio > HP_LOW:
		return UiPalette.HP_MID
	return UiPalette.HP_LOW


func _level_rect() -> Rect2:
	return Rect2(Vector2(WIDTH - ARROW_AREA - 8.0 - LEVEL_PILL.x, 14.0), LEVEL_PILL)


func _bar_end() -> float:
	return WIDTH - ARROW_AREA - 8.0 - HP_TEXT_WIDTH
