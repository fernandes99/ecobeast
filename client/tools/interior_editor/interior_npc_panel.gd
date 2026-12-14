class_name InteriorNpcPanel
extends ScrollContainer

## A ferramenta NPC do modo Interiores (interiors/03, refeita na arena-rooms/02), em
## cartões: a sala (a ilha dos Domadores e a Arena / Liga), os NPCs postos nela, o NPC
## escolhido (a fala, a voz, a ação, a aparência e o Domador) e o catálogo, de onde se
## escolhe, cria, edita e exclui o NPC que o próximo clique na sala põe.

signal changed(npc_id: int, dialogue: String, action_type_id: int)
signal select_requested(index: int)
signal remove_requested
signal message(text: String, error: bool)
## O catálogo mudou (um NPC criado, editado, vestido ou excluído): a sala redesenha.
signal catalog_changed

const NO_ACTION := 0
const DIALOGUE_HEIGHT := 120.0
const NAME_FONT := 28
const STATUS_FONT := 20
const LEAGUE_TITLES: Array[String] = ["Guardião 1", "Guardião 2", "Guardião 3", "Guardião 4", "Campeão"]
const NO_ISLAND_TEXT := "Nenhum prédio abre esta sala. No mapa, escolha um prédio na ferramenta Peças, ponha esta sala no campo Sala e salve a ilha: os Domadores daqui são dessa ilha."
const PLACE_HINT := "Escolha um NPC e clique num quadrado livre da sala. Arraste para mover; botão direito ou Delete tira."

## Salva a sala aberta; devolve se deu certo (o editor pede antes de abrir a Arena / Liga).
var save_room: Callable = func() -> bool: return true
## Se a sala aberta tem mudanças sem salvar.
var room_dirty: Callable = func() -> bool: return false
## A sala do rascunho, que o desfazer troca por outro objeto a cada passo.
var current_room: Callable = func() -> Interior: return null

var _room_id := 0
var _selected: InteriorNpc = null
var _next_npc := 0
var _islands: Array[Dictionary] = []
var _island_id := 0
var _venue: Dictionary = {}
## O Domador de cada NPC (o corpo do GET, ou nulo quando ele não luta).
var _tamers: Dictionary[int, Variant] = {}
var _loading_tamers: Dictionary[int, bool] = {}
var _list_key := ""
var _room_rows: Array[NpcListRow] = []
var _catalog_rows: Dictionary[int, NpcListRow] = {}
var _room_group := ButtonGroup.new()
var _catalog_group := ButtonGroup.new()

var _box: VBoxContainer
var _island_option: OptionButton
var _island_value: Label
var _island_warning: Label
var _venue_status: Label
var _venue_button: Button
var _room_header: Label
var _room_list: VBoxContainer
var _room_empty: Label
var _selected_card: Control
var _selected_portrait: Control
var _selected_portrait_box: Control
var _selected_name: Label
var _selected_about: Label
var _appearance_button: Button
var _dialogue: TextEdit
var _voice: NpcVoiceRow
var _bust: NpcBustRow
var _action: OptionButton
var _fight_status: Label
var _fight_button: Button
var _catalog: NpcCatalogForm
var _search: LineEdit
var _next_label: Label
var _catalog_list: VBoxContainer


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override(&"separation", 10)
	add_child(_box)
	_build_room_card()
	_build_room_list()
	_build_selected_card()
	_build_catalog_card()
	show_npc(null)


# O que o editor chama.

## Recarrega as listas do catálogo (chamado ao abrir o modo).
func refresh_lists() -> void:
	_action.clear()
	_action.add_item("Sem ação", NO_ACTION)
	for row: Dictionary in GameData.get_rows("action_types"):
		_action.add_item(str(row.get("name", "")), int(row.get("id", 0)))
	_build_catalog_list()


## A sala aberta mudou (outra sala, ou a mesma depois de salvar): relê as ilhas, a Arena e
## os Domadores.
func set_room(room_id: int) -> void:
	if room_id != _room_id:
		_islands.clear()
		_island_id = 0
		_venue = {}
		_tamers.clear()
		_refresh_island_row()
	_room_id = room_id
	_list_key = ""
	refresh_room()
	if room_id > 0:
		_load_islands()


