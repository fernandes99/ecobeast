class_name TamerSlotCard
extends PanelContainer

## Um Ecobeast da equipe na janela Domador (arena-rooms/04): o rosto, que troca a espécie,
## o nome, os Elementos, o nível e a ordem.

signal species_requested
signal level_changed(level: int)
signal moved(offset: int)
signal removed

const FACE_SIZE := 72
const ELEMENT_ICON := 32
const MAX_LEVEL := 100

var species_id := 0
var level := 1

var _face: CreatureFace
var _face_button: Button
var _number: Label
var _name: Label
var _field_chip: Label
var _elements: HBoxContainer
var _level_edit: LineEdit
var _buttons: Array[Button] = []
var _minus: Button
var _plus: Button
var _left: Button
var _right: Button
var _editable := true


func _init() -> void:
	size_flags_horizontal = SIZE_EXPAND_FILL
	add_theme_stylebox_override(&"panel", QuestEditorStyle.box_style(UiPalette.SURFACE, UiPalette.BORDER, 10.0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	add_child(row)

	_face_button = Button.new()
	_face_button.focus_mode = Control.FOCUS_NONE
	_face_button.custom_minimum_size = Vector2(FACE_SIZE + 8, FACE_SIZE + 8)
	_face_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_face_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_face_button.tooltip_text = "Trocar a espécie"
	var idle := StyleBoxEmpty.new()
	var hover := QuestEditorStyle.box_style(UiPalette.SURFACE_RAISED, UiPalette.ACCENT, 0.0)
	hover.set_corner_radius_all(FACE_SIZE)
	for state: StringName in [&"normal", &"focus", &"disabled"]:
		_face_button.add_theme_stylebox_override(state, idle)
	for state: StringName in [&"hover", &"pressed", &"hover_pressed"]:
		_face_button.add_theme_stylebox_override(state, hover)
	_face_button.pressed.connect(func() -> void: species_requested.emit())
	row.add_child(_face_button)
	_face = CreatureFace.new()
	_face.face_size = FACE_SIZE
	_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_face.offset_left = 4
	_face.offset_top = 4
	_face.offset_right = -4
	_face.offset_bottom = -4
	_face_button.add_child(_face)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 4)
	row.add_child(column)

	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 6)
	column.add_child(top)
	_number = Label.new()
	_number.add_theme_color_override(&"font_color", UiPalette.TEXT_MUTED)
	top.add_child(_number)
	_name = Label.new()
	_name.theme_type_variation = &"BoldLabel"
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.clip_text = true
	top.add_child(_name)
	_field_chip = chip("Em campo", UiPalette.ACCENT)
	_field_chip.tooltip_text = "Começa a luta em campo"
	_field_chip.mouse_filter = Control.MOUSE_FILTER_PASS
	top.add_child(_field_chip)
	var remove := QuestEditorStyle.mini("×", func() -> void: removed.emit(), true)
	remove.tooltip_text = "Tirar da equipe"
	top.add_child(remove)
	_buttons.append(remove)

	_elements = HBoxContainer.new()
	_elements.add_theme_constant_override(&"separation", 4)
	column.add_child(_elements)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override(&"separation", 4)
	column.add_child(bottom)
	var level_label := Label.new()
	level_label.text = "Nv."
	level_label.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	bottom.add_child(level_label)
	_minus = _step_button("−", -1)
	bottom.add_child(_minus)
	_level_edit = LineEdit.new()
	_level_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_edit.custom_minimum_size = Vector2(52, 30)
	_level_edit.max_length = 3
	_level_edit.add_theme_constant_override(&"minimum_character_width", 2)
	var field := QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 2.0)
	var focused := QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.ACCENT, 2.0)
	_level_edit.add_theme_stylebox_override(&"normal", field)
	_level_edit.add_theme_stylebox_override(&"read_only", field)
	_level_edit.add_theme_stylebox_override(&"focus", focused)
	_level_edit.select_all_on_focus = true
	_level_edit.text_submitted.connect(func(_text: String) -> void: _commit_level())
	_level_edit.focus_exited.connect(_commit_level)
	bottom.add_child(_level_edit)
	_plus = _step_button("+", 1)
	bottom.add_child(_plus)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(spacer)
	_left = _boxed("←")
	_left.pressed.connect(func() -> void: moved.emit(-1))
	_left.tooltip_text = "Antes na ordem"
	bottom.add_child(_left)
	_right = _boxed("→")
	_right.pressed.connect(func() -> void: moved.emit(1))
	_right.tooltip_text = "Depois na ordem"
	bottom.add_child(_right)
	_buttons.append_array([_minus, _plus, _left, _right])


