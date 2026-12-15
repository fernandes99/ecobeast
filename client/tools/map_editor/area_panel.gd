class_name AreaPanel
extends VBoxContainer

signal edited(step: EditorHistory.Step, merge: bool)
signal delete_requested(key: int, area_name: String)
signal selection_changed(key: int)
## O foco mudou: a chave da área em foco, ou 0 sem foco.
signal focus_changed(key: int)

const DEFAULT_WEIGHT := 10
const DEFAULT_MIN_LEVEL := 2
const DEFAULT_MAX_LEVEL := 5
const MAX_LEVEL := 100
const MAX_WEIGHT := 1000
const NUMBER_WIDTH := 52.0
const ROW_HEIGHT := 50.0
const MIN_SPAWNS := 1
const MAX_SPAWNS := 200
const DEFAULT_SPAWNS := 10

var selected_key := 0
var focusing := false
var _focus_button: Button

var _draft: IslandDraft = null
var _list: VBoxContainer
var _selected_box: VBoxContainer
var _name_edit: LineEdit
var _color_button: Button
var _color_popup: PopupPanel
var _spawn_field: EditorNumberField
var _summary: AreaSummary
var _species_box: VBoxContainer
var _cards: Array[AreaSpeciesCard] = []
var _tracks: TrackPicker


func _init() -> void:
	add_theme_constant_override(&"separation", 8)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 4)
	add_child(_list)
	var new_button := Button.new()
	new_button.text = "Nova área"
	new_button.focus_mode = Control.FOCUS_NONE
	new_button.pressed.connect(_new_area)
	add_child(new_button)
	_focus_button = EditorTools.tool_button("Focar na escolhida  (F)", null)
	_focus_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_focus_button.icon = load(MapEditor.ICONS % "focus") as Texture2D
	_focus_button.add_theme_constant_override(&"icon_max_width", MapEditor.ICON_WIDTH)
	_focus_button.tooltip_text = "Escurece o mapa fora da área escolhida."
	_focus_button.toggled.connect(set_focus)
	add_child(_focus_button)

	_selected_box = VBoxContainer.new()
	_selected_box.add_theme_constant_override(&"separation", 6)
	add_child(_selected_box)
	_selected_box.add_child(HSeparator.new())
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override(&"separation", 6)
	_selected_box.add_child(name_row)
	_name_edit = LineEdit.new()
	_name_edit.max_length = 40
	_name_edit.placeholder_text = "Nome da área"
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_edit.text_changed.connect(_on_name_changed)
	name_row.add_child(_name_edit)
	_color_button = Button.new()
	_color_button.focus_mode = Control.FOCUS_NONE
	_color_button.tooltip_text = "Cor da área no editor"
	_color_button.custom_minimum_size = Vector2(44.0, 0.0)
	_color_button.pressed.connect(_open_colors)
	name_row.add_child(_color_button)
	_color_popup = PopupPanel.new()
	var colors := GridContainer.new()
	colors.columns = 4
	_color_popup.add_child(colors)
	for color: Color in UiPalette.MAP_AREA_COLORS:
		var choice := Button.new()
		choice.icon = ActionPanel.color_chip(color, Vector2i(28, 28))
		choice.focus_mode = Control.FOCUS_NONE
		choice.pressed.connect(func() -> void:
			_color_popup.hide()
			_on_color_changed(color))
		colors.add_child(choice)
	add_child(_color_popup)
	var spawn_row := HBoxContainer.new()
	spawn_row.add_theme_constant_override(&"separation", 6)
	_selected_box.add_child(spawn_row)
	var spawn_caption := Label.new()
	spawn_caption.text = "Ecobeasts nesta área"
	spawn_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spawn_row.add_child(spawn_caption)
	_spawn_field = EditorNumberField.new(MIN_SPAWNS, MAX_SPAWNS, true, false)
	_spawn_field.set_field_width(NUMBER_WIDTH)
	_spawn_field.tooltip_text = "Quantos Ecobeasts nascem nela a cada entrada na ilha, de %d a %d" % [MIN_SPAWNS, MAX_SPAWNS]
	_spawn_field.changed.connect(_on_spawn_count_changed)
	spawn_row.add_child(_spawn_field)
	_summary = AreaSummary.new()
	_selected_box.add_child(_summary)

	_species_box = VBoxContainer.new()
	_species_box.add_theme_constant_override(&"separation", 8)
	_selected_box.add_child(_species_box)

	var add_button := Button.new()
	add_button.text = "+  Adicionar Ecobeasts"
	add_button.focus_mode = Control.FOCUS_NONE
	add_button.tooltip_text = "Abre o catálogo, com filtros e os dados de cada Ecobeast"
	add_button.pressed.connect(_open_catalog)
	_selected_box.add_child(add_button)

	_selected_box.add_child(HSeparator.new())
	_tracks = TrackPicker.new()
	_tracks.changed.connect(_on_tracks_changed)
	_selected_box.add_child(_tracks)

	var delete := Button.new()
	delete.text = "Apagar área"
	delete.theme_type_variation = &"DangerButton"
	delete.focus_mode = Control.FOCUS_NONE
	delete.pressed.connect(func() -> void:
		var area := _selected_area()
		if not area.is_empty():
			delete_requested.emit(selected_key, str(area.get("name", ""))))
	_selected_box.add_child(delete)
	refresh()


