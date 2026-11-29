class_name TamerWindow
extends Window

## A janela Domador da ferramenta NPC (npc-fixed-teams/01): liga o NPC como
## Domador da ilha aberta, com o formato e a equipe, gravados na hora no servidor.

signal saved(text: String)

const WINDOW_SIZE := Vector2i(560, 600)
const MAX_CREATURES := 6
const MAX_LEVEL := 100
const NEW_LEVEL := 5
const SIZES: Array[int] = [1, 2, 3]

var npc_id := 0
var island_id := 0
var read_only := false
## O Mestre de uma Arena e os 5 da Liga se editam, mas só saem pela janela Arena / Liga.
var locked_on := false

var _tamer: Variant = null
var _enabled: CheckBox
var _size_buttons: Array[Button] = []
var _counts: CheckBox
var _rows_box: VBoxContainer
var _rows: Array[Dictionary] = []
var _add: Button
var _note: Label
var _error: Label
var _save: Button
var _cancel: Button
var _confirm: ConfirmationDialog
var _busy := false
var _missing_species := 0


## `tamer` é o corpo do GET (ou nulo, quando o NPC ainda não é Domador).
func setup(npc: int, island: int, tamer: Variant) -> void:
	npc_id = npc
	island_id = island
	_tamer = tamer
	title = "Domador de %s" % GameData.get_npc(npc).get("name", "")
	size = WINDOW_SIZE
	exclusive = true
	_build()
	var arena: Variant = tamer.get("arena_name") if tamer is Dictionary else null
	var league: Variant = tamer.get("league_name") if tamer is Dictionary else null
	if tamer is Dictionary and int(tamer.get("island_id", 0)) != island:
		read_only = true
		_note.text = "Domador de %s: abra aquela ilha para editar." % tamer.get("island_name", "?")
	elif arena != null:
		locked_on = true
		_note.text = "Mestre da Arena %s" % arena
	elif league != null:
		locked_on = true
		_note.text = "Da Liga %s" % league
	if locked_on:
		_enabled.tooltip_text = "tire pela janela Arena / Liga"
	_note.visible = read_only or locked_on
	_save.visible = not read_only
	if read_only:
		_cancel.text = "Fechar"
	_enabled.button_pressed = tamer is Dictionary
	var current_size := int(tamer.get("size", 1)) if tamer is Dictionary else 1
	_size_buttons[clampi(current_size, 1, 3) - 1].button_pressed = true
	_counts.button_pressed = bool(tamer.get("counts_for_unlock", true)) if tamer is Dictionary else true
	if tamer is Dictionary:
		for creature: Dictionary in tamer.get("creatures", []):
			add_creature(int(creature.get("species_id", 0)), int(creature.get("level", NEW_LEVEL)))
	_sync()


## O corpo do PUT, na ordem das linhas.
func body() -> Dictionary:
	var creatures: Array[Dictionary] = []
	for row: Dictionary in _rows:
		var option: OptionButton = row.species
		var level: SpinBox = row.level
		creatures.append({"species_id": option.get_selected_id(), "level": int(level.value)})
	return {
		"island_id": island_id,
		"size": selected_size(),
		"counts_for_unlock": _counts.button_pressed,
		"creatures": creatures,
	}


func selected_size() -> int:
	for index in _size_buttons.size():
		if _size_buttons[index].button_pressed:
			return SIZES[index]
	return 1


func select_size(value: int) -> void:
	_size_buttons[clampi(value, 1, 3) - 1].button_pressed = true


func set_enabled(on: bool) -> void:
	_enabled.button_pressed = on
	_sync()


func add_creature(species_id := 0, level := NEW_LEVEL) -> void:
	if _rows.size() >= MAX_CREATURES:
		return
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 6)
	_rows_box.add_child(line)
	var number := Label.new()
	number.custom_minimum_size.x = 20
	line.add_child(number)
	var species := OptionButton.new()
	species.focus_mode = Control.FOCUS_NONE
	species.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for row: Dictionary in _species_rows():
		species.add_item(str(row.get("name", "")), int(row.get("id", 0)))
	var index := species.get_item_index(species_id) if species_id > 0 else 0
	if index < 0:
		_missing_species = species_id
	species.select(maxi(0, index))
	line.add_child(species)
	var level_label := Label.new()
	level_label.text = "Nível"
	line.add_child(level_label)
	var level_box := SpinBox.new()
	level_box.min_value = 1
	level_box.max_value = MAX_LEVEL
	level_box.value = clampi(level, 1, MAX_LEVEL)
	line.add_child(level_box)
	var row := {"line": line, "number": number, "species": species, "level": level_box}
	for spec: Array in [["↑", -1], ["↓", 1]]:
		var move := Button.new()
		move.text = spec[0]
		move.focus_mode = Control.FOCUS_NONE
		move.pressed.connect(func() -> void: move_creature(_rows.find(row), int(spec[1])))
		line.add_child(move)
		row["move_%d" % int(spec[1])] = move
	var remove := Button.new()
	remove.text = "×"
	remove.tooltip_text = "Tirar da equipe"
	remove.focus_mode = Control.FOCUS_NONE
	remove.pressed.connect(func() -> void: remove_creature(_rows.find(row)))
	line.add_child(remove)
	row["remove"] = remove
	_rows.append(row)
	_sync()


