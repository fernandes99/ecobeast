class_name VenueWindow
extends Window

## A janela Arena / Liga (arena-editor/02, refeita na arena-rooms/03): marca a sala do
## prédio como Arena, Liga ou nada na ilha, gravada na hora no servidor, e abre a janela
## Domador de cada NPC da sala. Aberta pelo painel da peça no mapa e pela ferramenta NPC
## do modo Interiores.

signal saved(text: String)

const WINDOW_SIZE := Vector2i(1000, 900)
const KINDS: Array[String] = ["none", "arena", "league"]
const KIND_TITLES: Array[String] = ["Nada", "Arena", "Liga"]
const KIND_ABOUT: Array[String] = ["Uma sala comum, sem insígnia.", "O Mestre e a insígnia da ilha.", "4 Guardiões e o Campeão."]
const SYMBOLS: Array[String] = ["arena", "fire", "water", "flora", "earth", "wind", "volt", "ice", "metal", "toxin", "light", "shadow", "mind", "arcane", "beast"]
const SYMBOL_NAMES: Array[String] = ["Arena", "Fogo", "Água", "Flora", "Terra", "Vento", "Volt", "Gelo", "Metal", "Toxina", "Luz", "Sombra", "Psíquico", "Arcano", "Instinto"]
const MEMBER_TITLES: Array[String] = ["Guardião 1", "Guardião 2", "Guardião 3", "Guardião 4", "Campeão"]
## O padrão de `arenas.badge_color` no banco.
const DEFAULT_COLOR := "#7A6FF0"
const DEFAULT_BADGES := 12
const SYMBOL_CELL := 60.0
const SYMBOL_INSET := 7.0
const PREVIEW_SIZE := 136.0
const BADGE_COLUMN := 380.0
const LABEL_WIDTH := 130.0
const PORTRAIT_SCALE := 0.8
const MAX_MARK_COUNT := 12
const LOSS_PREFIX := "Isso apaga"
const NONE_TEXT := "A sala fica comum: os NPCs dela conversam e podem lutar como Domadores, mas sem insígnia nem regra de Arena."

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
var _none_box: Control
var _arena_box: Control
var _league_box: Control
var _orphans_box: VBoxContainer
var _name_edit: LineEdit
var _position_box: SpinBox
var _positions_label: Label
var _symbol_icons: Array[BadgeIcon] = []
var _symbol_buttons: Array[Button] = []
var _color_button: ColorPickerButton
var _preview: BadgeIcon
var _preview_name: Label
var _preview_symbol: Label
var _cap_check: CheckButton
var _cap_box: SpinBox
var _marks_box: VBoxContainer
var _add_mark: Button
var _boss_select: OptionButton
var _boss_status: Label
var _boss_team: Button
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
	var background := Panel.new()
	var back_style := StyleBoxFlat.new()
	back_style.bg_color = UiPalette.BACKGROUND_DEEP
	background.add_theme_stylebox_override(&"panel", back_style)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	add_child(margin)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override(&"separation", 12)
	margin.add_child(outer)

	var kinds := HBoxContainer.new()
	kinds.add_theme_constant_override(&"separation", 10)
	outer.add_child(kinds)
	var group := ButtonGroup.new()
	for index in KINDS.size():
		var button := _choice_button(KIND_TITLES[index], KIND_ABOUT[index], group)
		var value := KINDS[index]
		button.pressed.connect(func() -> void: set_kind(value))
		kinds.add_child(button)
		_kind_buttons.append(button)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 12)
	scroll.add_child(column)
	_orphans_box = VBoxContainer.new()
	_orphans_box.add_theme_constant_override(&"separation", 6)
	column.add_child(_orphans_box)
	var none_card := _card(column, "Sala comum")
	none_card.add_child(_note(NONE_TEXT))
	_none_box = none_card.get_parent()
	_build_arena(column)
	_build_league(column)
	var npcs := _card(column, "NPCs da sala", "Quem luta precisa ser Domador, com a equipe. O botão Equipe abre a janela Domador.")
	_npcs_box = VBoxContainer.new()
	_npcs_box.add_theme_constant_override(&"separation", 6)
	npcs.add_child(_npcs_box)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 10)
	outer.add_child(footer)
	_error = Label.new()
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_error.add_theme_color_override(&"font_color", UiPalette.DANGER)
	footer.add_child(_error)
	_cancel = Button.new()
	_cancel.text = "Cancelar"
	_cancel.theme_type_variation = &"OutlineButton"
	_cancel.focus_mode = Control.FOCUS_NONE
	_cancel.custom_minimum_size.x = 150.0
	_cancel.pressed.connect(queue_free)
	footer.add_child(_cancel)
	_save = Button.new()
	_save.text = "Salvar"
	_save.focus_mode = Control.FOCUS_NONE
	_save.custom_minimum_size.x = 170.0
	_save.pressed.connect(_on_save)
	footer.add_child(_save)
	_confirm = ConfirmationDialog.new()
	_confirm.ok_button_text = "Apagar e salvar"
	_confirm.confirmed.connect(func() -> void: _send(true))
	add_child(_confirm)
	close_requested.connect(queue_free)


