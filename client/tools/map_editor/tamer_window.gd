class_name TamerWindow
extends Window

## A janela Domador da ferramenta NPC (npc-fixed-teams/01): liga o NPC como
## Domador da ilha aberta, com o formato e a equipe, gravados na hora no servidor.
## Desde a arena-rooms/04, em cartões: o NPC no topo, o formato e a equipe com os rostos.

signal saved(text: String)

const WINDOW_SIZE := Vector2i(780, 790)
const MAX_CREATURES := 6
const MAX_LEVEL := 100
const NEW_LEVEL := 5
const SIZES: Array[int] = [1, 2, 3]
const TEAM_COLUMNS := 2
const SLOT_HEIGHT := 100.0
const OFF_ALPHA := 0.45

var npc_id := 0
var island_id := 0
var read_only := false
## O Mestre de uma Arena e os 5 da Liga se editam, mas só saem pela janela Arena / Liga.
var locked_on := false

var _tamer: Variant = null
var _team: Array[Dictionary] = []
var _enabled: CheckButton
var _summary: Label
var _role_chip: Label
var _size_buttons: Array[Button] = []
var _counts: CheckButton
var _team_count: Label
var _team_levels: Label
var _team_box: Control
var _grid: GridContainer
var _cards: Array[TamerSlotCard] = []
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
	title = "Domador de %s" % _npc_name()
	size = WINDOW_SIZE
	min_size = Vector2i(720, 600)
	exclusive = true
	_build()
	var arena: Variant = tamer.get("arena_name") if tamer is Dictionary else null
	var league: Variant = tamer.get("league_name") if tamer is Dictionary else null
	if tamer is Dictionary and int(tamer.get("island_id", 0)) != island:
		read_only = true
		_note.text = "Domador de %s: abra aquela ilha para editar." % tamer.get("island_name", "?")
		_set_role("Outra ilha", UiPalette.TEXT_SECONDARY)
	elif arena != null:
		locked_on = true
		_note.text = "Mestre da Arena %s: para deixar de ser Domador, tire-o pela janela Arena / Liga." % arena
		_set_role("Mestre", UiPalette.WARNING)
	elif league != null:
		locked_on = true
		_note.text = "Da Liga %s: para deixar de ser Domador, tire-o pela janela Arena / Liga." % league
		_set_role("Liga", UiPalette.WARNING)
	_note.visible = read_only or locked_on
	_save.visible = not read_only
	if read_only:
		_cancel.text = "Fechar"
	_enabled.set_pressed_no_signal(tamer is Dictionary)
	var current_size := int(tamer.get("size", 1)) if tamer is Dictionary else 1
	_size_buttons[clampi(current_size, 1, 3) - 1].set_pressed_no_signal(true)
	_counts.set_pressed_no_signal(bool(tamer.get("counts_for_unlock", true)) if tamer is Dictionary else true)
	if tamer is Dictionary:
		for creature: Dictionary in tamer.get("creatures", []):
			add_creature(int(creature.get("species_id", 0)), int(creature.get("level", NEW_LEVEL)))
	_render_team()


## O corpo do PUT, na ordem da equipe.
func body() -> Dictionary:
	var creatures: Array[Dictionary] = []
	for creature: Dictionary in _team:
		creatures.append({"species_id": int(creature.species_id), "level": int(creature.level)})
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


## Sem espécie, entra a primeira do catálogo.
func add_creature(species_id := 0, level := NEW_LEVEL) -> void:
	if _team.size() >= MAX_CREATURES:
		return
	if species_id <= 0:
		var all := GameData.get_all_species()
		species_id = all[0].id if not all.is_empty() else 0
	if GameData.get_species(species_id) == null:
		_missing_species = species_id
	_team.append({"species_id": species_id, "level": clampi(level, 1, MAX_LEVEL)})
	_render_team()


func move_creature(index: int, offset: int) -> void:
	var target := index + offset
	if index < 0 or target < 0 or target >= _team.size():
		return
	var creature: Dictionary = _team[index]
	_team.remove_at(index)
	_team.insert(target, creature)
	_render_team()