func move_creature(index: int, offset: int) -> void:
	var target := index + offset
	if index < 0 or target < 0 or target >= _rows.size():
		return
	var row: Dictionary = _rows[index]
	_rows.remove_at(index)
	_rows.insert(target, row)
	_rows_box.move_child(row.line, target)
	_sync()


func remove_creature(index: int) -> void:
	if index < 0 or index >= _rows.size():
		return
	var row: Dictionary = _rows[index]
	_rows.remove_at(index)
	(row.line as Node).queue_free()
	_rows_box.remove_child(row.line)
	_sync()


func _build() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(panel)
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 14)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 10)
	margin.add_child(column)

	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	column.add_child(_note)
	_enabled = CheckBox.new()
	_enabled.text = "Este NPC é um Domador"
	_enabled.toggled.connect(func(_on: bool) -> void: _sync())
	column.add_child(_enabled)

	var size_row := HBoxContainer.new()
	size_row.add_theme_constant_override(&"separation", 6)
	column.add_child(size_row)
	var size_label := Label.new()
	size_label.text = "Formato"
	size_row.add_child(size_label)
	var group := ButtonGroup.new()
	for value in SIZES:
		var button := CheckBox.new()
		button.text = "%d×%d" % [value, value]
		button.button_group = group
		button.toggled.connect(func(_on: bool) -> void: _sync())
		size_row.add_child(button)
		_size_buttons.append(button)

	_counts = CheckBox.new()
	_counts.text = "Conta para abrir a ilha seguinte"
	column.add_child(_counts)

	var team_label := Label.new()
	team_label.text = "Equipe"
	team_label.theme_type_variation = &"BoldLabel"
	column.add_child(team_label)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override(&"separation", 6)
	scroll.add_child(_rows_box)
	_add = Button.new()
	_add.focus_mode = Control.FOCUS_NONE
	_add.pressed.connect(func() -> void: add_creature())
	column.add_child(_add)

	_error = Label.new()
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.add_theme_color_override(&"font_color", UiPalette.DANGER)
	_error.visible = false
	column.add_child(_error)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override(&"separation", 8)
	column.add_child(buttons)
	_cancel = Button.new()
	_cancel.text = "Cancelar"
	_cancel.pressed.connect(_close)
	buttons.add_child(_cancel)
	_save = Button.new()
	_save.text = "Salvar"
	_save.pressed.connect(_on_save)
	buttons.add_child(_save)

	_confirm = ConfirmationDialog.new()
	_confirm.ok_button_text = "Tirar o Domador"
	_confirm.confirmed.connect(_delete)
	add_child(_confirm)
	close_requested.connect(_close)


func _sync() -> void:
	var editable := not read_only and not _busy
	var on := _enabled.button_pressed
	_enabled.disabled = not editable or locked_on
	for button in _size_buttons:
		button.disabled = not (editable and on)
	_counts.disabled = not (editable and on)
	for index in _rows.size():
		var row: Dictionary = _rows[index]
		(row.number as Label).text = "%d" % (index + 1)
		(row.species as OptionButton).disabled = not (editable and on)
		(row.level as SpinBox).editable = editable and on
		(row["move_-1"] as Button).disabled = not (editable and on) or index == 0
		(row["move_1"] as Button).disabled = not (editable and on) or index == _rows.size() - 1
		(row.remove as Button).disabled = not (editable and on)
	_add.text = "+ Ecobeast  (%d de %d)" % [_rows.size(), MAX_CREATURES]
	_add.disabled = not (editable and on) or _rows.size() >= MAX_CREATURES
	if _save != null:
		_save.disabled = not editable or (not on and _tamer == null) or _missing_species > 0
		_cancel.disabled = _busy
	if _missing_species > 0 and _error != null:
		_show_error("A espécie %d da equipe não existe no catálogo do jogo: reabra o jogo antes de salvar." % _missing_species)


func _on_save() -> void:
	_error.visible = false
	if _enabled.button_pressed:
		_put()
		return
	if _tamer == null:
		return
	var winners := int(_tamer.get("winners", 0))
	if winners > 0:
		_confirm.dialog_text = "%d jogador(es) já venceram %s. Tirar o Domador apaga essas vitórias; as ilhas que elas abriram continuam abertas." % [winners, GameData.get_npc(npc_id).get("name", "")]
		_confirm.popup_centered()
		return
	_delete()


func _put() -> void:
	_set_busy(true)
	var response := await EditorApi.save_tamer(npc_id, body())
	_set_busy(false)
	if not response.ok:
		_show_error(response.error)
		return
	saved.emit("%s agora é Domador (%d×%d)." % [GameData.get_npc(npc_id).get("name", ""), selected_size(), selected_size()])
	queue_free()


func _delete() -> void:
	_set_busy(true)
	var response := await EditorApi.delete_tamer(npc_id)
	_set_busy(false)
	if not response.ok:
		_show_error(response.error)
		return
	saved.emit("%s deixou de ser Domador." % GameData.get_npc(npc_id).get("name", ""))
	queue_free()


func _close() -> void:
	if not _busy:
		queue_free()


func _set_busy(on: bool) -> void:
	_busy = on
	_sync()


func _show_error(text: String) -> void:
	_error.text = text
	_error.visible = true


static func _species_rows() -> Array[Dictionary]:
	var rows := GameData.get_rows("species").duplicate()
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("id", 0)) < int(b.get("id", 0)))
	return rows
