class_name BagItemPanel
extends Control
## O detalhe do item da Mochila azul (.specs/hub-start/25-bag-screen.md), por cima da tela: o
## ícone num quadro com o brilho da categoria, a etiqueta, o nome, a descrição e o "Você tem
## N", com o Fechar e, num item de Cura, o Usar. O Usar troca o conteúdo pela escolha do
## Ecobeast, com os cartões da tela Ecobeasts.

signal chosen(item_id: int, uid: String)

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")

const DIM_ALPHA := 0.72
const MAX_WIDTH := 656.0
const SIDE := 32.0
const RADIUS := 32.0
const STEP := 10.0
const PADDING := 34.0
const GAP := 12
const FRAME := Vector2(220.0, 200.0)
const FRAME_RADIUS := 26
const ICON := 160
const SMALL_ICON := 64
const TAG_FONT := 18
const TAG_RADIUS := 14
const TAG_ALPHA := 0.3
const TAG_LIGHTEN := 0.5
const NAME_FONT := 44
const TEXT_FONT := 24
const OWNED_FONT := 22
const HINT_FONT := 22
const MESSAGE_FONT := 22
const PICK_TITLE_FONT := 32
const PICK_GAP := 20
const ROW_GAP := 14
const BUTTON_HEIGHT := 76.0
const BUTTON_RADIUS := 24.0
const BUTTON_FONT := 28
const USE_FONT := 30
const CLOSE_WIDTH := 200.0
const OWNED_TEXT := "Você tem %d"
const PICK_TEXT := "Usar %s em:"
const CAPTURE_HINT := "Só dá para usar numa luta."
const OTHER_HINT := "Serve para uma missão."

var item: Item = null

var _owned_count := 0
var _busy := false
var _card := PanelContainer.new()
var _detail := VBoxContainer.new()
var _pick := VBoxContainer.new()
var _frame_glow := TextureRect.new()
var _icon: ItemIcon = ICON_SCENE.instantiate()
var _small_icon: ItemIcon = ICON_SCENE.instantiate()
var _tag := PanelContainer.new()
var _tag_label := Label.new()
var _name := Label.new()
var _description := Label.new()
var _owned := Label.new()
var _hint := Label.new()
var _close := Button.new()
var _use := Button.new()
var _message := Label.new()
var _pick_title := Label.new()
var _rows := VBoxContainer.new()
var _pick_message := Label.new()
var _pick_back := Button.new()


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_NAVY_DEEP, DIM_ALPHA)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	center.add_child(_card)
	var pages := VBoxContainer.new()
	_card.add_child(pages)
	pages.add_child(_detail)
	pages.add_child(_pick)
	_build_detail()
	_build_pick()
	resized.connect(_fit_width)
	hide()


