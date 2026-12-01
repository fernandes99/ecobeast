class_name SpeciesPicker
extends Window

## A escolha da espécie de um Ecobeast da equipe na janela Domador (arena-rooms/04): a grade
## dos rostos, com a busca pelo nome e o filtro por Elemento. Enter escolhe o primeiro.

signal picked(species_id: int)

const WINDOW_SIZE := Vector2i(720, 600)
const COLUMNS := 5
const FACE_SIZE := 64
const CELL := Vector2(124, 116)
const FILTER_ICON := 32

var _current := 0
var _element := 0
var _search: LineEdit
var _filters: Array[Button] = []
var _cells: Array[Dictionary] = []
var _empty: Label


func setup(current: int, heading: String) -> void:
	_current = current
	title = heading
	size = WINDOW_SIZE
	exclusive = true
	_build()
	close_requested.connect(queue_free)
	_search.call_deferred(&"grab_focus")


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

	_search = LineEdit.new()
	_search.placeholder_text = "Buscar pelo nome"
	_search.clear_button_enabled = true
	_search.text_changed.connect(func(_text: String) -> void: _filter())
	_search.text_submitted.connect(func(_text: String) -> void: _pick_first())
	column.add_child(_search)

	var filters := HFlowContainer.new()
	filters.add_theme_constant_override(&"h_separation", 4)
	filters.add_theme_constant_override(&"v_separation", 4)
	column.add_child(filters)
	var group := ButtonGroup.new()
	var all := _filter_button(group, 0)
	all.text = "Todos"
	all.set_pressed_no_signal(true)
	filters.add_child(all)
	for element in GameData.get_elements():
		if _species_of(element.id).is_empty():
			continue
		var button := _filter_button(group, element.id)
		button.icon = ElementIcon.texture_of(element.id, FILTER_ICON)
		button.tooltip_text = element.name
		button.texture_filter = ElementIcon.filter_for(FILTER_ICON)
		filters.add_child(button)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override(&"h_separation", 6)
	grid.add_theme_constant_override(&"v_separation", 6)
	scroll.add_child(grid)
	var species := GameData.get_all_species()
	species.sort_custom(func(a: CreatureSpecies, b: CreatureSpecies) -> bool: return a.id < b.id)
	for row in species:
		var cell := _cell(row)
		grid.add_child(cell)
		_cells.append({"button": cell, "species": row})

	_empty = Label.new()
	_empty.text = "Nenhum Ecobeast com esse nome."
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	_empty.visible = false
	column.add_child(_empty)


func _cell(species: CreatureSpecies) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = species.id == _current
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = CELL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = "%s · base %d" % [species.name, species.base_stats.total()]
	VenueWindow._style_toggle(button, UiPalette.BACKGROUND_DEEP, 6.0)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override(&"separation", 4)
	button.add_child(box)
	var face := CreatureFace.new()
	face.face_size = FACE_SIZE
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.set_species(species.id)
	box.add_child(face)
	var label := Label.new()
	label.text = species.name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	label.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	button.pressed.connect(func() -> void: _choose(species.id))
	return button


func _filter_button(group: ButtonGroup, element_id: int) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_group = group
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(44, 44)
	button.expand_icon = false
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	VenueWindow._style_toggle(button, UiPalette.BACKGROUND_DEEP, 4.0)
	button.toggled.connect(func(on: bool) -> void:
		if on:
			_element = element_id
			_filter())
	_filters.append(button)
	return button


func _filter() -> void:
	var query := _search.text.strip_edges()
	var shown := 0
	for cell: Dictionary in _cells:
		var species: CreatureSpecies = cell.species
		var visible_now := (query.is_empty() or species.name.findn(query) >= 0) \
				and (_element == 0 or species.element_ids.has(_element))
		(cell.button as Button).visible = visible_now
		shown += 1 if visible_now else 0
	_empty.visible = shown == 0


func _pick_first() -> void:
	for cell: Dictionary in _cells:
		if (cell.button as Button).visible:
			_choose((cell.species as CreatureSpecies).id)
			return


func _choose(species_id: int) -> void:
	picked.emit(species_id)
	queue_free()


static func _species_of(element_id: int) -> Array[CreatureSpecies]:
	var found: Array[CreatureSpecies] = []
	for species in GameData.get_all_species():
		if species.element_ids.has(element_id):
			found.append(species)
	return found