## O rascunho mudou (pôr, mover, apagar, desfazer): a lista e os selos.
func refresh_room() -> void:
	_rebuild_room_list()
	_refresh_catalog_counts()
	_load_missing_tamers()


func show_npc(npc: InteriorNpc) -> void:
	if npc != _selected and _voice != null:
		_voice.close_preview()
	_selected = npc
	refresh_room()
	_selected_card.visible = npc != null
	if npc == null:
		return
	var row := GameData.get_npc(npc.npc_id)
	if _selected_portrait != null:
		_selected_portrait.queue_free()
	_selected_portrait = NpcListRow._portrait(npc.npc_id)
	_selected_portrait_box.add_child(_selected_portrait)
	_selected_name.text = str(row.get("name", "?"))
	var about := str(row.get("description", ""))
	_selected_about.text = "%s%sQuadrado (%d, %d)" % [about, "  ·  " if not about.is_empty() else "", npc.cell.x, npc.cell.y]
	_appearance_button.visible = TamerAppearance.for_npc(npc.npc_id) != null
	if _dialogue.text != npc.dialogue:
		_dialogue.text = npc.dialogue
	_voice.set_npc(npc.npc_id)
	_bust.set_npc(npc.npc_id)
	_action.select(maxi(0, _action.get_item_index(npc.action_type_id if npc.action_type_id > 0 else NO_ACTION)))
	_refresh_fight()


## O NPC que o próximo clique numa casa livre põe, com a fala padrão dele.
func values() -> Dictionary:
	return {"npc_id": _next_npc, "dialogue": "", "action_type_id": NO_ACTION}


# Os cartões.

func _build_room_card() -> void:
	var card := QuestEditorStyle.card(_box, "Esta sala")
	var island_row := HBoxContainer.new()
	island_row.add_theme_constant_override(&"separation", 8)
	card.add_child(island_row)
	var island_label := _secondary("Ilha dos Domadores")
	island_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	island_row.add_child(island_label)
	_island_value = Label.new()
	_island_value.theme_type_variation = &"BoldLabel"
	island_row.add_child(_island_value)
	_island_option = OptionButton.new()
	_island_option.focus_mode = Control.FOCUS_NONE
	_island_option.tooltip_text = "Mais de uma ilha abre esta sala: os Domadores ficam na escolhida."
	_island_option.item_selected.connect(func(item: int) -> void: _choose_island(_island_option.get_item_id(item)))
	island_row.add_child(_island_option)
	_island_warning = _wrapped("", UiPalette.WARNING)
	card.add_child(_island_warning)
	_venue_status = _wrapped("", UiPalette.TEXT)
	_venue_status.add_theme_font_size_override(&"font_size", STATUS_FONT)
	card.add_child(_venue_status)
	_venue_button = Button.new()
	_venue_button.text = "Arena / Liga…"
	_venue_button.focus_mode = Control.FOCUS_NONE
	_venue_button.tooltip_text = "Marca esta sala como Arena (com o Mestre e a insígnia), como a Liga ou nada. Salva a sala antes."
	_venue_button.pressed.connect(_open_venue)
	card.add_child(_venue_button)


func _build_room_list() -> void:
	var card := QuestEditorStyle.card(_box)
	_room_header = Label.new()
	_room_header.theme_type_variation = &"BoldLabel"
	card.add_child(_room_header)
	_room_list = VBoxContainer.new()
	_room_list.add_theme_constant_override(&"separation", 4)
	card.add_child(_room_list)
	_room_empty = _wrapped("Nenhum NPC ainda. Escolha um no catálogo, embaixo, e clique na sala.", UiPalette.TEXT_SECONDARY)
	card.add_child(_room_empty)


