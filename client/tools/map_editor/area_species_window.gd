class_name AreaSpeciesWindow
extends Window
## O catálogo para pôr Ecobeasts numa área (editor-ui/04 RF-06 a RF-11): filtros, a grade
## de rostos, o detalhe de quem está sob o mouse e o rodapé com o Peso e o Nível de quem entra.

signal added(species_ids: Array[int], weight: int, min_level: int, max_level: int)

const WINDOW_SIZE := Vector2i(1180, 760)
const FILTERS_WIDTH := 240.0
const DETAIL_WIDTH := 290.0
const CELL := Vector2(108, 118)
const CELL_FACE := 60
const CELL_ELEMENT := 16
const ELEMENT_BUTTON := 38.0
const FRONT_SIZE := 170.0
const STAT_SCALE := 150.0
const EVO_FACE := 40
const FOOT_FACE := 28
const FOOT_FACES := 8
const NUMBER_WIDTH := 52.0
const SORTS: Array[String] = ["Número", "Nome", "Raridade", "Força base"]
const STAGES: Array[String] = ["1ª forma", "2ª forma", "3ª forma"]

static var last_weight := AreaPanel.DEFAULT_WEIGHT
static var last_min_level := AreaPanel.DEFAULT_MIN_LEVEL
static var last_max_level := AreaPanel.DEFAULT_MAX_LEVEL

var _taken: Array[int] = []
var _phases: Dictionary[int, Array] = {}
var _selected: Array[int] = []
var _focus := 0
var _elements: Dictionary[int, bool] = {}
var _rarities: Dictionary[int, bool] = {}
var _roles: Dictionary[int, bool] = {}
var _day_phases: Dictionary[int, bool] = {}
var _stages: Dictionary[int, bool] = {}
var _filter_buttons: Array[Button] = []
var _search: LineEdit
var _hide_taken: CheckBox
var _sort: OptionButton
var _count: Label
var _grid: HFlowContainer
var _empty: Label
var _cells: Dictionary[int, Button] = {}
var _detail: VBoxContainer
var _foot_faces: HBoxContainer
var _weight: EditorNumberField
var _min_level: EditorNumberField
var _max_level: EditorNumberField
var _add: Button


func setup(area_name: String, taken: Array[int]) -> void:
	_taken = taken
	_phases = AreaSpeciesFacts.phases_by_species()
	title = "Adicionar Ecobeasts · %s" % area_name
	size = WINDOW_SIZE
	transient = true
	exclusive = true
	_build()
	close_requested.connect(queue_free)
	_search.call_deferred(&"grab_focus")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		set_input_as_handled()
		queue_free()


func _build() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.BACKGROUND, UiPalette.BACKGROUND, 0.0))
	add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 0)
	panel.add_child(column)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 0)
	column.add_child(body)
	body.add_child(_build_filters())
	body.add_child(VSeparator.new())
	body.add_child(_build_grid())
	body.add_child(VSeparator.new())
	body.add_child(_build_detail_column())
	column.add_child(HSeparator.new())
	column.add_child(_build_footer())
	_populate()
	_focus = _first_shown()
	_refresh_grid()


func _build_filters() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = FILTERS_WIDTH
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var margin := _margin(12)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	margin.add_child(column)

	_search = LineEdit.new()
	_search.placeholder_text = "Nome ou número"
	_search.clear_button_enabled = true
	_search.text_changed.connect(func(_text: String) -> void: _refresh_grid())
	_search.text_submitted.connect(func(_text: String) -> void: _mark_first())
	column.add_child(_search)

	var elements := GridContainer.new()
	elements.columns = 5
	elements.add_theme_constant_override(&"h_separation", 4)
	elements.add_theme_constant_override(&"v_separation", 4)
	for element: Element in GameData.get_elements():
		if not GameData.get_all_species().any(func(species: CreatureSpecies) -> bool: return species.element_ids.has(element.id)):
			continue
		var button := _toggle(_elements, element.id, "")
		button.icon = ElementIcon.texture_of(element.id)
		button.expand_icon = true
		button.texture_filter = ElementIcon.FILTER
		button.custom_minimum_size = Vector2(ELEMENT_BUTTON, ELEMENT_BUTTON)
		button.tooltip_text = element.name
		elements.add_child(button)
	column.add_child(_group("Elemento", elements))

	var rarities := _flow()
	for row: Dictionary in GameData.get_rows("rarities"):
		rarities.add_child(_toggle(_rarities, int(row.get("id", 0)), str(row.get("name", ""))))
	column.add_child(_group("Raridade", rarities))
	var roles := _flow()
	for row: Dictionary in GameData.get_rows("roles"):
		roles.add_child(_toggle(_roles, int(row.get("id", 0)), str(row.get("name", ""))))
	column.add_child(_group("Papel na luta", roles))
	var phases := _flow()
	for phase: DayPhase in GameData.get_day_phases():
		phases.add_child(_toggle(_day_phases, phase.id, phase.name))
	column.add_child(_group("Nasce na parte do dia", phases))
	var stages := _flow()
	for index: int in STAGES.size():
		stages.add_child(_toggle(_stages, index + 1, STAGES[index]))
	column.add_child(_group("Forma", stages))

	_hide_taken = CheckBox.new()
	_hide_taken.text = "Esconder os que já estão na área"
	_hide_taken.focus_mode = Control.FOCUS_NONE
	_hide_taken.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hide_taken.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	_hide_taken.toggled.connect(func(_on: bool) -> void: _refresh_grid())
	column.add_child(_hide_taken)
	var clear := Button.new()
	clear.text = "Limpar filtros"
	clear.theme_type_variation = &"OutlineButton"
	clear.focus_mode = Control.FOCUS_NONE
	clear.pressed.connect(_clear_filters)
	column.add_child(clear)
	return scroll


