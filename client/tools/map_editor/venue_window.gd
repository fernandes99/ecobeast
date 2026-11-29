class_name VenueWindow
extends Window

## A janela Arena / Liga do painel da peça (arena-editor/02): marca o prédio com sala
## como Arena, Liga ou nada na ilha aberta, gravada na hora no servidor, e abre a janela
## Domador de cada NPC da sala.

signal saved(text: String)

const WINDOW_SIZE := Vector2i(760, 820)
const KINDS: Array[String] = ["none", "arena", "league"]
const KIND_TITLES: Array[String] = ["Nada", "Arena", "Liga"]
const SYMBOLS: Array[String] = ["arena", "fire", "water", "flora", "earth", "wind", "volt", "ice", "metal", "toxin", "light", "shadow", "mind", "arcane", "beast"]
const MEMBER_TITLES: Array[String] = ["Guardião 1", "Guardião 2", "Guardião 3", "Guardião 4", "Campeão"]
## O padrão de `arenas.badge_color` no banco.
const DEFAULT_COLOR := "#7A6FF0"
const DEFAULT_BADGES := 12
const SYMBOL_SIZE := 48.0
const PREVIEW_SIZE := 96.0
const MAX_MARK_COUNT := 12
const LOSS_PREFIX := "Isso apaga"

var island_id := 0
var interior_id := 0
var venue: Dictionary = {}
var kind := "none"
var move_arena_id := 0
var arena_name := ""
var arena_position := 1
var badge_slug := "arena"
var badge_color := DEFAULT_COLOR
var level_cap_on := false
var level_cap := 50
## Cada marca: {"ground_effect_id": int, "count": int}.
var marks: Array[Dictionary] = []
var boss_npc_id := 0
var league_name := ""
var required_badges := DEFAULT_BADGES
var members: Array[int] = [0, 0, 0, 0, 0]

var _kind_buttons: Array[Button] = []
var _arena_box: VBoxContainer
var _league_box: VBoxContainer
var _orphans_box: VBoxContainer
var _name_edit: LineEdit
var _position_box: SpinBox
var _positions_label: Label
var _symbol_icons: Array[BadgeIcon] = []
var _symbol_buttons: Array[Button] = []
var _color_button: ColorPickerButton
var _preview: BadgeIcon
var _cap_check: CheckBox
var _cap_box: SpinBox
var _marks_box: VBoxContainer
var _add_mark: Button
var _boss_select: OptionButton
var _league_name_edit: LineEdit
var _badges_box: SpinBox
var _member_selects: Array[OptionButton] = []
var _league_note: Label
var _npcs_box: VBoxContainer
var _error: Label
var _save: Button
var _cancel: Button
var _confirm: ConfirmationDialog
var _busy := false


func setup(island: int, interior: int, data: Dictionary) -> void:
	island_id = island
	interior_id = interior
	title = "Arena / Liga"
	size = WINDOW_SIZE
	exclusive = true
	_build()
	load_venue(data)


## Preenche o estado com o corpo do GET.
func load_venue(data: Dictionary) -> void:
	venue = data
	kind = str(data.get("kind", "none"))
	move_arena_id = 0
	var arena: Variant = data.get("arena")
	if arena is Dictionary:
		_take_arena(arena)
	elif arena_name.is_empty():
		arena_position = _free_position()
	var league: Variant = data.get("league")
	if league is Dictionary:
		league_name = str(league.get("name", ""))
		required_badges = int(league.get("required_badges", DEFAULT_BADGES))
		members = [0, 0, 0, 0, 0]
		var ids: Array = league.get("members", [])
		for index in mini(ids.size(), members.size()):
			members[index] = int(ids[index])
	_render()


func request_body() -> Dictionary:
	var body := {"kind": kind, "confirm_loss": false}
	if kind == "arena":
		var cap: Variant = null
		if level_cap_on:
			cap = level_cap
		body["arena"] = {
			"name": arena_name.strip_edges(),
			"position": arena_position,
			"badge_slug": badge_slug,
			"badge_color": badge_color,
			"level_cap": cap,
			"marks": marks.duplicate(true),
			"boss_npc_id": boss_npc_id,
		}
		if move_arena_id > 0:
			body["move_arena_id"] = move_arena_id
	elif kind == "league":
		body["league"] = {"name": league_name.strip_edges(), "required_badges": required_badges, "members": members.duplicate()}
	return body