func _build_selected_card() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.ACCENT, 12.0))
	_box.add_child(panel)
	_selected_card = panel
	var card := VBoxContainer.new()
	card.add_theme_constant_override(&"separation", 8)
	panel.add_child(card)

	var head := HBoxContainer.new()
	head.add_theme_constant_override(&"separation", 10)
	card.add_child(head)
	_selected_portrait_box = Control.new()
	_selected_portrait_box.custom_minimum_size = NpcListRow.PORTRAIT
	head.add_child(_selected_portrait_box)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_child(titles)
	_selected_name = Label.new()
	_selected_name.theme_type_variation = &"BoldLabel"
	_selected_name.add_theme_font_size_override(&"font_size", NAME_FONT)
	_selected_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	titles.add_child(_selected_name)
	_selected_about = _wrapped("", UiPalette.TEXT_SECONDARY)
	titles.add_child(_selected_about)

	var tools := HBoxContainer.new()
	tools.add_theme_constant_override(&"separation", 6)
	card.add_child(tools)
	tools.add_child(_outline("Editar no catálogo", func() -> void:
		if _selected != null:
			_catalog.open_form(_selected.npc_id)
			ensure_control_visible.call_deferred(_catalog)))
	_appearance_button = _outline("Aparência", _open_appearance)
	_appearance_button.tooltip_text = "Veste o NPC pessoa: o corpo, a pele, as peças e as cores. Vale para ele em todo lugar."
	tools.add_child(_appearance_button)

	var dialogue_head := HBoxContainer.new()
	card.add_child(dialogue_head)
	var dialogue_label := _secondary("Fala · uma linha em branco separa as falas")
	dialogue_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue_head.add_child(dialogue_label)
	var default_button := QuestEditorStyle.mini("Fala padrão", _use_default_dialogue)
	default_button.tooltip_text = "Troca pela fala padrão do catálogo."
	dialogue_head.add_child(default_button)
	_dialogue = TextEdit.new()
	_dialogue.custom_minimum_size.y = DIALOGUE_HEIGHT
	_dialogue.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_dialogue.placeholder_text = "Bem-vindo à Arena!\n\nQuer enfrentar o Mestre?"
	_dialogue.focus_exited.connect(_emit)
	card.add_child(_dialogue)
	_voice = NpcVoiceRow.new(false)
	_voice.dialogue_of = func() -> String: return _dialogue.text
	_voice.message.connect(func(text: String, error: bool) -> void: message.emit(text, error))
	card.add_child(_voice)
	_bust = NpcBustRow.new()
	_bust.message.connect(func(text: String, error: bool) -> void: message.emit(text, error))
	card.add_child(_bust)
	var action_row := HBoxContainer.new()
	card.add_child(action_row)
	var action_label := Label.new()
	action_label.text = "Ação depois da última fala"
	action_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_row.add_child(action_label)
	_action = OptionButton.new()
	_action.focus_mode = Control.FOCUS_NONE
	_action.item_selected.connect(func(_item: int) -> void: _emit())
	action_row.add_child(_action)

	var fight := PanelContainer.new()
	fight.add_theme_stylebox_override(&"panel", QuestEditorStyle.choice_style(1))
	card.add_child(fight)
	var fight_box := VBoxContainer.new()
	fight_box.add_theme_constant_override(&"separation", 6)
	fight.add_child(fight_box)
	var fight_title := Label.new()
	fight_title.text = "Luta"
	fight_title.theme_type_variation = &"BoldLabel"
	fight_box.add_child(fight_title)
	_fight_status = _wrapped("", UiPalette.TEXT_SECONDARY)
	fight_box.add_child(_fight_status)
	_fight_button = Button.new()
	_fight_button.focus_mode = Control.FOCUS_NONE
	_fight_button.pressed.connect(_open_tamer)
	fight_box.add_child(_fight_button)

	var remove := Button.new()
	remove.text = "Tirar da sala  (Delete)"
	remove.tooltip_text = "Tira este NPC da sala; ele continua no catálogo."
	remove.theme_type_variation = &"DangerButton"
	remove.focus_mode = Control.FOCUS_NONE
	remove.pressed.connect(func() -> void: remove_requested.emit())
	card.add_child(remove)