func open(bag_item: Item) -> void:
	item = bag_item
	var color := ShopStyle.category_color(item.item_category_id)
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	var style := ShopStyle.card_box(color, body, RADIUS, STEP)
	_card.add_theme_stylebox_override(&"panel", style.with_margins(PADDING, PADDING))
	_frame_glow.texture = TeamShowcase._radial(color)
	_icon.set_item(item)
	_small_icon.set_item(item)
	(_tag.get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color = Color(color, TAG_ALPHA)
	_tag_label.add_theme_color_override(&"font_color", color.lightened(TAG_LIGHTEN))
	_tag_label.text = ShopStyle.category_name(item.item_category_id).to_upper()
	_tag.visible = not _tag_label.text.is_empty()
	_name.text = item.name
	_description.text = item.description
	var usable := item.can_be_used()
	_use.visible = usable
	_hint.visible = not usable
	_hint.text = CAPTURE_HINT if item.can_capture() else OTHER_HINT
	_message.hide()
	_show_detail()
	_fit_width()
	show()


func close() -> void:
	hide()


## O Voltar do aparelho: da escolha volta ao detalhe; do detalhe, fecha.
func step_back() -> void:
	if _pick.visible:
		_show_detail()
	else:
		close()


func set_state(owned: int, busy: bool) -> void:
	_owned_count = owned
	_busy = busy
	_owned.text = OWNED_TEXT % owned
	_use.disabled = owned == 0 or busy
	_close.disabled = busy
	_pick_back.disabled = busy
	for row: Node in _rows.get_children():
		(row as Control).mouse_filter = MOUSE_FILTER_IGNORE if busy else MOUSE_FILTER_PASS


## Depois de usar: o detalhe volta com a mensagem.
func show_used(text: String) -> void:
	_show_detail()
	_message.text = text
	_message.show()


## O erro aparece na escolha, para tentar outro Ecobeast.
func show_error(text: String) -> void:
	_pick_message.text = text
	_pick_message.show()


func _show_detail() -> void:
	_pick.hide()
	_detail.show()


func _open_pick() -> void:
	if _busy or _owned_count == 0:
		return
	_pick_title.text = PICK_TEXT % item.name
	for row: Node in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	for creature: CreatureInstance in Session.player.party:
		var row := TeamRow.new()
		row.set_creature(creature)
		row.tapped.connect(_choose.bind(creature.uid))
		_rows.add_child(row)
	_message.hide()
	_pick_message.hide()
	_detail.hide()
	_pick.show()


func _choose(uid: String) -> void:
	if not _busy:
		chosen.emit(item.id, uid)


func _fit_width() -> void:
	_card.custom_minimum_size.x = minf(MAX_WIDTH, size.x - SIDE * 2.0)


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and not _busy:
		close()


# --- Montagem ---


func _build_detail() -> void:
	_detail.add_theme_constant_override(&"separation", GAP)
	_detail.add_child(_build_frame())
	_build_tag()
	_detail.add_child(_tag)
	for label: Label in [_name, _description, _owned, _hint]:
		_center_text(label)
		_detail.add_child(label)
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	ShopStyle.text(_description, TEXT_FONT, UiPalette.HUD_DIM, true)
	ShopStyle.text(_owned, OWNED_FONT, UiPalette.HUD_ICE)
	ShopStyle.text(_hint, HINT_FONT, UiPalette.HUD_GEAR, true)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override(&"separation", 16)
	_bar_button(_close, "Fechar")
	_close.pressed.connect(close)
	buttons.add_child(_close)
	_use.text = "Usar"
	_use.custom_minimum_size.y = BUTTON_HEIGHT
	_use.size_flags_horizontal = SIZE_EXPAND_FILL
	ShopStyle.gold_button(_use, BUTTON_RADIUS)
	_use.add_theme_font_override(&"font", ShopStyle.BLACK)
	_use.add_theme_font_size_override(&"font_size", USE_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		_use.add_theme_color_override(state, UiPalette.HUD_BROWN)
	_use.pressed.connect(_open_pick)
	buttons.add_child(_use)
	_detail.add_child(buttons)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_UP)
	_center_text(_message)
	_message.hide()
	_detail.add_child(_message)


func _build_frame() -> PanelContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = FRAME
	frame.size_flags_horizontal = SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_TRACK
	style.set_corner_radius_all(FRAME_RADIUS)
	style.anti_aliasing = true
	frame.add_theme_stylebox_override(&"panel", style)
	TeamShowcase._stretch(_frame_glow)
	frame.add_child(_frame_glow)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	frame.add_child(center)
	_icon.icon_size = ICON
	_icon.mouse_filter = MOUSE_FILTER_IGNORE
	center.add_child(_icon)
	return frame


func _build_tag() -> void:
	_tag.size_flags_horizontal = SIZE_SHRINK_CENTER
	_tag.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(TAG_RADIUS)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	style.anti_aliasing = true
	_tag.add_theme_stylebox_override(&"panel", style)
	ShopStyle.text(_tag_label, TAG_FONT, Color.WHITE)
	_tag.add_child(_tag_label)


func _build_pick() -> void:
	_pick.add_theme_constant_override(&"separation", PICK_GAP)
	var head := HBoxContainer.new()
	head.add_theme_constant_override(&"separation", 14)
	_small_icon.icon_size = SMALL_ICON
	_small_icon.mouse_filter = MOUSE_FILTER_IGNORE
	head.add_child(_small_icon)
	ShopStyle.text(_pick_title, PICK_TITLE_FONT, Color.WHITE)
	_pick_title.size_flags_horizontal = SIZE_EXPAND_FILL
	_pick_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pick_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(_pick_title)
	_pick.add_child(head)
	_rows.add_theme_constant_override(&"separation", ROW_GAP)
	_pick.add_child(_rows)
	ShopStyle.text(_pick_message, MESSAGE_FONT, UiPalette.HUD_DOWN)
	_center_text(_pick_message)
	_pick_message.hide()
	_pick.add_child(_pick_message)
	_bar_button(_pick_back, "Voltar")
	_pick_back.size_flags_horizontal = SIZE_SHRINK_CENTER
	_pick_back.pressed.connect(_show_detail)
	_pick.add_child(_pick_back)
	_pick.hide()


func _bar_button(button: Button, text: String) -> void:
	button.text = text
	button.custom_minimum_size = Vector2(CLOSE_WIDTH, BUTTON_HEIGHT)
	ShopStyle.bar_button(button, BUTTON_RADIUS)
	button.add_theme_font_override(&"font", ShopStyle.BLACK)
	button.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		button.add_theme_color_override(state, UiPalette.HUD_ICE)


static func _center_text(label: Label) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