## O que impede o Salvar antes de mandar; o servidor confere de novo.
func form_errors() -> Array[String]:
	var errors: Array[String] = []
	var other_arena: Variant = venue.get("other_arena")
	if kind != "none" and other_arena is Dictionary:
		errors.append("Esta sala já é a Arena %s, da ilha %s." % [other_arena.get("name", ""), other_arena.get("island_name", "")])
	if kind == "arena":
		if arena_name.strip_edges().is_empty():
			errors.append("Dê um nome à Arena.")
		if boss_npc_id <= 0:
			errors.append("Escolha o Mestre.")
		elif _npc(boss_npc_id).is_empty():
			errors.append("O Mestre tem de estar nesta sala.")
		elif not _has_team(boss_npc_id, true):
			errors.append(_needs_team(boss_npc_id))
	elif kind == "league":
		if venue.get("other_league") is Dictionary:
			errors.append("Já existe a Liga %s." % venue.other_league.get("name", ""))
		if league_name.strip_edges().is_empty():
			errors.append("Dê um nome à Liga.")
		if members.has(0):
			errors.append("Escolha os 5 da Liga.")
		for id: int in members:
			if id > 0 and _npc(id).is_empty():
				errors.append("Os 5 da Liga têm de estar nesta sala.")
				break
		for id: int in members:
			if id > 0 and not _npc(id).is_empty() and not _has_team(id, false):
				errors.append(_needs_team(id))
	return errors


## Os NPCs que o lugar `slot` da Liga oferece: os da sala que os outros 4 não escolheram.
func league_choices(slot: int) -> Array[int]:
	var taken: Array[int] = []
	for index in members.size():
		if index != slot and members[index] > 0:
			taken.append(members[index])
	var choices: Array[int] = []
	for npc: Dictionary in _npcs():
		var id := int(npc.get("npc_id", 0))
		if not taken.has(id):
			choices.append(id)
	return choices


## As marcas que a linha `row` oferece: as do catálogo que as outras linhas não usam.
func mark_choices(row: int) -> Array[int]:
	var taken: Array[int] = []
	for index in marks.size():
		if index != row:
			taken.append(int(marks[index].get("ground_effect_id", 0)))
	var choices: Array[int] = []
	for effect: Dictionary in GameData.get_rows("ground_effects"):
		var id := int(effect.get("id", 0))
		if not taken.has(id):
			choices.append(id)
	return choices


func set_kind(value: String) -> void:
	kind = value
	_render()


func set_member(slot: int, npc_id: int) -> void:
	members[slot] = npc_id
	_render()


func add_mark() -> void:
	var free := mark_choices(-1)
	if free.is_empty():
		return
	marks.append({"ground_effect_id": free[0], "count": 3})
	_render()


## Leva a Arena sem prédio para esta sala, guardando o id e as insígnias.
func move_orphan(arena_id: int) -> void:
	for orphan: Variant in venue.get("orphans", []):
		if orphan is Dictionary and int(orphan.get("id", 0)) == arena_id:
			_take_arena(orphan)
			move_arena_id = arena_id
			kind = "arena"
	_render()


## As ordens das outras Arenas da ilha, sem a que está sendo movida para cá.
func used_positions_text() -> String:
	var used: Array[String] = []
	for row: Variant in venue.get("positions", []):
		if row is Dictionary and int(row.get("id", 0)) != move_arena_id:
			used.append("%d: %s" % [int(row.get("position", 0)), row.get("name", "")])
	return "Já usadas: " + ", ".join(used) if not used.is_empty() else ""