func _build_catalog_card() -> void:
	var card := QuestEditorStyle.card(_box, "Pôr um NPC")
	card.add_child(_wrapped(PLACE_HINT, UiPalette.TEXT_SECONDARY))
	_catalog = NpcCatalogForm.new()
	_catalog.placed_in_draft = func(id: int) -> bool: return _room_count(id) > 0
	_catalog.message.connect(func(text: String, error: bool) -> void: message.emit(text, error))
	_catalog.saved.connect(_on_catalog_saved)
	_catalog.removed.connect(_on_catalog_removed)
	card.add_child(_catalog)
	_search = LineEdit.new()
	_search.placeholder_text = "Buscar NPC pelo nome ou descrição"
	_search.clear_button_enabled = true
	_search.text_changed.connect(func(_text: String) -> void: _filter_catalog())
	card.add_child(_search)
	_next_label = Label.new()
	_next_label.add_theme_color_override(&"font_color", UiPalette.ACCENT)
	_next_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(_next_label)
	_catalog_list = VBoxContainer.new()
	_catalog_list.add_theme_constant_override(&"separation", 4)
	card.add_child(_catalog_list)


# A sala: a ilha e a Arena / Liga.

func _load_islands() -> void:
	var room_id := _room_id
	var response := await EditorApi.interior_islands(room_id)
	if _room_id != room_id:
		return
	_islands.clear()
	if response.ok and response.data is Dictionary:
		for island: Variant in response.data.get("islands", []):
			if island is Dictionary:
				_islands.append(island)
	elif not response.ok:
		message.emit(response.error, true)
	var ids: Array[int] = []
	for island: Dictionary in _islands:
		ids.append(int(island.get("id", 0)))
	if not ids.has(_island_id):
		_island_id = ids[0] if not ids.is_empty() else 0
	_refresh_island_row()
	_load_venue()
	_reload_tamers()


func _refresh_island_row() -> void:
	_island_option.clear()
	for island: Dictionary in _islands:
		_island_option.add_item(str(island.get("name", "?")), int(island.get("id", 0)))
	_island_option.select(maxi(0, _island_option.get_item_index(_island_id)))
	_island_option.visible = _islands.size() > 1
	_island_value.visible = _islands.size() == 1
	_island_value.text = str(_islands[0].get("name", "?")) if _islands.size() == 1 else ""
	_island_warning.visible = _islands.is_empty() and _room_id > 0
	_island_warning.text = NO_ISLAND_TEXT
	_venue_button.disabled = _island_id <= 0
	_refresh_venue_status()


func _choose_island(id: int) -> void:
	_island_id = id
	_venue = {}
	_refresh_island_row()
	_load_venue()
	_refresh_fight()


func _load_venue() -> void:
	_venue = {}
	_refresh_venue_status()
	if _room_id <= 0 or _island_id <= 0:
		return
	var room_id := _room_id
	var island := _island_id
	var response := await EditorApi.venue(island, room_id)
	if _room_id != room_id or _island_id != island:
		return
	if response.ok and response.data is Dictionary:
		_venue = response.data
	_refresh_venue_status()
	_list_key = ""
	refresh_room()
	_refresh_fight()


func _refresh_venue_status() -> void:
	var arena: Variant = _venue.get("arena")
	var league: Variant = _venue.get("league")
	if arena is Dictionary:
		var boss := int(arena.get("boss_npc_id", 0))
		_venue_status.text = "Arena: %s  ·  Mestre: %s" % [arena.get("name", ""), GameData.get_npc(boss).get("name", "?") if boss > 0 else "nenhum"]
		_venue_status.add_theme_color_override(&"font_color", UiPalette.WARNING)
	elif league is Dictionary:
		_venue_status.text = "Liga: %s  ·  %d insígnias" % [league.get("name", ""), int(league.get("required_badges", 0))]
		_venue_status.add_theme_color_override(&"font_color", UiPalette.WARNING)
	else:
		_venue_status.text = "Sala comum: ainda não é Arena nem Liga." if _island_id > 0 else ""
		_venue_status.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	_venue_status.visible = not _venue_status.text.is_empty()


func _open_venue() -> void:
	if _room_id <= 0 or _island_id <= 0:
		return
	_venue_button.disabled = true
	if room_dirty.call():
		var saved: bool = await save_room.call()
		if not saved:
			_venue_button.disabled = false
			return
	var room_id := _room_id
	var island := _island_id
	var response := await EditorApi.venue(island, room_id)
	_venue_button.disabled = _island_id <= 0
	if not response.ok or not response.data is Dictionary:
		message.emit(response.error, true)
		return
	var window := VenueWindow.new()
	window.setup(island, room_id, response.data)
	window.saved.connect(func(text: String) -> void:
		message.emit(text, false)
		_load_venue()
		_reload_tamers())
	add_child(window)
	window.popup_centered()


