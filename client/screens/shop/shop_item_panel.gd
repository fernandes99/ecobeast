class_name ShopItemPanel
extends Control
## O detalhe do item da Loja (.specs/hub-start/16-figma-shop.md), por cima da grade: o ícone,
## o nome, a descrição, o "Você tem N" e o Fechar e o Comprar com o preço. Continua aberto
## depois da compra, para comprar de novo.

signal buy_pressed(item_id: int)

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")
const REGULAR := preload("res://ui/theme/fonts/nunito_regular.tres")
const COIN := preload("res://assets/ui/hud_icons/coin.png")

const DIM := 0.6
const WIDTH := 560.0
const RADIUS := 24
const MARGIN := 32
const FRAME_HEIGHT := 150.0
const FRAME_RADIUS := 16
const ICON := 96
const NAME_FONT := 30
const TEXT_FONT := 22
const OWNED_FONT := 20
const OWNED_ALPHA := 0.7
const BUTTON_HEIGHT := 64.0
const BUTTON_FONT := 24
const COIN_SIZE := 30.0
const OWNED_TEXT := "Você tem %d"

var item: Item = null

var _icon: ItemIcon = ICON_SCENE.instantiate()
var _name := Label.new()
var _description := Label.new()
var _owned := Label.new()
var _message := Label.new()
var _buy := Button.new()
var _close := Button.new()
var _price := Label.new()


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.HUD_DARK, DIM)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	var center := CenterContainer.new()
	center.mouse_filter = MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size.x = WIDTH
	var style := ShopItemCard.flat(UiPalette.HUD_CREAM, RADIUS)
	style.set_content_margin_all(MARGIN)
	card.add_theme_stylebox_override(&"panel", style)
	center.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 16)
	card.add_child(column)
	var frame := PanelContainer.new()
	frame.custom_minimum_size.y = FRAME_HEIGHT
	frame.add_theme_stylebox_override(&"panel", ShopItemCard.flat(UiPalette.HUD_BAR_PANEL, FRAME_RADIUS))
	column.add_child(frame)
	var frame_center := CenterContainer.new()
	frame.add_child(frame_center)
	_icon.icon_size = ICON
	frame_center.add_child(_icon)
	for label: Label in [_name, _description, _owned, _message]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)
	ShopItemCard.ink(_name, NAME_FONT)
	ShopItemCard.ink(_description, TEXT_FONT)
	_description.add_theme_font_override(&"font", REGULAR)
	ShopItemCard.ink(_owned, OWNED_FONT, Color(UiPalette.HUD_INK, OWNED_ALPHA))
	_message.hide()
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	column.add_child(buttons)
	pill(_close, UiPalette.HUD_PILL, UiPalette.HUD_INK)
	_close.text = "Fechar"
	_close.pressed.connect(close)
	buttons.add_child(_close)
	pill(_buy, UiPalette.HUD_GOLD, UiPalette.HUD_BROWN)
	_buy.pressed.connect(func() -> void: buy_pressed.emit(item.id))
	buttons.add_child(_buy)
	var buy_row := HBoxContainer.new()
	buy_row.mouse_filter = MOUSE_FILTER_IGNORE
	buy_row.alignment = BoxContainer.ALIGNMENT_CENTER
	buy_row.add_theme_constant_override(&"separation", 8)
	buy_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_buy.add_child(buy_row)
	var buy_text := Label.new()
	ShopItemCard.ink(buy_text, BUTTON_FONT, UiPalette.HUD_BROWN)
	buy_text.text = "Comprar"
	buy_row.add_child(buy_text)
	var coin := TextureRect.new()
	coin.texture = COIN
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	coin.custom_minimum_size = Vector2(COIN_SIZE, COIN_SIZE)
	coin.size_flags_vertical = SIZE_SHRINK_CENTER
	coin.mouse_filter = MOUSE_FILTER_IGNORE
	buy_row.add_child(coin)
	ShopItemCard.ink(_price, BUTTON_FONT, UiPalette.HUD_BROWN)
	buy_row.add_child(_price)
	hide()


func open(shop_item: Item) -> void:
	item = shop_item
	_icon.set_item(item)
	_name.text = item.name
	_description.text = item.description
	_price.text = NumberFormat.thousands(item.price)
	_message.hide()
	show()


func close() -> void:
	hide()


func set_state(owned: int, can_buy: bool, busy: bool) -> void:
	_owned.text = OWNED_TEXT % owned
	_buy.disabled = not can_buy or busy
	_close.disabled = busy


func show_message(text: String, failed: bool) -> void:
	_message.text = text
	ShopItemCard.ink(_message, OWNED_FONT, UiPalette.DANGER if failed else UiPalette.HUD_BROWN)
	_message.show()


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and not _close.disabled:
		close()


## O botão em pílula lisa, como as do filtro; desligado, cinza.
static func pill(button: Button, fill: Color, text: Color) -> void:
	button.custom_minimum_size.y = BUTTON_HEIGHT
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	button.focus_mode = FOCUS_NONE
	button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var radius := roundi(BUTTON_HEIGHT / 2.0)
	var normal := ShopItemCard.flat(fill, radius)
	var pressed := ShopItemCard.flat(fill.darkened(0.08), radius)
	var disabled := ShopItemCard.flat(UiPalette.HUD_DISABLED, radius)
	for state: StringName in [&"normal", &"hover", &"focus"]:
		button.add_theme_stylebox_override(state, normal)
	button.add_theme_stylebox_override(&"pressed", pressed)
	button.add_theme_stylebox_override(&"hover_pressed", pressed)
	button.add_theme_stylebox_override(&"disabled", disabled)
	button.add_theme_font_override(&"font", ShopItemCard.BOLD)
	button.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		button.add_theme_color_override(state, text)