func _take_arena(arena: Dictionary) -> void:
	arena_name = str(arena.get("name", ""))
	arena_position = int(arena.get("position", 1))
	badge_slug = str(arena.get("badge_slug", "arena"))
	badge_color = str(arena.get("badge_color", DEFAULT_COLOR))
	var cap: Variant = arena.get("level_cap")
	level_cap_on = cap != null
	if cap != null:
		level_cap = int(cap)
	marks.clear()
	for mark: Variant in arena.get("marks", []):
		if mark is Dictionary:
			marks.append({"ground_effect_id": int(mark.get("ground_effect_id", 0)), "count": int(mark.get("count", 1))})
	boss_npc_id = int(arena.get("boss_npc_id", 0))


func _free_position() -> int:
	var used: Array[int] = []
	for row: Variant in venue.get("positions", []):
		if row is Dictionary:
			used.append(int(row.get("position", 0)))
	var free := 1
	while used.has(free):
		free += 1
	return free


func _npcs() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row: Variant in venue.get("npcs", []):
		if row is Dictionary:
			rows.append(row)
	return rows


func _npc(id: int) -> Dictionary:
	for npc: Dictionary in _npcs():
		if int(npc.get("npc_id", 0)) == id:
			return npc
	return {}


## O Mestre tem de ser Domador desta ilha; os 5 da Liga, de qualquer uma.
func _has_team(id: int, this_island: bool) -> bool:
	var tamer: Variant = _npc(id).get("tamer")
	if not tamer is Dictionary or int(tamer.get("creatures", 0)) <= 0:
		return false
	return not this_island or int(tamer.get("island_id", 0)) == island_id


func _needs_team(id: int) -> String:
	return "Faça %s Domador antes, com a equipe." % _npc(id).get("name", "?")


func _build() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override(&"separation", 10)
	margin.add_child(outer)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 10)
	scroll.add_child(column)

	var kinds := HBoxContainer.new()
	kinds.add_theme_constant_override(&"separation", 6)
	column.add_child(kinds)
	var group := ButtonGroup.new()
	for index in KINDS.size():
		var button := Button.new()
		button.text = KIND_TITLES[index]
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var value := KINDS[index]
		button.pressed.connect(func() -> void: set_kind(value))
		kinds.add_child(button)
		_kind_buttons.append(button)

	_orphans_box = VBoxContainer.new()
	column.add_child(_orphans_box)
	_arena_box = VBoxContainer.new()
	_arena_box.add_theme_constant_override(&"separation", 8)
	column.add_child(_arena_box)
	_build_arena()
	_league_box = VBoxContainer.new()
	_league_box.add_theme_constant_override(&"separation", 8)
	column.add_child(_league_box)
	_build_league()

	column.add_child(HSeparator.new())
	column.add_child(_title("NPCs da sala"))
	_npcs_box = VBoxContainer.new()
	column.add_child(_npcs_box)

	_error = Label.new()
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.add_theme_color_override(&"font_color", UiPalette.DANGER)
	_error.visible = false
	outer.add_child(_error)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override(&"separation", 8)
	outer.add_child(buttons)
	_cancel = Button.new()
	_cancel.text = "Cancelar"
	_cancel.pressed.connect(queue_free)
	buttons.add_child(_cancel)
	_save = Button.new()
	_save.text = "Salvar"
	_save.pressed.connect(_on_save)
	buttons.add_child(_save)
	_confirm = ConfirmationDialog.new()
	_confirm.ok_button_text = "Apagar e salvar"
	_confirm.confirmed.connect(func() -> void: _send(true))
	add_child(_confirm)
	close_requested.connect(queue_free)