func _build_grid() -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override(&"separation", 0)
	var head_margin := _margin(10)
	column.add_child(head_margin)
	var head := HBoxContainer.new()
	head_margin.add_child(head)
	_count = AreaSpeciesCard.small_label("")
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_count)
	head.add_child(AreaSpeciesCard.small_label("Ordem  "))
	_sort = OptionButton.new()
	_sort.focus_mode = Control.FOCUS_NONE
	for label: String in SORTS:
		_sort.add_item(label)
	_sort.item_selected.connect(func(_index: int) -> void:
		_populate()
		_refresh_grid())
	head.add_child(_sort)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var margin := _margin(10)
	margin.add_theme_constant_override(&"margin_top", 0)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margin)
	var inner := VBoxContainer.new()
	margin.add_child(inner)
	_grid = HFlowContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override(&"h_separation", 6)
	_grid.add_theme_constant_override(&"v_separation", 6)
	inner.add_child(_grid)
	_empty = Label.new()
	_empty.text = "Nenhum Ecobeast com esses filtros."
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	_empty.visible = false
	inner.add_child(_empty)
	return column


func _build_detail_column() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = DETAIL_WIDTH
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var margin := _margin(12)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(margin)
	_detail = VBoxContainer.new()
	_detail.add_theme_constant_override(&"separation", 10)
	margin.add_child(_detail)
	return scroll


func _build_footer() -> Control:
	var margin := _margin(10)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	margin.add_child(row)
	_foot_faces = HBoxContainer.new()
	_foot_faces.add_theme_constant_override(&"separation", 2)
	_foot_faces.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_foot_faces)
	row.add_child(AreaSpeciesCard.small_label("Entram com"))
	row.add_child(_caption("Peso"))
	_weight = _number(1, AreaPanel.MAX_WEIGHT, last_weight)
	row.add_child(_weight)
	row.add_child(_caption("Nível"))
	_min_level = _number(1, AreaPanel.MAX_LEVEL, last_min_level)
	row.add_child(_min_level)
	row.add_child(_caption("a"))
	_max_level = _number(1, AreaPanel.MAX_LEVEL, last_max_level)
	row.add_child(_max_level)
	var cancel := Button.new()
	cancel.text = "Cancelar"
	cancel.theme_type_variation = &"OutlineButton"
	cancel.focus_mode = Control.FOCUS_NONE
	cancel.pressed.connect(queue_free)
	row.add_child(cancel)
	_add = Button.new()
	_add.focus_mode = Control.FOCUS_NONE
	_add.custom_minimum_size.x = 150.0
	_add.pressed.connect(_add_selected)
	row.add_child(_add)
	return margin


func _populate() -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cells.clear()
	var all := GameData.get_all_species()
	match _sort.selected:
		1:
			all.sort_custom(func(a: CreatureSpecies, b: CreatureSpecies) -> bool: return a.name.naturalnocasecmp_to(b.name) < 0)
		2:
			all.sort_custom(func(a: CreatureSpecies, b: CreatureSpecies) -> bool: return a.id < b.id if a.rarity_id == b.rarity_id else a.rarity_id < b.rarity_id)
		3:
			all.sort_custom(func(a: CreatureSpecies, b: CreatureSpecies) -> bool: return a.base_stats.total() > b.base_stats.total())
		_:
			all.sort_custom(func(a: CreatureSpecies, b: CreatureSpecies) -> bool: return a.id < b.id)
	for species: CreatureSpecies in all:
		var cell := _cell(species)
		_grid.add_child(cell)
		cell.set_meta(&"species_id", species.id)
		_cells[species.id] = cell