func set_creature(species: int, value: int) -> void:
	species_id = species
	_face.set_species(species)
	var row := GameData.get_species(species)
	_name.text = row.name if row != null else "Espécie %d (fora do catálogo)" % species
	for child in _elements.get_children():
		child.queue_free()
	if row != null:
		var names: PackedStringArray = []
		for element_id: int in row.element_ids:
			var icon := ElementIcon.new()
			icon.icon_size = ELEMENT_ICON
			icon.set_element(element_id)
			_elements.add_child(icon)
			names.append(GameData.get_element(element_id).name)
		var text := Label.new()
		text.text = " / ".join(names)
		text.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
		text.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_elements.add_child(text)
		var base := Label.new()
		base.text = "base %d" % row.base_stats.total()
		base.tooltip_text = "A soma dos atributos base da espécie"
		base.mouse_filter = Control.MOUSE_FILTER_PASS
		base.add_theme_color_override(&"font_color", UiPalette.TEXT_MUTED)
		base.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
		_elements.add_child(base)
	set_level(value)


func set_level(value: int) -> void:
	level = clampi(value, 1, MAX_LEVEL)
	_level_edit.text = str(level)
	_sync()


## A posição na ordem, quantos há e se começa em campo.
func set_place(index: int, count: int, on_field: bool) -> void:
	_number.text = "%d" % (index + 1)
	_field_chip.visible = on_field
	_left.set_meta(&"edge", index == 0)
	_right.set_meta(&"edge", index == count - 1)
	_sync()


func set_editable(on: bool) -> void:
	_editable = on
	_sync()


func _sync() -> void:
	_face_button.disabled = not _editable
	_level_edit.editable = _editable
	for button in _buttons:
		button.disabled = not _editable or bool(button.get_meta(&"edge", false))
	_minus.disabled = not _editable or level <= 1
	_plus.disabled = not _editable or level >= MAX_LEVEL


func _commit_level() -> void:
	var typed := _level_edit.text.strip_edges()
	var value := int(typed) if typed.is_valid_int() else level
	if clampi(value, 1, MAX_LEVEL) == level:
		_level_edit.text = str(level)
		return
	set_level(value)
	level_changed.emit(level)


func _step_button(text: String, step: int) -> Button:
	var button := _boxed(text)
	button.tooltip_text = "Segure Shift para 5 níveis"
	button.pressed.connect(func() -> void:
		var amount := step * (5 if Input.is_key_pressed(KEY_SHIFT) else 1)
		set_level(level + amount)
		level_changed.emit(level))
	return button


static func _boxed(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(30, 30)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_stylebox_override(&"normal", QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 2.0))
	button.add_theme_stylebox_override(&"hover", QuestEditorStyle.box_style(UiPalette.SURFACE_RAISED, UiPalette.TEXT_SECONDARY, 2.0))
	button.add_theme_stylebox_override(&"pressed", QuestEditorStyle.box_style(UiPalette.SURFACE_RAISED, UiPalette.ACCENT, 2.0))
	var faded := QuestEditorStyle.box_style(UiPalette.BACKGROUND_DEEP, UiPalette.BORDER, 2.0)
	faded.bg_color.a = 0.4
	button.add_theme_stylebox_override(&"disabled", faded)
	button.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	return button


static func chip(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	label.add_theme_color_override(&"font_color", UiPalette.BACKGROUND_DEEP)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(4)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	label.add_theme_stylebox_override(&"normal", style)
	return label