# Os NPCs da sala.

func _rebuild_room_list() -> void:
	var room: Interior = current_room.call()
	if room == null:
		_clear_room_rows()
		_room_header.text = "NPCs nesta sala"
		_room_empty.visible = false
		return
	var parts: Array[String] = []
	for npc: InteriorNpc in room.npcs:
		parts.append("%d:%d:%d:%s" % [npc.npc_id, npc.cell.x, npc.cell.y, str(_tamers.get(npc.npc_id) != null)])
	var key := ",".join(parts)
	if key != _list_key:
		_list_key = key
		_clear_room_rows()
		for index: int in room.npcs.size():
			var npc := room.npcs[index]
			var row := NpcListRow.new(npc.npc_id, _room_group)
			row.button.disabled = false
			row.button.pressed.connect(func() -> void: select_requested.emit(index))
			_room_list.add_child(row.button)
			_room_rows.append(row)
	for index: int in _room_rows.size():
		var npc := room.npcs[index]
		var row := _room_rows[index]
		row.button.set_pressed_no_signal(npc == _selected)
		var lines := MapNpc.paragraphs(npc.dialogue)
		row.set_subtitle("“%s”" % lines[0] if not lines.is_empty() else "Sem fala")
		var badge := _badge(npc.npc_id)
		row.set_tamer_label(badge[0], badge[1])
	_room_header.text = "NPCs nesta sala (%d)" % room.npcs.size()
	_room_empty.visible = room.npcs.is_empty()


func _clear_room_rows() -> void:
	for row: NpcListRow in _room_rows:
		row.button.queue_free()
	_room_rows.clear()


## O selo de quem luta: Mestre, o lugar na Liga ou "Domador · N", com a cor.
func _badge(npc_id: int) -> Array:
	var arena: Variant = _venue.get("arena")
	if arena is Dictionary and int(arena.get("boss_npc_id", 0)) == npc_id:
		return ["Mestre", UiPalette.WARNING]
	var league: Variant = _venue.get("league")
	if league is Dictionary:
		var members: Array = league.get("members", [])
		var at := members.find(npc_id)
		if at >= 0 and at < LEAGUE_TITLES.size():
			return [LEAGUE_TITLES[at], UiPalette.WARNING]
	var tamer: Variant = _tamers.get(npc_id)
	if tamer is Dictionary:
		var creatures: Array = tamer.get("creatures", [])
		return ["Domador · %d" % creatures.size(), UiPalette.DANGER]
	return ["", UiPalette.DANGER]


func _room_count(npc_id: int) -> int:
	var count := 0
	var room: Interior = current_room.call()
	if room != null:
		for npc: InteriorNpc in room.npcs:
			if npc.npc_id == npc_id:
				count += 1
	return count


# O NPC escolhido.

func _emit() -> void:
	if _selected != null:
		changed.emit(_selected.npc_id, _dialogue.text, _action.get_selected_id())


func _use_default_dialogue() -> void:
	if _selected == null:
		return
	_dialogue.text = str(GameData.get_npc(_selected.npc_id).get("default_dialogue", ""))
	_emit()


func _open_appearance() -> void:
	if _selected == null:
		return
	NpcAppearanceWindow.open(self, _selected.npc_id, func() -> void:
		_build_catalog_list()
		_list_key = ""
		show_npc(_selected)
		catalog_changed.emit())


func _refresh_fight() -> void:
	if _selected == null:
		return
	var id := _selected.npc_id
	var tamer: Variant = _tamers.get(id)
	var badge := _badge(id)
	_fight_button.disabled = _island_id <= 0 or _loading_tamers.has(id)
	if _island_id <= 0:
		_fight_status.text = "Ligue a sala a um prédio de uma ilha para este NPC poder lutar."
		_fight_button.text = "Tornar Domador"
		return
	if _loading_tamers.has(id):
		_fight_status.text = "Lendo…"
		_fight_button.text = "Domador"
		return
	if not tamer is Dictionary:
		_fight_status.text = "Só conversa. Como Domador, luta depois da última fala."
		_fight_button.text = "Tornar Domador"
		return
	var creatures: Array = tamer.get("creatures", [])
	var size := int(tamer.get("size", 1))
	var team: Array[String] = []
	for creature: Variant in creatures:
		if creature is Dictionary:
			var species := GameData.get_species(int(creature.get("species_id", 0)))
			team.append("%s Nv. %d" % [species.name if species != null else "?", int(creature.get("level", 0))])
	var role := "%s  ·  " % badge[0] if not str(badge[0]).begins_with("Domador") else ""
	var place := "" if int(tamer.get("island_id", 0)) == _island_id else "  ·  de %s" % tamer.get("island_name", "?")
	_fight_status.text = "%sDomador %d×%d%s\n%s" % [role, size, size, place, ", ".join(team)]
	_fight_button.text = "Editar Domador"