func remove_creature(index: int) -> void:
	if index < 0 or index >= _team.size():
		return
	_team.remove_at(index)
	_render_team()


func _build() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(panel)
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 14)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 12)
	margin.add_child(column)

	_build_header(column)
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_color_override(&"font_color", UiPalette.WARNING)
	_note.add_theme_font_size_override(&"font_size", QuestEditorStyle.LABEL_FONT)
	column.add_child(_note)
	_build_rules(column)
	_build_team(column)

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
	_cancel.theme_type_variation = &"OutlineButton"
	_cancel.custom_minimum_size = Vector2(140, 0)
	_cancel.pressed.connect(_close)
	buttons.add_child(_cancel)
	_save = Button.new()
	_save.text = "Salvar"
	_save.custom_minimum_size = Vector2(160, 0)
	_save.pressed.connect(_on_save)
	buttons.add_child(_save)

	_confirm = ConfirmationDialog.new()
	_confirm.ok_button_text = "Tirar o Domador"
	_confirm.confirmed.connect(_delete)
	add_child(_confirm)
	close_requested.connect(_close)


## O NPC: a figura, o nome, o resumo da equipe e a chave de Domador.
func _build_header(parent: Control) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.BORDER, 12.0))
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	panel.add_child(row)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 4.0))
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.add_child(NpcListRow._portrait(npc_id))
	row.add_child(frame)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.add_theme_constant_override(&"separation", 2)
	row.add_child(text)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override(&"separation", 8)
	text.add_child(name_row)
	var name_label := Label.new()
	name_label.text = _npc_name()
	name_label.theme_type_variation = &"BoldLabel"
	name_label.add_theme_font_size_override(&"font_size", 24)
	name_row.add_child(name_label)
	_role_chip = TamerSlotCard.chip("", UiPalette.WARNING)
	_role_chip.visible = false
	name_row.add_child(_role_chip)
	_summary = Label.new()
	_summary.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	text.add_child(_summary)
	_enabled = _switch("Domador")
	_enabled.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_enabled.tooltip_text = "Este NPC luta como Domador da ilha aberta"
	_enabled.toggled.connect(func(_on: bool) -> void: _sync())
	row.add_child(_enabled)


## O formato da luta e se conta para abrir a ilha seguinte.
func _build_rules(parent: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	parent.add_child(row)
	var group := ButtonGroup.new()
	for value in SIZES:
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 58.0
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		VenueWindow._style_toggle(button, UiPalette.SURFACE, 8.0)
		var box := VBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.add_theme_constant_override(&"separation", 0)
		button.add_child(box)
		var heading := Label.new()
		heading.text = "%d×%d" % [value, value]
		heading.theme_type_variation = &"BoldLabel"
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(heading)
		var about := Label.new()
		about.text = "%d em campo" % value
		about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		about.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
		about.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
		box.add_child(about)
		button.toggled.connect(func(_on: bool) -> void: _render_team())
		row.add_child(button)
		_size_buttons.append(button)
	_counts = _switch("Conta para abrir a ilha seguinte")
	_counts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_counts.size_flags_stretch_ratio = 2.2
	_counts.tooltip_text = "Vencer todos os Domadores que contam abre a próxima ilha"
	_counts.toggled.connect(func(_on: bool) -> void: _sync_summary())
	row.add_child(_counts)


## Uma chave liga e desliga num cartão claro, sem o fundo azul do botão.
static func _switch(text: String) -> CheckButton:
	var button := CheckButton.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var idle := QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.BORDER, 10.0)
	var hover := QuestEditorStyle.box_style(UiPalette.SURFACE_RAISED, UiPalette.TEXT_SECONDARY, 10.0)
	var faded := QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.BORDER, 10.0)
	faded.bg_color.a = 0.4
	for state: StringName in [&"normal", &"pressed"]:
		button.add_theme_stylebox_override(state, idle)
	for state: StringName in [&"hover", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, hover)
	button.add_theme_stylebox_override(&"disabled", faded)
	button.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	for state: StringName in [&"font_color", &"font_pressed_color", &"font_hover_color", &"font_hover_pressed_color"]:
		button.add_theme_color_override(state, UiPalette.TEXT)
	return button


