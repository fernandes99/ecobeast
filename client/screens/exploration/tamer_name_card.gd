class_name TamerNameCard
extends Control
## O cartão "Como você se chama?" por cima da criação (.specs/tamer-appearance/06-blue-editor.md),
## no estilo do detalhe da Loja: o campo, a regra das letras, o erro do servidor, o Voltar e o
## Confirmar dourado, que só acende com o nome válido.

signal confirmed(tamer_name: String)

const DIM_ALPHA := 0.72
const WIDTH := 620.0
const RADIUS := 32.0
const STEP := 10.0
const PADDING := 30.0
const GAP := 18
const TITLE_FONT := 36
const FIELD_HEIGHT := 84.0
const FIELD_FONT := 32
const FIELD_RADIUS := 18
const HINT_FONT := 19
const ERROR_FONT := 21
const BUTTON_HEIGHT := 80.0
const BUTTON_FONT := 28
const BUTTON_RADIUS := 22.0
const TITLE_TEXT := "Como você se chama?"
const PLACEHOLDER := "Nome do Domador"
const HINT_TEXT := "De 2 a 16 letras ou números."
const BACK_TEXT := "Voltar"
const CONFIRM_TEXT := "Confirmar"
const SAVING_TEXT := "Salvando..."

var _field := LineEdit.new()
var _hint := Label.new()
var _error := Label.new()
var _back := Button.new()
var _confirm := Button.new()
var _busy := false


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	card.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, RADIUS, STEP).with_margins(PADDING, PADDING))
	center.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	card.add_child(column)
	var title := ProfileStyle.label(TITLE_TEXT, TITLE_FONT, Color.WHITE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	_field.placeholder_text = PLACEHOLDER
	_field.max_length = 16
	_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_field.custom_minimum_size.y = FIELD_HEIGHT
	_field.add_theme_font_override(&"font", ShopStyle.BLACK)
	_field.add_theme_font_size_override(&"font_size", FIELD_FONT)
	_field.add_theme_color_override(&"font_color", Color.WHITE)
	_field.add_theme_color_override(&"font_placeholder_color", UiPalette.HUD_DIM)
	_field.add_theme_color_override(&"caret_color", UiPalette.HUD_ICE)
	for state: StringName in [&"normal", &"focus", &"read_only"]:
		var style := StyleBoxFlat.new()
		style.bg_color = UiPalette.HUD_TRACK
		style.border_color = UiPalette.HUD_BLUE_BRIGHT if state == &"focus" else UiPalette.HUD_BLUE
		style.set_border_width_all(3)
		style.set_corner_radius_all(FIELD_RADIUS)
		style.content_margin_left = 20
		style.content_margin_right = 20
		style.anti_aliasing = true
		_field.add_theme_stylebox_override(state, style)
	_field.text_changed.connect(func(_text: String) -> void: _update())
	_field.text_submitted.connect(func(_text: String) -> void: _submit())
	column.add_child(_field)
	ShopStyle.text(_hint, HINT_FONT, UiPalette.HUD_DIM, true)
	_hint.text = HINT_TEXT
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_hint)
	ShopStyle.text(_error, ERROR_FONT, UiPalette.HUD_DOWN, true)
	_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error.hide()
	column.add_child(_error)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 14)
	column.add_child(row)
	_back.text = BACK_TEXT
	ShopStyle.bar_button(_back, BUTTON_RADIUS)
	_back.pressed.connect(close)
	_confirm.text = CONFIRM_TEXT
	ShopStyle.gold_button(_confirm, BUTTON_RADIUS)
	_confirm.pressed.connect(_submit)
	for button: Button in [_back, _confirm]:
		button.custom_minimum_size.y = BUTTON_HEIGHT
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.add_theme_font_override(&"font", ShopStyle.BLACK)
		button.add_theme_font_size_override(&"font_size", BUTTON_FONT)
		row.add_child(button)
	_back.size_flags_stretch_ratio = 0.7
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		_back.add_theme_color_override(state, Color.WHITE)
		_confirm.add_theme_color_override(state, UiPalette.HUD_BROWN)
	_confirm.add_theme_color_override(&"font_disabled_color", Color(UiPalette.HUD_BROWN, ShopStyle.DISABLED_ALPHA))
	hide()


func open() -> void:
	_error.hide()
	set_busy(false)
	show()
	_field.grab_focus.call_deferred()


func close() -> void:
	if not _busy:
		hide()


## O nome digitado, normalizado.
func tamer_name() -> String:
	return Player.normalize_name(_field.text)


func set_busy(busy: bool) -> void:
	_busy = busy
	_confirm.text = SAVING_TEXT if busy else CONFIRM_TEXT
	_field.editable = not busy
	_back.disabled = busy
	_update()


func show_error(text: String) -> void:
	_error.text = text
	_error.visible = not text.is_empty()


func _update() -> void:
	var typed := tamer_name()
	var valid := Player.is_valid_name(typed)
	_hint.add_theme_color_override(&"font_color", UiPalette.HUD_DOWN if not typed.is_empty() and not valid else UiPalette.HUD_DIM)
	_confirm.disabled = _busy or not valid


func _submit() -> void:
	if _busy or not Player.is_valid_name(tamer_name()):
		return
	_error.hide()
	confirmed.emit(tamer_name())