func _open_tamer() -> void:
	if _selected == null or _island_id <= 0:
		return
	var id := _selected.npc_id
	_fight_button.disabled = true
	var response := await EditorApi.read_tamer(id)
	_fight_button.disabled = false
	if not response.ok:
		message.emit(response.error, true)
		return
	var window := TamerWindow.new()
	window.setup(id, _island_id, response.data.get("tamer") if response.data is Dictionary else null)
	window.saved.connect(func(text: String) -> void:
		message.emit(text, false)
		_tamers.erase(id)
		_load_venue()
		_load_missing_tamers())
	add_child(window)
	window.popup_centered()


# Os Domadores, lidos um por NPC e guardados até a sala mudar.

func _reload_tamers() -> void:
	_tamers.clear()
	_load_missing_tamers()


func _load_missing_tamers() -> void:
	var room: Interior = current_room.call()
	if room == null:
		return
	for npc: InteriorNpc in room.npcs:
		if not _tamers.has(npc.npc_id) and not _loading_tamers.has(npc.npc_id):
			_load_tamer(npc.npc_id)


func _load_tamer(id: int) -> void:
	_loading_tamers[id] = true
	var response := await EditorApi.read_tamer(id)
	_loading_tamers.erase(id)
	if not is_inside_tree():
		return
	_tamers[id] = response.data.get("tamer") if response.ok and response.data is Dictionary else null
	_list_key = ""
	_rebuild_room_list()
	if _selected != null and _selected.npc_id == id:
		_refresh_fight()


# O catálogo.

func _build_catalog_list() -> void:
	for row: NpcListRow in _catalog_rows.values():
		row.button.queue_free()
	_catalog_rows.clear()
	for npc: Dictionary in GameData.get_rows("npcs"):
		var id := int(npc.get("id", 0))
		var row := NpcListRow.new(id, _catalog_group)
		row.place_word = "Na sala"
		row.place_hint = "Já está nesta sala; dá para pôr outro igual."
		row.button.pressed.connect(_pick_next.bind(id))
		_catalog_list.add_child(row.button)
		_catalog_rows[id] = row
		if _next_npc == 0 and not row.button.disabled:
			_next_npc = id
	if not _catalog_rows.has(_next_npc):
		_next_npc = 0
	_pick_next(_next_npc)
	_filter_catalog()


func _refresh_catalog_counts() -> void:
	for id: int in _catalog_rows:
		_catalog_rows[id].set_counts(_room_count(id), -1)


func _filter_catalog() -> void:
	var query := _search.text.strip_edges()
	for row: NpcListRow in _catalog_rows.values():
		row.button.visible = row.matches(query)


func _pick_next(id: int) -> void:
	_next_npc = id
	_catalog.set_target(id)
	for row_id: int in _catalog_rows:
		_catalog_rows[row_id].button.set_pressed_no_signal(row_id == id)
	_next_label.text = "Próximo clique na sala põe: %s" % GameData.get_npc(id).get("name", "") if id > 0 else "Escolha um NPC para pôr."


func _on_catalog_saved(id: int) -> void:
	_next_npc = id
	_build_catalog_list()
	_list_key = ""
	show_npc(_selected)
	catalog_changed.emit()


func _on_catalog_removed(_id: int) -> void:
	_next_npc = 0
	_build_catalog_list()
	catalog_changed.emit()


# Peças pequenas.

static func _outline(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = &"OutlineButton"
	button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	return button


static func _secondary(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	return label


static func _wrapped(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override(&"font_color", color)
	return label