func _cell(species: CreatureSpecies) -> Button:
	var taken := _taken.has(species.id)
	var button := Button.new()
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = CELL
	button.disabled = taken
	button.mouse_default_cursor_shape = Control.CURSOR_ARROW if taken else Control.CURSOR_POINTING_HAND
	button.tooltip_text = "%s · já está na área" % species.name if taken else species.name
	VenueWindow._style_toggle(button, UiPalette.BACKGROUND_DEEP, 4.0)
	if taken:
		button.modulate.a = 0.5
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override(&"separation", 2)
	button.add_child(box)
	var face := CreatureFace.new()
	face.face_size = CELL_FACE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.set_species(species.id)
	box.add_child(face)
	var name_label := Label.new()
	name_label.text = species.name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.clip_text = true
	name_label.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	box.add_child(name_label)
	var number := AreaSpeciesCard.small_label("na área" if taken else AreaSpeciesFacts.number(species.id))
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if taken:
		number.add_theme_color_override(&"font_color", UiPalette.WARNING)
	box.add_child(number)
	var elements := VBoxContainer.new()
	elements.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elements.position = Vector2(5, 5)
	elements.add_theme_constant_override(&"separation", 2)
	button.add_child(elements)
	for element_id: int in species.element_ids:
		var icon := ElementIcon.new()
		icon.icon_size = CELL_ELEMENT
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.set_element(element_id)
		elements.add_child(icon)
	var dot := Panel.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.size = Vector2(9, 9)
	dot.position = Vector2(CELL.x - 15.0, 7.0)
	var style := StyleBoxFlat.new()
	style.bg_color = AreaSpeciesFacts.rarity_color(species)
	style.set_corner_radius_all(5)
	dot.add_theme_stylebox_override(&"panel", style)
	button.add_child(dot)
	button.toggled.connect(func(on: bool) -> void: _on_cell_toggled(species.id, on))
	button.mouse_entered.connect(func() -> void: _show_detail(species.id))
	button.mouse_exited.connect(func() -> void: _show_detail(_focus))
	button.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.double_click and click.button_index == MOUSE_BUTTON_LEFT and not taken:
			_selected = [species.id]
			_add_selected())
	return button


func _on_cell_toggled(species_id: int, on: bool) -> void:
	_focus = species_id
	if on and not _selected.has(species_id):
		_selected.append(species_id)
	elif not on:
		_selected.erase(species_id)
	_refresh_footer()
	_show_detail(species_id)


func _matches(species: CreatureSpecies, query: String) -> bool:
	if not query.is_empty() and not ObjectPanel.fold(species.name).contains(query) and not str(species.id).contains(query):
		return false
	if not _elements.is_empty() and not species.element_ids.any(func(id: int) -> bool: return _elements.has(id)):
		return false
	if not _rarities.is_empty() and not _rarities.has(species.rarity_id):
		return false
	var role := GameData.get_species_role(species.id)
	if not _roles.is_empty() and (role == null or not _roles.has(role.id)):
		return false
	if not _day_phases.is_empty() and not (_phases.get(species.id, []) as Array).any(func(id: int) -> bool: return _day_phases.has(id)):
		return false
	if not _stages.is_empty() and not _stages.has(AreaSpeciesFacts.stage(species)):
		return false
	return not (_hide_taken.button_pressed and _taken.has(species.id))


func _refresh_grid() -> void:
	var query := ObjectPanel.fold(_search.text)
	var shown := 0
	for species_id: int in _cells:
		var cell := _cells[species_id]
		cell.visible = _matches(GameData.get_species(species_id), query)
		cell.set_pressed_no_signal(_selected.has(species_id))
		shown += 1 if cell.visible else 0
	_empty.visible = shown == 0
	_count.text = "%d de %d Ecobeasts" % [shown, _cells.size()]
	_refresh_footer()
	_show_detail(_focus)


