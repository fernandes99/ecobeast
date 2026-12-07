class_name RankedTeamPicker
extends Control
## A troca do time de batalha (competitive/03 e 06), num painel azul por cima: os 3 lugares no
## alto e, embaixo, todos os Ecobeasts do Domador numa grade. Tocar põe no próximo lugar; tocar
## de novo tira.

signal saved(profile: RankedProfile)
signal closed

const FACE := 84
const CELL := Vector2(132.0, 134.0)
const COLUMNS := 4
const SEAT := 96.0
const SEAT_FACE := 78
const MARK := 34.0
const GRID_HEIGHT := 520.0
const PLACES := 3

var _chosen: Array[String] = []
var _creatures: Dictionary[String, CreatureInstance] = {}
var _marks: Dictionary[String, Control] = {}
var _rings: Dictionary[String, Control] = {}
var _seats: Array[Control] = []
var _save: Button
var _message: Label


func open(current: Array[String]) -> void:
	_chosen = current.duplicate()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var column := RankedStyle.modal(self)
	var title := RankedStyle.label("Time de batalha", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var hint := RankedStyle.label("Escolha 3, na ordem. Eles atacam e defendem.", 20, UiPalette.HUD_DIM, true)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)
	var seats := HBoxContainer.new()
	seats.alignment = BoxContainer.ALIGNMENT_CENTER
	seats.add_theme_constant_override(&"separation", 26)
	for index: int in PLACES:
		var seat := Control.new()
		seat.custom_minimum_size = Vector2(SEAT, SEAT)
		seat.draw.connect(_draw_seat.bind(seat, index))
		seats.add_child(seat)
		_seats.append(seat)
	column.add_child(seats)
	column.add_child(ProfileStyle.rule())
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, GRID_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	column.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = SIZE_EXPAND_FILL
	grid.add_theme_constant_override(&"h_separation", 10)
	grid.add_theme_constant_override(&"v_separation", 10)
	scroll.add_child(grid)
	_message = RankedStyle.label("Carregando…", 20, UiPalette.HUD_DIM, true)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_message)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	column.add_child(buttons)
	var cancel := RankedStyle.blue_button("Cancelar")
	cancel.size_flags_horizontal = SIZE_EXPAND_FILL
	cancel.pressed.connect(_close)
	buttons.add_child(cancel)
	_save = RankedStyle.gold_button("Salvar", 76.0, RankedStyle.BUTTON_FONT, false)
	_save.size_flags_horizontal = SIZE_EXPAND_FILL
	_save.pressed.connect(_on_save)
	buttons.add_child(_save)
	_refresh()
	var result: Result = await Session.load_storage()
	if not is_inside_tree():
		return
	_message.text = "" if result.ok else result.error
	_message.visible = not result.ok
	var creatures: Array[CreatureInstance] = Session.player.party.duplicate()
	creatures.append_array(Session.storage)
	for creature: CreatureInstance in creatures:
		_creatures[creature.uid] = creature
		grid.add_child(_cell(creature))
	_refresh()


func _cell(creature: CreatureInstance) -> Control:
	var button := Button.new()
	button.flat = true
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		button.add_theme_stylebox_override(state, empty)
	button.custom_minimum_size = CELL
	var ring := Control.new()
	ring.mouse_filter = MOUSE_FILTER_IGNORE
	ring.position = Vector2((CELL.x - FACE) / 2.0 - 6.0, -6.0)
	ring.size = Vector2(FACE + 12, FACE + 12)
	ring.draw.connect(func() -> void:
		var center := ring.size / 2.0
		ring.draw_arc(center, ring.size.x / 2.0 - 3.0, 0.0, TAU, 64, UiPalette.HUD_GOLD, 5.0, true))
	button.add_child(ring)
	_rings[creature.uid] = ring
	var face := RankedStyle.face(creature.species_id, FACE)
	face.position = Vector2((CELL.x - FACE) / 2.0, 0)
	button.add_child(face)
	var level := RankedStyle.label("Nv. %d" % creature.level, 19, UiPalette.HUD_ICE, true)
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level.position = Vector2(0, FACE + 8)
	level.size = Vector2(CELL.x, 26)
	button.add_child(level)
	var mark := Control.new()
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	mark.position = Vector2(CELL.x / 2.0 + FACE / 2.0 - MARK + 8.0, -8.0)
	mark.size = Vector2(MARK, MARK)
	mark.draw.connect(func() -> void:
		var center := mark.size / 2.0
		mark.draw_circle(center, MARK / 2.0, UiPalette.HUD_COIN_EDGE, true, -1.0, true)
		mark.draw_circle(center, MARK / 2.0 - 3.0, UiPalette.HUD_GOLD, true, -1.0, true))
	var number := RankedStyle.label("", 19, UiPalette.HUD_BROWN)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mark.add_child(number)
	button.add_child(mark)
	_marks[creature.uid] = mark
	button.pressed.connect(_toggle.bind(creature.uid))
	return button


func _draw_seat(seat: Control, index: int) -> void:
	var center := seat.size / 2.0
	var radius := SEAT / 2.0
	var filled := index < _chosen.size()
	seat.draw_circle(center, radius, UiPalette.HUD_NAVY_DEEP, true, -1.0, true)
	seat.draw_circle(center, radius - 3.0, UiPalette.HUD_BLUE_DISC, true, -1.0, true)
	seat.draw_arc(center, radius - 3.0, 0.0, TAU, 64, UiPalette.HUD_GOLD if filled else UiPalette.HUD_BLUE, 3.0, true)


func _toggle(uid: String) -> void:
	if _chosen.has(uid):
		_chosen.erase(uid)
	elif _chosen.size() < PLACES:
		_chosen.append(uid)
	_refresh()


func _refresh() -> void:
	for uid: String in _marks:
		var index := _chosen.find(uid)
		_marks[uid].visible = index >= 0
		_rings[uid].visible = index >= 0
		(_marks[uid].get_child(0) as Label).text = str(index + 1)
	for index: int in _seats.size():
		var seat := _seats[index]
		for child: Node in seat.get_children():
			seat.remove_child(child)
			child.queue_free()
		if index < _chosen.size() and _creatures.has(_chosen[index]):
			var face := RankedStyle.face(_creatures[_chosen[index]].species_id, SEAT_FACE)
			face.position = Vector2(SEAT - SEAT_FACE, SEAT - SEAT_FACE) / 2.0
			seat.add_child(face)
		else:
			var number := RankedStyle.label(str(index + 1), 34, UiPalette.HUD_DIM)
			number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			number.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			seat.add_child(number)
		seat.queue_redraw()
	_save.disabled = _chosen.size() != PLACES


func _on_save() -> void:
	_save.disabled = true
	_message.text = "Salvando…"
	_message.show()
	var result: Result = await Session.save_ranked_team(_chosen)
	if not is_inside_tree():
		return
	if not result.ok:
		_message.text = result.error
		_refresh()
		return
	saved.emit(result.data as RankedProfile)
	_close()


func _close() -> void:
	closed.emit()
	queue_free()
