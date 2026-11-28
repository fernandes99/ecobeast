class_name SoundAreaPanel
extends VBoxContainer

## As áreas de música da ilha: nome, cor e a lista que toca nelas (area-music/02).

signal edited(step: EditorHistory.Step, merge: bool)
signal delete_requested(key: int, area_name: String)

var selected_key := 0

var _draft: IslandDraft = null
var _list: ItemList
var _keys: Array[int] = []
var _selected_box: VBoxContainer
var _name_edit: LineEdit
var _color_button: Button
var _color_popup: PopupPanel
var _count_label: Label
var _tracks: TrackPicker


func _init() -> void:
	add_theme_constant_override(&"separation", 8)
	_list = ItemList.new()
	_list.custom_minimum_size.y = 96.0
	_list.auto_height = true
	_list.focus_mode = Control.FOCUS_NONE
	_list.item_selected.connect(func(index: int) -> void: select(_keys[index]))
	add_child(_list)
	var new_button := Button.new()
	new_button.text = "Nova área de música"
	new_button.focus_mode = Control.FOCUS_NONE
	new_button.pressed.connect(_new_area)
	add_child(new_button)

	_selected_box = VBoxContainer.new()
	_selected_box.add_theme_constant_override(&"separation", 6)
	add_child(_selected_box)
	_selected_box.add_child(HSeparator.new())
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override(&"separation", 6)
	_selected_box.add_child(name_row)
	_name_edit = LineEdit.new()
	_name_edit.max_length = 40
	_name_edit.placeholder_text = "Nome da área de música"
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
	_count_label = Label.new()
	_count_label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	_selected_box.add_child(_count_label)
	_tracks = TrackPicker.new()
	_tracks.changed.connect(_on_tracks_changed)
	_selected_box.add_child(_tracks)
	var delete := Button.new()
	delete.text = "Apagar área de música"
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
	if draft != null and not draft.sound_areas.is_empty():
		selected_key = int(draft.sound_areas[0].get("key", 0))
	refresh()


func select(key: int) -> void:
	selected_key = key
	refresh()


func refresh() -> void:
	_list.clear()
	_keys.clear()
	if _draft == null:
		_selected_box.visible = false
		return
	if _draft.sound_area_by_key(selected_key).is_empty():
		selected_key = 0
	var counts := _draft.sound_area_tile_counts()
	for area: Variant in _draft.sound_areas:
		var key := int((area as Dictionary).get("key", 0))
		var index := _list.add_item(_item_text(area, counts.get(key, 0)), ActionPanel.color_chip(_color_of(area)))
		_keys.append(key)
		if key == selected_key:
			_list.select(index)
	var area := _selected_area()
	_selected_box.visible = not area.is_empty()
	if area.is_empty():
		return
	if _name_edit.text != str(area.get("name", "")):
		_name_edit.text = str(area.get("name", ""))
	_paint_color_button(_color_of(area))
	var tracks: Array = area.get("tracks", [])
	_count_label.text = "%d hexágonos  ·  %d músicas%s" % [counts.get(selected_key, 0), tracks.size(), "  ·  falta escolher músicas" if tracks.is_empty() else ""]
	_count_label.add_theme_color_override(&"font_color", UiPalette.WARNING if tracks.is_empty() else UiPalette.TEXT_SECONDARY)
	_tracks.set_tracks(tracks)


func delete_area(key: int) -> void:
	if _draft == null or _draft.sound_area_by_key(key).is_empty():
		return
	var step := _step("Apagar área de música")
	for coord: Vector2i in _draft.tile_sounds.keys():
		if _draft.tile_sounds[coord] == key:
			step.before[coord] = _draft.snapshot(coord)
			_draft.tile_sounds.erase(coord)
			step.after[coord] = _draft.snapshot(coord)
	_draft.sound_areas.erase(_draft.sound_area_by_key(key))
	step.sound_areas_after = _draft.sound_areas.duplicate(true)
	select(0)
	edited.emit(step, false)


func _new_area() -> void:
	if _draft == null:
		return
	var step := _step("Nova área de música")
	var key := _draft.next_sound_area_key()
	var colors := UiPalette.MAP_AREA_COLORS
	var color: Color = colors[(key - 1) % colors.size()]
	_draft.sound_areas.append({"key": key, "name": "Música %d" % key, "color_hex": "#" + color.to_html(false), "tracks": []})
	step.sound_areas_after = _draft.sound_areas.duplicate(true)
	select(key)
	edited.emit(step, false)


func _on_name_changed(text: String) -> void:
	var area := _selected_area()
	if area.is_empty() or text.strip_edges().is_empty():
		return
	var step := _step("Nome da área de música %d" % selected_key)
	area["name"] = text.strip_edges()
	step.sound_areas_after = _draft.sound_areas.duplicate(true)
	_refresh_list_only()
	edited.emit(step, true)


func _on_color_changed(color: Color) -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var step := _step("Cor da área de música %d" % selected_key)
	area["color_hex"] = "#" + color.to_html(false)
	step.sound_areas_after = _draft.sound_areas.duplicate(true)
	refresh()
	edited.emit(step, true)


func _on_tracks_changed(tracks: Array[int]) -> void:
	var area := _selected_area()
	if area.is_empty():
		return
	var step := _step("Músicas da área de música %d" % selected_key)
	area["tracks"] = tracks.duplicate()
	step.sound_areas_after = _draft.sound_areas.duplicate(true)
	refresh()
	edited.emit(step, false)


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


func _refresh_list_only() -> void:
	var counts := _draft.sound_area_tile_counts()
	for index: int in _keys.size():
		_list.set_item_text(index, _item_text(_draft.sound_area_by_key(_keys[index]), counts.get(_keys[index], 0)))


func _item_text(area: Dictionary, count: int) -> String:
	var empty := (area.get("tracks", []) as Array).is_empty()
	return "%s  ·  %d hex%s" % [str(area.get("name", "")), count, "  ·  sem músicas" if empty else ""]


func _color_of(area: Dictionary) -> Color:
	return Color.from_string(str(area.get("color_hex", "")), UiPalette.TEXT)


func _selected_area() -> Dictionary:
	return _draft.sound_area_by_key(selected_key) if _draft != null else {}


func _step(label: String) -> EditorHistory.Step:
	var step := EditorHistory.Step.new()
	step.label = label
	step.sound_areas_before = _draft.sound_areas.duplicate(true)
	return step
