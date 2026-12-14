class_name BustPicker
extends Window

## A grade dos bustos dos NPCs (npc-busts/01): o parado de cada pasta, com "Sem busto"
## primeiro, e as 3 expressões do cartão sob o mouse embaixo. "" é sem busto.

signal picked(bust: String)

const WINDOW_SIZE := Vector2i(940, 860)
const COLUMNS := 5
const CELL := Vector2(170, 200)
const THUMB := 160.0
const PREVIEW := 320.0
const EXPRESSION_NAMES := {&"neutral": "Parado", &"doubt": "Dúvida", &"happy": "Empolgado"}

var _current := ""
var _preview_row: HBoxContainer
var _preview_note: Label


func setup(current: String, heading: String) -> void:
	_current = current
	title = heading
	size = WINDOW_SIZE
	exclusive = true
	_build()
	close_requested.connect(queue_free)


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
	grid.add_child(_cell(""))
	var busts := NpcBust.all()
	for bust: String in busts:
		grid.add_child(_cell(bust))

	column.add_child(HSeparator.new())
	_preview_note = Label.new()
	_preview_note.add_theme_color_override(&"font_color", UiPalette.TEXT_SECONDARY)
	_preview_note.text = "Passe o mouse num busto para ver as 3 expressões." if not busts.is_empty() \
			else "Nenhum busto ainda: cada busto é uma pasta em %s." % NpcBust.ROOT
	_preview_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_preview_note)
	_preview_row = HBoxContainer.new()
	_preview_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_preview_row.add_theme_constant_override(&"separation", 24)
	_preview_row.custom_minimum_size.y = PREVIEW + 28.0
	column.add_child(_preview_row)


func _cell(bust: String) -> Button:
	var button := Button.new()
	button.toggle_mode = true
	button.button_pressed = bust == _current
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = CELL
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	VenueWindow._style_toggle(button, UiPalette.BACKGROUND_DEEP, 6.0)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override(&"separation", 4)
	button.add_child(box)
	if bust.is_empty():
		var none := Label.new()
		none.text = "—"
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		none.custom_minimum_size.y = THUMB
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		box.add_child(none)
	else:
		var thumb := PixelArtRect.new()
		thumb.side = THUMB
		thumb.custom_minimum_size = Vector2(THUMB, THUMB)
		thumb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		thumb.texture = NpcBust.texture(bust, &"neutral")
		box.add_child(thumb)
	var label := Label.new()
	label.text = bust if not bust.is_empty() else "Sem busto"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	label.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	button.mouse_entered.connect(_show_expressions.bind(bust))
	button.pressed.connect(func() -> void:
		picked.emit(bust)
		queue_free())
	return button


func _show_expressions(bust: String) -> void:
	for child: Node in _preview_row.get_children():
		child.queue_free()
	if bust.is_empty():
		return
	_preview_note.text = bust
	for expression: StringName in NpcBust.EXPRESSIONS:
		var box := VBoxContainer.new()
		box.add_theme_constant_override(&"separation", 4)
		_preview_row.add_child(box)
		var art := PixelArtRect.new()
		art.side = PREVIEW
		art.custom_minimum_size = Vector2(PREVIEW, PREVIEW)
		var path := "%s%s/%s.png" % [NpcBust.ROOT, bust, expression]
		art.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
		box.add_child(art)
		var label := Label.new()
		label.text = EXPRESSION_NAMES[expression] if art.texture != null else "%s (falta)" % EXPRESSION_NAMES[expression]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override(&"font_size", QuestEditorStyle.SMALL_FONT)
		box.add_child(label)