func set_draft(draft: IslandDraft) -> void:
	_draft = draft
	selected_key = 0
	if draft != null and not draft.areas.is_empty():
		selected_key = int(draft.areas[0].get("key", 0))
	refresh()
	selection_changed.emit(selected_key)


func select(key: int) -> void:
	selected_key = key
	refresh()
	selection_changed.emit(selected_key)
	if focusing:
		focus_changed.emit(selected_key)


func set_focus(on: bool) -> void:
	focusing = on
	if _focus_button != null:
		_focus_button.set_pressed_no_signal(on)
	focus_changed.emit(selected_key if on else 0)


func toggle_focus() -> void:
	set_focus(not focusing)


func refresh() -> void:
	if _draft == null:
		_rebuild_list()
		_selected_box.visible = false
		return
	if _draft.area_by_key(selected_key).is_empty():
		selected_key = 0
	var area := _selected_area()
	_selected_box.visible = not area.is_empty()
	if area.is_empty():
		_rebuild_list()
		return
	if _name_edit.text != str(area.get("name", "")):
		_name_edit.text = str(area.get("name", ""))
	_paint_color_button(Color.from_string(str(area.get("color_hex", "")), UiPalette.TEXT))
	var spawn_count := int(area.get("spawn_count", DEFAULT_SPAWNS))
	if is_nan(_spawn_field.value()) or int(_spawn_field.value()) != spawn_count:
		_spawn_field.set_value(spawn_count)
	_spawn_field.mark_invalid(false)
	_rebuild_species(area.get("species", []))
	_tracks.set_tracks(area.get("tracks", []))


func delete_area(key: int) -> void:
	if _draft == null or _draft.area_by_key(key).is_empty():
		return
	var step := _step("Apagar área")
	for coord: Vector2i in _draft.tile_areas.keys():
		if _draft.tile_areas[coord] == key:
			step.before[coord] = _draft.snapshot(coord)
			_draft.tile_areas.erase(coord)
			step.after[coord] = _draft.snapshot(coord)
	_draft.areas.erase(_draft.area_by_key(key))
	step.areas_after = _draft.areas.duplicate(true)
	select(0)
	edited.emit(step, false)


func _new_area() -> void:
	if _draft == null:
		return
	var step := _step("Nova área")
	var key := _draft.next_area_key()
	var colors := UiPalette.MAP_AREA_COLORS
	var color: Color = colors[(key - 1) % colors.size()]
	_draft.areas.append({"key": key, "name": "Área %d" % key, "color_hex": "#" + color.to_html(false), "spawn_count": DEFAULT_SPAWNS, "species": []})
	step.areas_after = _draft.areas.duplicate(true)
	select(key)
	edited.emit(step, false)


func _on_name_changed(text: String) -> void:
	var area := _selected_area()
	if area.is_empty() or text.strip_edges().is_empty():
		return
	var step := _step("Nome da área %d" % selected_key)
	area["name"] = text.strip_edges()
	step.areas_after = _draft.areas.duplicate(true)
	_rebuild_list()
	edited.emit(step, true)


func _on_color_changed(color: Color) -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var step := _step("Cor da área %d" % selected_key)
	area["color_hex"] = "#" + color.to_html(false)
	step.areas_after = _draft.areas.duplicate(true)
	_rebuild_list()
	edited.emit(step, true)


func _paint_color_button(color: Color) -> void:
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(8)
		style.border_color = UiPalette.TEXT if state == &"hover" else UiPalette.BORDER
		style.set_border_width_all(2)
		_color_button.add_theme_stylebox_override(state, style)


func _open_colors() -> void:
	var at := _color_button.get_screen_position() + Vector2(0.0, _color_button.size.y + 4.0)
	_color_popup.popup(Rect2i(Vector2i(at), Vector2i.ZERO))


func _open_catalog() -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var taken: Array[int] = []
	for entry: Variant in area.get("species", []):
		taken.append(int(entry.get("species_id", 0)))
	var window := AreaSpeciesWindow.new()
	window.setup(str(area.get("name", "")), taken)
	window.added.connect(_add_species)
	add_child(window)
	window.popup_centered_clamped(AreaSpeciesWindow.WINDOW_SIZE, 0.95)


func _add_species(species_ids: Array[int], weight: int, min_level: int, max_level: int) -> void:
	var area := _selected_area()
	if area.is_empty() or species_ids.is_empty():
		return
	var step := _step("Adicionar Ecobeasts" if species_ids.size() > 1 else "Adicionar Ecobeast")
	for species_id: int in species_ids:
		(area["species"] as Array).append({
			"species_id": species_id,
			"weight": weight,
			"min_level": min_level,
			"max_level": max_level,
		})
	step.areas_after = _draft.areas.duplicate(true)
	refresh()
	edited.emit(step, false)