func _build_arena(parent: Control) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override(&"separation", 12)
	parent.add_child(columns)
	_arena_box = columns
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override(&"separation", 12)
	columns.add_child(left)

	var identity := _card(left, "Identidade")
	_name_edit = LineEdit.new()
	_name_edit.max_length = 40
	_name_edit.placeholder_text = "Arena de Pedra"
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.text_changed.connect(func(text: String) -> void:
		arena_name = text
		_refresh_preview())
	_field(identity, "Nome", _name_edit)
	_position_box = _spin(1, 99)
	_position_box.value_changed.connect(func(value: float) -> void: arena_position = int(value))
	_field(identity, "Ordem na ilha", _position_box)
	_positions_label = _note("")
	identity.add_child(_positions_label)

	var rules := _card(left, "Regras da casa", "Opcionais. Valem na luta contra qualquer Domador desta sala.")
	var cap_row := HBoxContainer.new()
	cap_row.add_theme_constant_override(&"separation", 10)
	rules.add_child(cap_row)
	_cap_check = CheckButton.new()
	_cap_check.text = "Nível máximo"
	_cap_check.focus_mode = Control.FOCUS_NONE
	_cap_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cap_check.toggled.connect(func(on: bool) -> void:
		level_cap_on = on
		_render())
	cap_row.add_child(_cap_check)
	_cap_box = _spin(1, 100)
	_cap_box.value_changed.connect(func(value: float) -> void: level_cap = int(value))
	cap_row.add_child(_cap_box)
	rules.add_child(_note("Quem tiver um Ecobeast acima do nível não entra."))
	rules.add_child(HSeparator.new())
	var marks_title := Label.new()
	marks_title.text = "Marcas no chão desde o começo"
	rules.add_child(marks_title)
	_marks_box = VBoxContainer.new()
	_marks_box.add_theme_constant_override(&"separation", 6)
	rules.add_child(_marks_box)
	_add_mark = _outline("+ Adicionar marca", add_mark)
	rules.add_child(_add_mark)

	var boss := _card(left, "Mestre", "O NPC da sala que dá a insígnia. Precisa ser Domador desta ilha.")
	_boss_select = OptionButton.new()
	_boss_select.focus_mode = Control.FOCUS_NONE
	_boss_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boss_select.item_selected.connect(func(index: int) -> void:
		boss_npc_id = _boss_select.get_item_id(index)
		_render())
	boss.add_child(_boss_select)
	_boss_status = _note("")
	boss.add_child(_boss_status)
	_boss_team = _outline("Equipe do Mestre", func() -> void:
		if boss_npc_id > 0:
			_open_tamer(boss_npc_id))
	boss.add_child(_boss_team)

	var badge := _card(columns, "Insígnia")
	var badge_panel := badge.get_parent() as Control
	badge_panel.custom_minimum_size.x = BADGE_COLUMN
	badge_panel.size_flags_horizontal = Control.SIZE_FILL
	badge_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var medal := PanelContainer.new()
	medal.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 14.0))
	badge.add_child(medal)
	var medal_box := VBoxContainer.new()
	medal_box.alignment = BoxContainer.ALIGNMENT_CENTER
	medal_box.add_theme_constant_override(&"separation", 4)
	medal.add_child(medal_box)
	var center := CenterContainer.new()
	medal_box.add_child(center)
	_preview = BadgeIcon.new()
	_preview.custom_minimum_size = Vector2(PREVIEW_SIZE, PREVIEW_SIZE)
	center.add_child(_preview)
	_preview_name = Label.new()
	_preview_name.theme_type_variation = &"BoldLabel"
	_preview_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preview_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	medal_box.add_child(_preview_name)
	_preview_symbol = _note("")
	_preview_symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	medal_box.add_child(_preview_symbol)
	_color_button = ColorPickerButton.new()
	_color_button.edit_alpha = false
	_color_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_color_button.custom_minimum_size.y = 40.0
	_color_button.color_changed.connect(func(color: Color) -> void:
		badge_color = "#" + color.to_html(false).to_upper()
		_render())
	_field(badge, "Cor", _color_button, 60.0)
	var symbols_title := Label.new()
	symbols_title.text = "Símbolo"
	badge.add_child(symbols_title)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override(&"h_separation", 6)
	grid.add_theme_constant_override(&"v_separation", 6)
	badge.add_child(grid)
	for index in SYMBOLS.size():
		var slug := SYMBOLS[index]
		var button := _symbol_button()
		button.tooltip_text = SYMBOL_NAMES[index]
		var icon := BadgeIcon.new()
		icon.custom_minimum_size = Vector2.ZERO
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for side: Side in [SIDE_LEFT, SIDE_TOP]:
			icon.set_offset(side, SYMBOL_INSET)
		for side: Side in [SIDE_RIGHT, SIDE_BOTTOM]:
			icon.set_offset(side, -SYMBOL_INSET)
		button.add_child(icon)
		button.pressed.connect(func() -> void:
			badge_slug = slug
			_render())
		grid.add_child(button)
		_symbol_buttons.append(button)
		_symbol_icons.append(icon)