func _refresh_footer() -> void:
	for child: Node in _foot_faces.get_children():
		_foot_faces.remove_child(child)
		child.queue_free()
	if _selected.is_empty():
		_foot_faces.add_child(AreaSpeciesCard.small_label("Nenhum marcado. Clique para marcar; duplo clique adiciona na hora."))
	for index: int in mini(_selected.size(), FOOT_FACES):
		var face := CreatureFace.new()
		face.face_size = FOOT_FACE
		face.set_species(_selected[index])
		face.tooltip_text = GameData.get_species(_selected[index]).name
		_foot_faces.add_child(face)
	if _selected.size() > FOOT_FACES:
		_foot_faces.add_child(AreaSpeciesCard.small_label("+%d" % (_selected.size() - FOOT_FACES)))
	_add.disabled = _selected.is_empty()
	_add.text = "Adicionar %d" % _selected.size() if _selected.size() > 1 else "Adicionar"


func _show_detail(species_id: int) -> void:
	for child: Node in _detail.get_children():
		_detail.remove_child(child)
		child.queue_free()
	var species := GameData.get_species(species_id)
	if species == null:
		_detail.add_child(AreaSpeciesCard.small_label("Passe o mouse num Ecobeast para ver os dados dele."))
		return
	var hero := PanelContainer.new()
	hero.add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 6.0))
	_detail.add_child(hero)
	var front := TextureRect.new()
	front.texture = AreaSpeciesFacts.front(species_id)
	front.custom_minimum_size = Vector2(0.0, FRONT_SIZE)
	front.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	front.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	front.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hero.add_child(front)

	var title_row := HBoxContainer.new()
	_detail.add_child(title_row)
	var title_label := Label.new()
	title_label.text = species.name
	title_label.theme_type_variation = &"TitleLabel"
	title_row.add_child(title_label)
	var number := AreaSpeciesCard.small_label(AreaSpeciesFacts.number(species_id))
	number.size_flags_vertical = Control.SIZE_SHRINK_END
	title_row.add_child(number)

	var tags := HFlowContainer.new()
	tags.add_theme_constant_override(&"h_separation", 6)
	tags.add_theme_constant_override(&"v_separation", 4)
	_detail.add_child(tags)
	for element_id: int in species.element_ids:
		var element := GameData.get_element(element_id)
		var pill := HBoxContainer.new()
		pill.add_theme_constant_override(&"separation", 4)
		var icon := ElementIcon.new()
		icon.icon_size = 20
		icon.set_element(element_id)
		pill.add_child(icon)
		var element_name := Label.new()
		element_name.text = element.name
		pill.add_child(element_name)
		tags.add_child(pill)
	tags.add_child(AreaSpeciesCard.rarity_tag(species))
	if _taken.has(species_id):
		var taken := AreaSpeciesCard.small_label("Já está nesta área.")
		taken.add_theme_color_override(&"font_color", UiPalette.WARNING)
		_detail.add_child(taken)

	var facts := GridContainer.new()
	facts.columns = 2
	facts.add_theme_constant_override(&"h_separation", 10)
	facts.add_theme_constant_override(&"v_separation", 4)
	_detail.add_child(facts)
	var role := GameData.get_species_role(species_id)
	var sub_role := GameData.get_species_sub_role(species_id)
	var phase_names: Array[String] = []
	for phase: DayPhase in GameData.get_day_phases():
		if (_phases.get(species_id, []) as Array).has(phase.id):
			phase_names.append(phase.name)
	var herd := AreaSpeciesFacts.herd(species_id)
	var row := GameData.get_row("species", species_id)
	var hostile := bool(row.get("hostile", false))
	for pair: Array in [
		["Papel", "%s · %s" % [role.name if role != null else "?", sub_role.name if sub_role != null else "?"]],
		["Nasce", ", ".join(phase_names) if not phase_names.is_empty() else "em nenhuma hora"],
		["Grupo", "Sozinho" if herd.y == 1 else "%s juntos" % AreaSpeciesFacts.herd_text(species_id)],
		["Captura", str(species.capture_rate)],
		["Hostil", "Sim, vai atrás do Domador" if hostile else "Não"],
	]:
		facts.add_child(_caption(pair[0]))
		var value := Label.new()
		value.text = pair[1]
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		facts.add_child(value)

	var total_row := HBoxContainer.new()
	_detail.add_child(total_row)
	var total_caption := Label.new()
	total_caption.text = "Força base"
	total_caption.theme_type_variation = &"BoldLabel"
	total_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	total_row.add_child(total_caption)
	var total := Label.new()
	total.text = str(species.base_stats.total())
	total.theme_type_variation = &"BoldLabel"
	total_row.add_child(total)
	var stats := GridContainer.new()
	stats.columns = 3
	stats.add_theme_constant_override(&"h_separation", 8)
	stats.add_theme_constant_override(&"v_separation", 3)
	_detail.add_child(stats)
	for slug: String in StatBlock.SLUGS:
		var stat_row := GameData.get_row("stats", GameData.get_stat_id(slug))
		stats.add_child(AreaSpeciesCard.small_label(str(stat_row.get("short_name", slug))))
		var value := AreaSpeciesCard.small_label(str(species.base_stats.get_value(slug)))
		value.add_theme_color_override(&"font_color", UiPalette.TEXT)
		value.custom_minimum_size.x = 28.0
		stats.add_child(value)
		var bar := ChanceBar.new(6.0)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.set_parts([{"color": UiPalette.ACCENT, "share": minf(species.base_stats.get_value(slug) / STAT_SCALE * 100.0, 100.0)}])
		stats.add_child(bar)

	var line := GameData.get_evolution_line(species_id)
	if line.size() > 1:
		var evo_title := Label.new()
		evo_title.text = "Linha evolutiva"
		evo_title.theme_type_variation = &"BoldLabel"
		_detail.add_child(evo_title)
		var evo := HFlowContainer.new()
		evo.add_theme_constant_override(&"h_separation", 4)
		evo.add_theme_constant_override(&"v_separation", 4)
		_detail.add_child(evo)
		for step: Dictionary in line:
			var rule: EvolutionRule = step.get("rule")
			if rule != null:
				var arrow := AreaSpeciesCard.small_label(("Nv %d ›" % rule.min_level) if rule.min_level > 0 else "›")
				arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				evo.add_child(arrow)
			evo.add_child(_evo_face(int(step.get("species_id", 0)), species_id))