func _build_team(parent: Control) -> void:
	_team_box = VBoxContainer.new()
	_team_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_team_box.add_theme_constant_override(&"separation", 8)
	parent.add_child(_team_box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override(&"separation", 8)
	_team_box.add_child(head)
	var title_label := Label.new()
	title_label.text = "Equipe"
	title_label.theme_type_variation = &"BoldLabel"
	head.add_child(title_label)
	_team_count = TamerSlotCard.chip("", UiPalette.TEXT_SECONDARY)
	head.add_child(_team_count)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	_team_levels = Label.new()
	_team_levels.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	head.add_child(_team_levels)
	var hint := Label.new()
	hint.text = "Toque no rosto para trocar a espécie. Os primeiros da ordem começam em campo."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override(&"font_color", UiPalette.TEXT_MUTED)
	hint.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	_team_box.add_child(hint)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_team_box.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = TEAM_COLUMNS
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override(&"h_separation", 8)
	_grid.add_theme_constant_override(&"v_separation", 8)
	scroll.add_child(_grid)


## Os 6 lugares: os Ecobeasts, o "Adicionar" no primeiro vazio e os outros apagados.
func _render_team() -> void:
	if _grid == null:
		return
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cards.clear()
	var field := selected_size()
	for index in _team.size():
		var creature: Dictionary = _team[index]
		var card := TamerSlotCard.new()
		card.custom_minimum_size.y = SLOT_HEIGHT
		card.set_creature(int(creature.species_id), int(creature.level))
		card.set_place(index, _team.size(), index < field)
		card.species_requested.connect(func() -> void: _pick_species(_cards.find(card)))
		card.level_changed.connect(func(level: int) -> void:
			_team[_cards.find(card)].level = level
			_sync_summary())
		card.moved.connect(func(offset: int) -> void: move_creature(_cards.find(card), offset))
		card.removed.connect(func() -> void: remove_creature(_cards.find(card)))
		_grid.add_child(card)
		_cards.append(card)
	for index in range(_team.size(), MAX_CREATURES):
		_grid.add_child(_add_slot() if index == _team.size() else _empty_slot(index))
	_sync()


func _add_slot() -> Button:
	var button := Button.new()
	button.name = "AddSlot"
	button.text = "+  Adicionar Ecobeast"
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = SLOT_HEIGHT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var idle := QuestEditorStyle.box_style(Color(UiPalette.ACCENT, 0.06), UiPalette.ACCENT, 10.0)
	var hover := QuestEditorStyle.box_style(Color(UiPalette.ACCENT, 0.16), UiPalette.ACCENT, 10.0)
	var faded := QuestEditorStyle.box_style(Color(0, 0, 0, 0), UiPalette.BORDER, 10.0)
	button.add_theme_stylebox_override(&"normal", idle)
	button.add_theme_stylebox_override(&"hover", hover)
	button.add_theme_stylebox_override(&"pressed", hover)
	button.add_theme_stylebox_override(&"disabled", faded)
	button.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	button.add_theme_color_override(&"font_color", UiPalette.ACCENT)
	button.add_theme_color_override(&"font_hover_color", UiPalette.TEXT)
	button.pressed.connect(func() -> void: _pick_species(-1))
	return button


func _empty_slot(index: int) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size.y = SLOT_HEIGHT
	var style := QuestEditorStyle.box_style(Color(UiPalette.BACKGROUND_DEEP, 0.5), Color(UiPalette.BORDER, 0.5), 10.0)
	panel.add_theme_stylebox_override(&"panel", style)
	var label := Label.new()
	label.text = "%d · vazio" % (index + 1)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override(&"font_color", UiPalette.TEXT_MUTED)
	panel.add_child(label)
	return panel


## `index` -1 adiciona um Ecobeast novo, no nível do último da equipe.
func _pick_species(index: int) -> void:
	var picker := SpeciesPicker.new()
	var current := int(_team[index].species_id) if index >= 0 else 0
	picker.setup(current, "Trocar o %dº Ecobeast" % (index + 1) if index >= 0 else "Adicionar Ecobeast")
	picker.picked.connect(func(species_id: int) -> void:
		if index < 0:
			add_creature(species_id, int(_team[-1].level) if not _team.is_empty() else NEW_LEVEL)
			return
		_team[index].species_id = species_id
		_missing_species = _first_missing()
		_render_team())
	add_child(picker)
	picker.popup_centered()


func _sync() -> void:
	var editable := not read_only and not _busy
	var on := _enabled.button_pressed
	_enabled.disabled = not editable or locked_on
	for button in _size_buttons:
		button.disabled = not (editable and on)
	_counts.disabled = not (editable and on)
	for card in _cards:
		card.set_editable(editable and on)
	var add := _grid.get_node_or_null(^"AddSlot") as Button if _grid != null else null
	if add != null:
		add.disabled = not (editable and on)
	_team_box.modulate.a = 1.0 if on else OFF_ALPHA
	_sync_summary()
	if _save != null:
		_save.disabled = not editable or (not on and _tamer == null) or _missing_species > 0
		_save.text = "Salvar" if on or _tamer == null else "Tirar o Domador"
		_cancel.disabled = _busy
	if _missing_species > 0 and _error != null:
		_show_error("A espécie %d da equipe não existe no catálogo do jogo: troque-a ou reabra o jogo antes de salvar." % _missing_species)
	elif _error != null and _error.text.begins_with("A espécie"):
		_error.visible = false


func _sync_summary() -> void:
	if _summary == null:
		return
	_team_count.text = "%d de %d" % [_team.size(), MAX_CREATURES]
	var levels: Array[int] = []
	for creature: Dictionary in _team:
		levels.append(int(creature.level))
	if levels.is_empty():
		_team_levels.text = "Sem Ecobeasts"
	else:
		var total := 0
		for level in levels:
			total += level
		var average := ("%.1f" % (float(total) / levels.size())).replace(".", ",").trim_suffix(",0")
		_team_levels.text = "Nível médio %s · do %d ao %d" % [average, levels.min(), levels.max()]
	if not _enabled.button_pressed:
		_summary.text = "Não é Domador. Ligue a chave para montar a equipe."
		return
	var parts: PackedStringArray = ["%d×%d" % [selected_size(), selected_size()]]
	parts.append("%d Ecobeast%s" % [_team.size(), "" if _team.size() == 1 else "s"])
	if not levels.is_empty():
		parts.append("Nv. %d" % levels.min() if levels.min() == levels.max() else "Nv. %d a %d" % [levels.min(), levels.max()])
	parts.append("conta para abrir" if _counts.button_pressed else "não conta para abrir")
	_summary.text = " · ".join(parts)


func _set_role(text: String, color: Color) -> void:
	_role_chip.text = text
	(_role_chip.get_theme_stylebox(&"normal") as StyleBoxFlat).bg_color = color
	_role_chip.visible = true


func _first_missing() -> int:
	for creature: Dictionary in _team:
		if GameData.get_species(int(creature.species_id)) == null:
			return int(creature.species_id)
	return 0


func _on_save() -> void:
	_error.visible = false
	if _enabled.button_pressed:
		if _team.is_empty():
			_show_error("Adicione pelo menos um Ecobeast à equipe.")
			return
		_put()
		return
	if _tamer == null:
		return
	var winners := int(_tamer.get("winners", 0))
	if winners > 0:
		_confirm.dialog_text = "%d jogador(es) já venceram %s. Tirar o Domador apaga essas vitórias; as ilhas que elas abriram continuam abertas." % [winners, _npc_name()]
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
	saved.emit("%s agora é Domador (%d×%d)." % [_npc_name(), selected_size(), selected_size()])
	queue_free()


func _delete() -> void:
	_set_busy(true)
	var response := await EditorApi.delete_tamer(npc_id)
	_set_busy(false)
	if not response.ok:
		_show_error(response.error)
		return
	saved.emit("%s deixou de ser Domador." % _npc_name())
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


func _npc_name() -> String:
	return str(GameData.get_npc(npc_id).get("name", ""))