func _build_arena() -> void:
	var name_row := _row(_arena_box, "Nome")
	_name_edit = LineEdit.new()
	_name_edit.max_length = 40
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.text_changed.connect(func(text: String) -> void: arena_name = text)
	name_row.add_child(_name_edit)
	var position_row := _row(_arena_box, "Ordem na ilha")
	_position_box = _spin(1, 99)
	_position_box.value_changed.connect(func(value: float) -> void: arena_position = int(value))
	position_row.add_child(_position_box)
	_positions_label = Label.new()
	_positions_label.theme_type_variation = &"SecondaryLabel"
	_positions_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_arena_box.add_child(_positions_label)

	_arena_box.add_child(_title("Símbolo e cor"))
	var symbol_row := HBoxContainer.new()
	symbol_row.add_theme_constant_override(&"separation", 12)
	_arena_box.add_child(symbol_row)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override(&"h_separation", 4)
	grid.add_theme_constant_override(&"v_separation", 4)
	symbol_row.add_child(grid)
	for slug: String in SYMBOLS:
		var button := Button.new()
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = slug
		button.custom_minimum_size = Vector2(SYMBOL_SIZE, SYMBOL_SIZE) + Vector2(8, 8)
		var icon := BadgeIcon.new()
		icon.custom_minimum_size = Vector2(SYMBOL_SIZE, SYMBOL_SIZE)
		icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		button.add_child(icon)
		button.pressed.connect(func() -> void:
			badge_slug = slug
			_render())
		grid.add_child(button)
		_symbol_buttons.append(button)
		_symbol_icons.append(icon)
	var preview_box := VBoxContainer.new()
	preview_box.add_theme_constant_override(&"separation", 8)
	symbol_row.add_child(preview_box)
	_preview = BadgeIcon.new()
	_preview.custom_minimum_size = Vector2(PREVIEW_SIZE, PREVIEW_SIZE)
	preview_box.add_child(_preview)
	_color_button = ColorPickerButton.new()
	_color_button.edit_alpha = false
	_color_button.custom_minimum_size = Vector2(PREVIEW_SIZE, 32)
	_color_button.color_changed.connect(func(color: Color) -> void:
		badge_color = "#" + color.to_html(false).to_upper()
		_render())
	preview_box.add_child(_color_button)

	var cap_row := HBoxContainer.new()
	cap_row.add_theme_constant_override(&"separation", 8)
	_arena_box.add_child(cap_row)
	_cap_check = CheckBox.new()
	_cap_check.text = "Nível máximo"
	_cap_check.toggled.connect(func(on: bool) -> void:
		level_cap_on = on
		_render())
	cap_row.add_child(_cap_check)
	_cap_box = _spin(1, 100)
	_cap_box.value_changed.connect(func(value: float) -> void: level_cap = int(value))
	cap_row.add_child(_cap_box)

	_arena_box.add_child(_title("Marcas no chão"))
	_marks_box = VBoxContainer.new()
	_arena_box.add_child(_marks_box)
	_add_mark = Button.new()
	_add_mark.text = "Adicionar marca"
	_add_mark.pressed.connect(add_mark)
	_arena_box.add_child(_add_mark)

	var boss_row := _row(_arena_box, "Mestre")
	_boss_select = OptionButton.new()
	_boss_select.focus_mode = Control.FOCUS_NONE
	_boss_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_select.item_selected.connect(func(index: int) -> void:
		boss_npc_id = _boss_select.get_item_id(index)
		_render())
	boss_row.add_child(_boss_select)


func _build_league() -> void:
	_league_note = Label.new()
	_league_note.add_theme_color_override(&"font_color", UiPalette.DANGER)
	_league_box.add_child(_league_note)
	var name_row := _row(_league_box, "Nome")
	_league_name_edit = LineEdit.new()
	_league_name_edit.max_length = 40
	_league_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_league_name_edit.text_changed.connect(func(text: String) -> void: league_name = text)
	name_row.add_child(_league_name_edit)
	var badges_row := _row(_league_box, "Insígnias pedidas")
	_badges_box = _spin(1, 99)
	_badges_box.value_changed.connect(func(value: float) -> void: required_badges = int(value))
	badges_row.add_child(_badges_box)
	for slot in MEMBER_TITLES.size():
		var row := _row(_league_box, MEMBER_TITLES[slot])
		var select := OptionButton.new()
		select.focus_mode = Control.FOCUS_NONE
		select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select.item_selected.connect(func(index: int) -> void: set_member(slot, select.get_item_id(index)))
		row.add_child(select)
		_member_selects.append(select)