func _evo_face(species_id: int, current: int) -> Control:
	var button := Button.new()
	button.flat = species_id != current
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var species := GameData.get_species(species_id)
	button.tooltip_text = species.name if species != null else ""
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 0)
	button.add_child(column)
	var face := CreatureFace.new()
	face.face_size = EVO_FACE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.set_species(species_id)
	column.add_child(face)
	var label := AreaSpeciesCard.small_label(species.name if species != null else "?")
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	button.custom_minimum_size = Vector2(maxf(EVO_FACE + 12.0, label.get_minimum_size().x + 8.0), EVO_FACE + 22.0)
	button.pressed.connect(func() -> void:
		_focus = species_id
		call_deferred(&"_show_detail", species_id))
	return button


func _mark_first() -> void:
	var first := _first_shown()
	if first <= 0:
		return
	if not _selected.has(first):
		_selected.append(first)
	_focus = first
	_refresh_grid()


func _first_shown() -> int:
	for cell: Node in _grid.get_children():
		var species_id := int(cell.get_meta(&"species_id", 0))
		if (cell as Button).visible and not _taken.has(species_id):
			return species_id
	return 0


func _add_selected() -> void:
	if _selected.is_empty():
		return
	var weight := _weight.value()
	var low := _min_level.value()
	var high := _max_level.value()
	_weight.mark_invalid(is_nan(weight))
	_min_level.mark_invalid(is_nan(low))
	_max_level.mark_invalid(is_nan(high) or (not is_nan(low) and high < low))
	if is_nan(weight) or is_nan(low) or is_nan(high) or high < low:
		return
	last_weight = int(weight)
	last_min_level = int(low)
	last_max_level = int(high)
	added.emit(_selected.duplicate(), int(weight), int(low), int(high))
	queue_free()


func _clear_filters() -> void:
	for filter: Dictionary in [_elements, _rarities, _roles, _day_phases, _stages]:
		filter.clear()
	for button: Button in _filter_buttons:
		button.set_pressed_no_signal(false)
	_search.text = ""
	_hide_taken.set_pressed_no_signal(false)
	_refresh_grid()


func _toggle(filter: Dictionary, id: int, text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	VenueWindow._style_toggle(button, UiPalette.BACKGROUND_DEEP, 4.0)
	button.toggled.connect(func(on: bool) -> void:
		if on:
			filter[id] = true
		else:
			filter.erase(id)
		_refresh_grid())
	_filter_buttons.append(button)
	return button


func _group(caption: String, content: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	box.add_child(AreaSpeciesCard.small_label(caption))
	box.add_child(content)
	return box


func _flow() -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override(&"h_separation", 4)
	flow.add_theme_constant_override(&"v_separation", 4)
	return flow


func _margin(amount: int) -> MarginContainer:
	var margin := MarginContainer.new()
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, amount)
	return margin


func _caption(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	return label


func _number(minimum: int, maximum: int, value: int) -> EditorNumberField:
	var field := EditorNumberField.new(minimum, maximum, true, false)
	field.set_field_width(NUMBER_WIDTH)
	field.set_value(value)
	return field