func _build_league(parent: Control) -> void:
	var holder := VBoxContainer.new()
	holder.add_theme_constant_override(&"separation", 12)
	parent.add_child(holder)
	_league_box = holder
	var info := _card(holder, "Liga")
	_league_note = Label.new()
	_league_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_league_note.add_theme_color_override(&"font_color", UiPalette.DANGER)
	info.add_child(_league_note)
	_league_name_edit = LineEdit.new()
	_league_name_edit.max_length = 40
	_league_name_edit.placeholder_text = "Liga de Auralis"
	_league_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_league_name_edit.text_changed.connect(func(text: String) -> void: league_name = text)
	_field(info, "Nome", _league_name_edit)
	_badges_box = _spin(1, 99)
	_badges_box.value_changed.connect(func(value: float) -> void: required_badges = int(value))
	_field(info, "Insígnias", _badges_box)
	info.add_child(_note("Quantas insígnias o Domador precisa para entrar."))
	var order := _card(holder, "Os 5 da Liga", "Lutas seguidas, sem cura, nesta ordem. Podem ser Domadores de qualquer ilha.")
	for slot in MEMBER_TITLES.size():
		var select := OptionButton.new()
		select.focus_mode = Control.FOCUS_NONE
		select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select.item_selected.connect(func(index: int) -> void: set_member(slot, select.get_item_id(index)))
		_field(order, MEMBER_TITLES[slot], select)
		_member_selects.append(select)


func _render() -> void:
	if _arena_box == null:
		return
	for index in KINDS.size():
		_kind_buttons[index].set_pressed_no_signal(KINDS[index] == kind)
	var other: Variant = venue.get("other_league")
	_kind_buttons[2].disabled = other is Dictionary and kind != "league"
	_kind_buttons[2].tooltip_text = "Já existe a Liga %s" % other.get("name", "") if other is Dictionary else ""
	_none_box.visible = kind == "none"
	_arena_box.visible = kind == "arena"
	_league_box.visible = kind == "league"
	_render_orphans()

	if _name_edit.text != arena_name:
		_name_edit.text = arena_name
	_position_box.set_value_no_signal(arena_position)
	_positions_label.text = used_positions_text()
	_positions_label.visible = not _positions_label.text.is_empty()
	var color := _color()
	for index in SYMBOLS.size():
		_symbol_icons[index].set_badge(SYMBOLS[index], color, true)
		_symbol_buttons[index].set_pressed_no_signal(SYMBOLS[index] == badge_slug)
	_color_button.color = color
	_refresh_preview()
	_cap_check.set_pressed_no_signal(level_cap_on)
	_cap_box.editable = level_cap_on
	_cap_box.modulate.a = 1.0 if level_cap_on else 0.45
	_cap_box.set_value_no_signal(level_cap)
	_render_marks()
	_fill_npc_select(_boss_select, boss_npc_id, _npc_ids())
	_render_boss()

	_league_note.text = "Já existe a Liga %s." % other.get("name", "") if other is Dictionary else ""
	_league_note.visible = other is Dictionary
	if _league_name_edit.text != league_name:
		_league_name_edit.text = league_name
	_badges_box.set_value_no_signal(required_badges)
	for slot in _member_selects.size():
		_fill_npc_select(_member_selects[slot], members[slot], league_choices(slot))
	_render_npcs()
	_save.disabled = _busy