func _render() -> void:
	if _arena_box == null:
		return
	for index in KINDS.size():
		_kind_buttons[index].set_pressed_no_signal(KINDS[index] == kind)
	var other: Variant = venue.get("other_league")
	_kind_buttons[2].disabled = other is Dictionary and kind != "league"
	_kind_buttons[2].tooltip_text = "Já existe a Liga %s" % other.get("name", "") if other is Dictionary else ""
	_arena_box.visible = kind == "arena"
	_league_box.visible = kind == "league"
	_render_orphans()

	if _name_edit.text != arena_name:
		_name_edit.text = arena_name
	_position_box.set_value_no_signal(arena_position)
	_positions_label.text = used_positions_text()
	var color := Color.html(badge_color) if Color.html_is_valid(badge_color) else Color.html(DEFAULT_COLOR)
	for index in SYMBOLS.size():
		_symbol_icons[index].set_badge(SYMBOLS[index], color, true)
		_symbol_buttons[index].set_pressed_no_signal(SYMBOLS[index] == badge_slug)
	_preview.set_badge(badge_slug, color, true)
	_color_button.color = color
	_cap_check.set_pressed_no_signal(level_cap_on)
	_cap_box.editable = level_cap_on
	_cap_box.set_value_no_signal(level_cap)
	_render_marks()
	_fill_npc_select(_boss_select, boss_npc_id, _npc_ids())

	_league_note.text = "Já existe a Liga %s." % other.get("name", "") if other is Dictionary else ""
	_league_note.visible = other is Dictionary
	if _league_name_edit.text != league_name:
		_league_name_edit.text = league_name
	_badges_box.set_value_no_signal(required_badges)
	for slot in _member_selects.size():
		_fill_npc_select(_member_selects[slot], members[slot], league_choices(slot))
	_render_npcs()
	_save.disabled = _busy


func _render_orphans() -> void:
	for child: Node in _orphans_box.get_children():
		child.queue_free()
	if kind == "league":
		return
	for orphan: Variant in venue.get("orphans", []):
		if not orphan is Dictionary:
			continue
		var id := int(orphan.get("id", 0))
		var button := Button.new()
		button.text = "Mover a Arena %s para esta sala" % orphan.get("name", "")
		button.tooltip_text = "Guarda as insígnias de %d jogador(es)." % int(orphan.get("winners", 0))
		button.toggle_mode = true
		button.button_pressed = move_arena_id == id
		button.disabled = venue.get("arena") is Dictionary
		button.pressed.connect(func() -> void: move_orphan(id))
		_orphans_box.add_child(button)


func _render_marks() -> void:
	for child: Node in _marks_box.get_children():
		child.queue_free()
	for index in marks.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 6)
		_marks_box.add_child(row)
		var select := OptionButton.new()
		select.focus_mode = Control.FOCUS_NONE
		select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var current := int(marks[index].get("ground_effect_id", 0))
		for id: int in mark_choices(index):
			select.add_item(_effect_name(id), id)
		if select.get_item_index(current) < 0:
			select.add_item(_effect_name(current), current)
		select.select(select.get_item_index(current))
		var at := index
		select.item_selected.connect(func(item: int) -> void:
			marks[at]["ground_effect_id"] = select.get_item_id(item)
			_render())
		row.add_child(select)
		var count := _spin(1, MAX_MARK_COUNT)
		count.value = int(marks[index].get("count", 1))
		count.suffix = "casas"
		count.value_changed.connect(func(value: float) -> void: marks[at]["count"] = int(value))
		row.add_child(count)
		var remove := Button.new()
		remove.text = "×"
		remove.tooltip_text = "Tirar a marca"
		remove.focus_mode = Control.FOCUS_NONE
		remove.pressed.connect(func() -> void:
			marks.remove_at(at)
			_render())
		row.add_child(remove)
	_add_mark.disabled = mark_choices(-1).is_empty()


static func _effect_name(id: int) -> String:
	for effect: Dictionary in GameData.get_rows("ground_effects"):
		if int(effect.get("id", 0)) == id:
			return str(effect.get("name", id))
	return str(id)


