class_name TamerCreatorPanel
extends Control

## A criação do Domador por cima da ilha (.specs/tamer-appearance/06-blue-editor.md): a folha
## azul que sobe de baixo com o título, o `TamerEditor` e o Pronto dourado, e o Domador do mapa
## vestindo cada mudança. Sem nome, o Pronto abre o `TamerNameCard`; o nome é gravado antes da
## aparência.

signal appearance_changed(appearance: TamerAppearance)
signal done

## Do meio para baixo da tela.
const TOP_RATIO := 0.44
const RADIUS := 34.0
## A folha passa da borda de baixo, para os cantos redondos de lá não aparecerem.
const OVERHANG := 400.0
const SIDE := 26
const TOP := 14
const BOTTOM := 14
const GAP := 14
const HANDLE := Vector2(76.0, 8.0)
const TITLE_FONT := 34
const MESSAGE_FONT := 21
const BUTTON_HEIGHT := 84.0
const BUTTON_RADIUS := 24.0
const BUTTON_FONT := 32
const READY_TEXT := "Pronto"
const SAVING_TEXT := "Salvando..."

var _title := Label.new()
var _editor := TamerEditor.new()
var _message := Label.new()
var _ready_button := Button.new()
var _name_card := TamerNameCard.new()
var _saving := false


func _init() -> void:
	anchor_left = 0.0
	anchor_right = 1.0
	anchor_top = TOP_RATIO
	anchor_bottom = 1.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sheet := Panel.new()
	sheet.mouse_filter = MOUSE_FILTER_IGNORE
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY, UiPalette.HUD_NAVY]
	sheet.add_theme_stylebox_override(&"panel", ShopStyle.card_box(UiPalette.HUD_BLUE, body, RADIUS, 0.0))
	sheet.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	sheet.offset_bottom = OVERHANG
	add_child(sheet)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.add_theme_constant_override(&"margin_left", SIDE)
	margin.add_theme_constant_override(&"margin_right", SIDE)
	margin.add_theme_constant_override(&"margin_top", TOP)
	margin.add_theme_constant_override(&"margin_bottom", BOTTOM)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	margin.add_child(column)
	var handle := Panel.new()
	handle.custom_minimum_size = HANDLE
	handle.size_flags_horizontal = SIZE_SHRINK_CENTER
	handle.mouse_filter = MOUSE_FILTER_IGNORE
	var grip := StyleBoxFlat.new()
	grip.bg_color = UiPalette.HUD_BLUE
	grip.set_corner_radius_all(roundi(HANDLE.y / 2.0))
	grip.anti_aliasing = true
	handle.add_theme_stylebox_override(&"panel", grip)
	column.add_child(handle)
	ShopStyle.text(_title, TITLE_FONT, Color.WHITE)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.visible = false
	column.add_child(_title)
	_editor.size_flags_vertical = SIZE_EXPAND_FILL
	_editor.changed.connect(func(appearance: TamerAppearance) -> void: appearance_changed.emit(appearance))
	column.add_child(_editor)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_DOWN, true)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.visible = false
	column.add_child(_message)
	_ready_button.text = READY_TEXT
	_ready_button.custom_minimum_size.y = BUTTON_HEIGHT
	ShopStyle.gold_button(_ready_button, BUTTON_RADIUS)
	_ready_button.add_theme_font_override(&"font", ShopStyle.BLACK)
	_ready_button.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color"]:
		_ready_button.add_theme_color_override(state, UiPalette.HUD_BROWN)
	_ready_button.add_theme_color_override(&"font_disabled_color", Color(UiPalette.HUD_BROWN, ShopStyle.DISABLED_ALPHA))
	_ready_button.pressed.connect(_on_ready_pressed)
	column.add_child(_ready_button)
	_name_card.top_level = true
	_name_card.confirmed.connect(_on_name_confirmed)
	add_child(_name_card)


func _ready() -> void:
	var player := Session.player
	_editor.open(player.appearance if player != null else TamerAppearance.standard())


## O título no alto do painel; vazio, fica escondido (hub-start/07).
func set_title(text: String) -> void:
	_title.text = text
	_title.visible = not text.is_empty()


func randomize_look() -> void:
	_editor.randomize_look()


## O Voltar do aparelho fecha o cartão do nome, se estiver aberto.
func handle_back() -> bool:
	if _name_card.visible:
		_name_card.close()
		return true
	return false


func _on_ready_pressed() -> void:
	if _saving:
		return
	if Session.player != null and not Session.player.has_name():
		_name_card.open()
		return
	_saving = true
	_message.hide()
	_ready_button.text = SAVING_TEXT
	_ready_button.disabled = true
	var result: Result = await Session.update_appearance(_editor.draft)
	_saving = false
	_ready_button.text = READY_TEXT
	_ready_button.disabled = false
	if not result.ok:
		_message.text = result.error
		_message.show()
		return
	done.emit()


func _on_name_confirmed(tamer_name: String) -> void:
	_name_card.set_busy(true)
	var named := Result.success(null)
	if not Session.player.has_name():
		named = await Session.set_tamer_name(tamer_name)
	if named.ok:
		named = await Session.update_appearance(_editor.draft)
	_name_card.set_busy(false)
	if not named.ok:
		_name_card.show_error(named.error)
		return
	_name_card.hide()
	done.emit()