func _color() -> Color:
	return Color.html(badge_color) if Color.html_is_valid(badge_color) else Color.html(DEFAULT_COLOR)


func _refresh_preview() -> void:
	_preview.set_badge(badge_slug, _color(), true)
	_preview_name.text = arena_name.strip_edges() if not arena_name.strip_edges().is_empty() else "Arena sem nome"
	_preview_symbol.text = "Símbolo: %s" % SYMBOL_NAMES[maxi(0, SYMBOLS.find(badge_slug))]


func _render_boss() -> void:
	_boss_team.disabled = boss_npc_id <= 0 or _npc(boss_npc_id).is_empty()
	if boss_npc_id <= 0:
		_boss_status.text = "Escolha o Mestre entre os NPCs da sala." if not _npcs().is_empty() else "Ponha os NPCs nesta sala pelo modo Interiores antes."
		_boss_status.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	elif _has_team(boss_npc_id, true):
		_boss_status.text = "Pronto: %s." % _seal(_npc(boss_npc_id))
		_boss_status.add_theme_color_override(&"font_color", UiPalette.HP_HIGH)
	else:
		_boss_status.text = _needs_team(boss_npc_id)
		_boss_status.add_theme_color_override(&"font_color", UiPalette.DANGER)


func _render_orphans() -> void:
	for child: Node in _orphans_box.get_children():
		child.queue_free()
	if kind == "league":
		return
	var orphans: Array = venue.get("orphans", [])
	if orphans.is_empty():
		return
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.WARNING, 12.0))
	_orphans_box.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	panel.add_child(box)
	var title_label := Label.new()
	title_label.text = "Arenas sem prédio nesta ilha"
	title_label.theme_type_variation = &"BoldLabel"
	box.add_child(title_label)
	box.add_child(_note("Mover uma para cá guarda as insígnias de quem já venceu."))
	for orphan: Variant in orphans:
		if not orphan is Dictionary:
			continue
		var id := int(orphan.get("id", 0))
		var button := _outline("Mover a Arena %s para esta sala" % orphan.get("name", ""), func() -> void: move_orphan(id))
		button.tooltip_text = "Guarda as insígnias de %d jogador(es)." % int(orphan.get("winners", 0))
		button.toggle_mode = true
		button.button_pressed = move_arena_id == id
		button.disabled = venue.get("arena") is Dictionary
		box.add_child(button)


func _render_marks() -> void:
	for child: Node in _marks_box.get_children():
		child.queue_free()
	if marks.is_empty():
		_marks_box.add_child(_note("Nenhuma marca."))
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
		var remove := QuestEditorStyle.mini("✕", func() -> void:
			marks.remove_at(at)
			_render(), true)
		remove.tooltip_text = "Tirar a marca"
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
		_npcs_box.add_child(_note("Nenhum NPC. Ponha os NPCs nesta sala pelo modo Interiores."))
		return
	for npc: Dictionary in npcs:
		var id := int(npc.get("npc_id", 0))
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 8.0))
		_npcs_box.add_child(panel)
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 10)
		panel.add_child(row)
		row.add_child(NpcListRow._portrait(id))
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		texts.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(texts)
		var top := HBoxContainer.new()
		top.add_theme_constant_override(&"separation", 8)
		texts.add_child(top)
		var name_label := Label.new()
		name_label.text = str(npc.get("name", ""))
		name_label.theme_type_variation = &"BoldLabel"
		top.add_child(name_label)
		var role := _role(id)
		if not role.is_empty():
			top.add_child(_chip(role, UiPalette.WARNING))
		var seal := _note(_seal(npc))
		var ready := _has_team(id, role == "Mestre")
		if not role.is_empty() and not ready:
			seal.text = _needs_team(id)
			seal.add_theme_color_override(&"font_color", UiPalette.DANGER)
		texts.add_child(seal)
		var button := _outline("Equipe", func() -> void: _open_tamer(id))
		button.size_flags_horizontal = Control.SIZE_SHRINK_END
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.custom_minimum_size.x = 120.0
		row.add_child(button)