func _render_npcs() -> void:
	for child: Node in _npcs_box.get_children():
		child.queue_free()
	var npcs := _npcs()
	if npcs.is_empty():
		var empty := Label.new()
		empty.text = "Ponha os NPCs nesta sala pelo modo Interiores."
		empty.theme_type_variation = &"SecondaryLabel"
		_npcs_box.add_child(empty)
		return
	var chosen: Array[int] = []
	if kind == "arena":
		chosen.append(boss_npc_id)
	elif kind == "league":
		chosen.assign(members)
	for npc: Dictionary in npcs:
		var id := int(npc.get("npc_id", 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 8)
		_npcs_box.add_child(row)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s · %s" % [npc.get("name", ""), _seal(npc)]
		var has_team := _has_team(id, kind == "arena")
		if chosen.has(id) and not has_team:
			label.add_theme_color_override(&"font_color", UiPalette.DANGER)
		row.add_child(label)
		var button := Button.new()
		button.text = "Domador"
		button.pressed.connect(func() -> void: _open_tamer(id))
		row.add_child(button)


func _seal(npc: Dictionary) -> String:
	var tamer: Variant = npc.get("tamer")
	if not tamer is Dictionary or int(tamer.get("creatures", 0)) <= 0:
		return "Sem equipe"
	if int(tamer.get("island_id", 0)) != island_id:
		return "Domador de %s" % tamer.get("island_name", "?")
	return "Domador · %d Ecobeasts" % int(tamer.get("creatures", 0))


func _npc_ids() -> Array[int]:
	var ids: Array[int] = []
	for npc: Dictionary in _npcs():
		ids.append(int(npc.get("npc_id", 0)))
	return ids


func _fill_npc_select(select: OptionButton, chosen: int, ids: Array[int]) -> void:
	select.clear()
	select.add_item("—", 0)
	for id: int in ids:
		select.add_item(str(_npc(id).get("name", "?")), id)
	if chosen > 0 and select.get_item_index(chosen) < 0:
		select.add_item("NPC %d (fora da sala)" % chosen, chosen)
	select.select(maxi(0, select.get_item_index(chosen)))


func _open_tamer(id: int) -> void:
	var response := await EditorApi.read_tamer(id)
	if not is_inside_tree():
		return
	if not response.ok:
		_show_error(response.error)
		return
	var window := TamerWindow.new()
	window.setup(id, island_id, response.data.get("tamer") if response.data is Dictionary else null)
	window.saved.connect(func(_text: String) -> void: _reload())
	add_child(window)
	window.popup_centered()


func _reload() -> void:
	var response := await EditorApi.venue(island_id, interior_id)
	if not is_inside_tree() or not response.ok or not response.data is Dictionary:
		return
	venue = response.data
	_render()


func _on_save() -> void:
	_error.visible = false
	var errors := form_errors()
	if not errors.is_empty():
		_show_error("\n".join(errors))
		return
	_send(false)


func _send(confirm_loss: bool) -> void:
	var body := request_body()
	body["confirm_loss"] = confirm_loss
	_busy = true
	_save.disabled = true
	var response := await EditorApi.save_venue(island_id, interior_id, body)
	_busy = false
	if not is_inside_tree():
		return
	_save.disabled = false
	if not response.ok:
		if response.code == 409 and response.error.begins_with(LOSS_PREFIX) and not confirm_loss:
			_confirm.dialog_text = response.error + " Continuar?"
			_confirm.popup_centered()
			return
		_show_error(response.error)
		return
	saved.emit({"arena": "Arena salva", "league": "Liga salva"}.get(kind, "Prédio sem Arena"))
	queue_free()


func _show_error(text: String) -> void:
	_error.text = text
	_error.visible = true


func _row(parent: Control, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	parent.add_child(row)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = 150
	row.add_child(label)
	return row


func _title(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"BoldLabel"
	return label


func _spin(minimum: int, maximum: int) -> SpinBox:
	var box := SpinBox.new()
	box.min_value = minimum
	box.max_value = maximum
	box.step = 1
	box.rounded = true
	return box