func _remove_species(species_id: int) -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var step := _step("Tirar espécie")
	var species: Array = area["species"]
	for index: int in range(species.size() - 1, -1, -1):
		if int(species[index].get("species_id", 0)) == species_id:
			species.remove_at(index)
	step.areas_after = _draft.areas.duplicate(true)
	refresh()
	edited.emit(step, false)


func _on_tracks_changed(tracks: Array[int]) -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var step := _step("Músicas da área %d" % selected_key)
	area["tracks"] = tracks.duplicate()
	step.areas_after = _draft.areas.duplicate(true)
	edited.emit(step, false)


func _on_spawn_count_changed() -> void:
	var value := _spawn_field.value()
	_spawn_field.mark_invalid(is_nan(value))
	var area := _selected_area()
	if is_nan(value) or area.is_empty() or int(area.get("spawn_count", DEFAULT_SPAWNS)) == int(value):
		return
	var step := _step("Ecobeasts da área %d" % selected_key)
	area["spawn_count"] = int(value)
	step.areas_after = _draft.areas.duplicate(true)
	edited.emit(step, true)


func _on_species_number(field: EditorNumberField, species_id: int, key: String) -> void:
	var value := field.value()
	field.mark_invalid(is_nan(value))
	var area := _selected_area()
	if is_nan(value) or area.is_empty():
		return
	for entry: Variant in area.get("species", []):
		if int(entry.get("species_id", 0)) != species_id or int(entry.get(key, 0)) == int(value):
			continue
		var step := _step("Espécie %d: %s" % [species_id, key])
		entry[key] = int(value)
		step.areas_after = _draft.areas.duplicate(true)
		_update_numbers()
		edited.emit(step, true)


## Atualiza as chances e o resumo sem refazer os cartões, para o cursor ficar no campo.
func _update_numbers() -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var chances := AreaSpeciesFacts.chances(area.get("species", []))
	for index: int in mini(_cards.size(), chances.size()):
		_cards[index].set_chance(chances[index])
	_summary.show_area(area, int(_draft.area_tile_counts().get(selected_key, 0)))
	_rebuild_list()


func _rebuild_species(species: Array) -> void:
	for child: Node in _species_box.get_children():
		_species_box.remove_child(child)
		child.queue_free()
	_cards.clear()
	for entry: Variant in species:
		var species_id := int(entry.get("species_id", 0))
		var card := AreaSpeciesCard.new()
		card.setup(entry, MAX_WEIGHT, MAX_LEVEL)
		card.number_changed.connect(func(field: EditorNumberField, key: String) -> void: _on_species_number(field, species_id, key))
		card.remove_requested.connect(_remove_species.bind(species_id))
		_species_box.add_child(card)
		_cards.append(card)
	_update_numbers()


func _rebuild_list() -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if _draft == null:
		return
	var counts := _draft.area_tile_counts()
	for area: Variant in _draft.areas:
		_list.add_child(_area_row(area, int(counts.get(int(area.get("key", 0)), 0))))


func _area_row(area: Dictionary, hex_count: int) -> Button:
	var key := int(area.get("key", 0))
	var entries: Array = area.get("species", [])
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = key == selected_key
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size.y = ROW_HEIGHT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	VenueWindow._style_toggle(button, UiPalette.BACKGROUND_DEEP, 6.0)
	button.pressed.connect(func() -> void: select.call_deferred(key))
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		margin.add_theme_constant_override(side, 8)
	button.add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 4)
	margin.add_child(column)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override(&"separation", 8)
	column.add_child(top)
	var chip := TextureRect.new()
	chip.texture = ActionPanel.color_chip(Color.from_string(str(area.get("color_hex", "")), UiPalette.TEXT))
	chip.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(chip)
	var name_label := Label.new()
	name_label.text = str(area.get("name", ""))
	name_label.clip_text = true
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_label)
	var meta := AreaSpeciesCard.small_label("%d hex  ·  %s" % [hex_count, "sem espécies" if entries.is_empty() else "%d espécies" % entries.size()])
	if entries.is_empty() or hex_count == 0:
		meta.add_theme_color_override(&"font_color", UiPalette.WARNING)
	top.add_child(meta)
	var bar := ChanceBar.new(5.0)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chances := AreaSpeciesFacts.chances(entries)
	var parts: Array[Dictionary] = []
	for index: int in entries.size():
		parts.append({"color": AreaSpeciesFacts.element_color(int(entries[index].get("species_id", 0))), "share": chances[index]})
	bar.set_parts(parts)
	column.add_child(bar)
	return button


func _selected_area() -> Dictionary:
	return _draft.area_by_key(selected_key) if _draft != null else {}


func _step(label: String) -> EditorHistory.Step:
	var step := EditorHistory.Step.new()
	step.label = label
	step.areas_before = _draft.areas.duplicate(true)
	return step