## O papel do NPC na escolha de agora: Mestre ou o lugar dele na Liga.
func _role(id: int) -> String:
	if kind == "arena" and id == boss_npc_id:
		return "Mestre"
	if kind == "league":
		var at := members.find(id)
		if at >= 0:
			return MEMBER_TITLES[at]
	return ""


func _seal(npc: Dictionary) -> String:
	var tamer: Variant = npc.get("tamer")
	if not tamer is Dictionary or int(tamer.get("creatures", 0)) <= 0:
		return "Só conversa: sem equipe."
	var count := int(tamer.get("creatures", 0))
	if int(tamer.get("island_id", 0)) != island_id:
		return "Domador de %s · %d Ecobeasts" % [tamer.get("island_name", "?"), count]
	return "Domador · %d %s" % [count, "Ecobeast" if count == 1 else "Ecobeasts"]


func _npc_ids() -> Array[int]:
	var ids: Array[int] = []
	for npc: Dictionary in _npcs():
		ids.append(int(npc.get("npc_id", 0)))
	return ids


func _fill_npc_select(select: OptionButton, chosen: int, ids: Array[int]) -> void:
	select.clear()
	select.add_item("Escolha um NPC", 0)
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


# Peças da janela.

## Um cartão com o título e, embaixo, a explicação; devolve a coluna de dentro.
func _card(parent: Control, title_text: String, about := "") -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.BORDER, 14.0))
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	panel.add_child(box)
	var heading := Label.new()
	heading.text = title_text
	heading.theme_type_variation = &"BoldLabel"
	box.add_child(heading)
	if not about.is_empty():
		box.add_child(_note(about))
	return box


func _field(parent: Control, text: String, control: Control, width := LABEL_WIDTH) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 10)
	parent.add_child(row)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = width
	label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	row.add_child(label)
	row.add_child(control)


func _note(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	label.add_theme_font_size_override(&"font_size", QuestEditorStyle.LABEL_FONT)
	return label


func _chip(text: String, color: Color) -> Label:
	var chip := Label.new()
	chip.text = text
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	chip.add_theme_color_override(&"font_color", UiPalette.BACKGROUND_DEEP)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(4)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	chip.add_theme_stylebox_override(&"normal", style)
	return chip


func _outline(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = &"OutlineButton"
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	return button


## Um cartão de escolha (Nada, Arena e Liga): o título e a frase, com a borda acesa no escolhido.
func _choice_button(title_text: String, about: String, group: ButtonGroup) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_group = group
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 76.0
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_style_toggle(button, UiPalette.SURFACE, 12.0)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override(&"separation", 2)
	button.add_child(box)
	var heading := Label.new()
	heading.text = title_text
	heading.theme_type_variation = &"BoldLabel"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(heading)
	var line := _note(about)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(line)
	return button


func _symbol_button() -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(SYMBOL_CELL, SYMBOL_CELL)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_style_toggle(button, UiPalette.BACKGROUND_DEEP, 0.0)
	return button


## Os estados de um botão que é um cartão: o fundo, a borda clara ao passar e a acesa no escolhido.
static func _style_toggle(button: Button, background: Color, margin: float) -> void:
	var idle := QuestEditorStyle.box_style(background, UiPalette.BORDER, margin)
	var hover := QuestEditorStyle.box_style(UiPalette.SURFACE_RAISED, UiPalette.TEXT_SECONDARY, margin)
	var chosen := QuestEditorStyle.box_style(UiPalette.SURFACE_RAISED, UiPalette.ACCENT, margin)
	chosen.set_border_width_all(3)
	var disabled := QuestEditorStyle.box_style(background, UiPalette.BORDER, margin)
	disabled.bg_color.a = 0.4
	button.add_theme_stylebox_override(&"normal", idle)
	button.add_theme_stylebox_override(&"hover", hover)
	button.add_theme_stylebox_override(&"pressed", chosen)
	button.add_theme_stylebox_override(&"hover_pressed", chosen)
	button.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	button.add_theme_stylebox_override(&"disabled", disabled)


func _spin(minimum: int, maximum: int) -> SpinBox:
	var box := SpinBox.new()
	box.min_value = minimum
	box.max_value = maximum
	box.step = 1
	box.rounded = true
	box.custom_minimum_size.x = 130.0
	return box
