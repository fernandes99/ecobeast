class_name ShopItemPanel
extends Control
## O detalhe do item da Loja azul (.specs/hub-start/22-shop-screen.md), por cima da tela: o
## ícone num quadro com o brilho da categoria, a etiqueta da categoria, o nome, a descrição,
## o "Você tem N", o contador e o Fechar e o Comprar com o preço total. Segurar o "−" ou o
## "+" repete o toque. Continua aberto depois da compra, para comprar de novo. Um item com
## preço nas duas moedas ganha a escolha entre Moedas e Pérolas (premium-currency/03).

signal buy_pressed(item_id: int, quantity: int, currency: StringName)

const ICON_SCENE := preload("res://ui/components/item_icon.tscn")

const MAX_QUANTITY := 99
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
const TAG_FONT := 18
const TAG_RADIUS := 14
const TAG_ALPHA := 0.3
const TAG_LIGHTEN := 0.5
const NAME_FONT := 44
const TEXT_FONT := 24
const OWNED_FONT := 22
const OWNED_ALPHA := 0.8
const OWNED_TEXT := "Você tem %d"
const STEPPER := 64.0
const STEPPER_RADIUS := 20.0
const STEPPER_MARK := Vector2(22.0, 4.0)
const VALUE_WIDTH := 90.0
const VALUE_FONT := 40
const BUTTON_HEIGHT := 76.0
const BUTTON_RADIUS := 24.0
const BUTTON_FONT := 28
const BUY_FONT := 30
const CLOSE_WIDTH := 200.0
const COIN_SIZE := 40.0
const MESSAGE_FONT := 22
const REPEAT_DELAY := 0.45
const REPEAT_EVERY := 0.08
const DISABLED_ALPHA := 0.4
const CURRENCY_HEIGHT := 56.0
const CURRENCY_FONT := 24
const CURRENCY_ICON := 30.0
const CURRENCY_GLOW := 8
const CURRENCIES: Array[StringName] = [&"coins", &"pearls"]
const CURRENCY_NAMES: Array[String] = ["Moedas", "Pérolas"]

var item: Item = null
var quantity := 1
var currency := &"coins"

var _card := PanelContainer.new()
var _frame_glow := TextureRect.new()
var _icon: ItemIcon = ICON_SCENE.instantiate()
var _tag := PanelContainer.new()
var _tag_label := Label.new()
var _name := Label.new()
var _description := Label.new()
var _owned := Label.new()
var _minus := Button.new()
var _plus := Button.new()
var _value := Label.new()
var _close := Button.new()
var _buy := Button.new()
var _price := Label.new()
var _message := Label.new()
var _repeat := Timer.new()
var _repeat_step := 0
var _max_quantity := 1
var _coins := 0
var _pearls := 0
var _currency_row := HBoxContainer.new()
var _buy_icon: TextureRect = null
var _busy := false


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
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	_card.add_child(column)
	column.add_child(_build_frame())
	_build_tag()
	column.add_child(_tag)
	for label: Label in [_name, _description, _owned]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		column.add_child(label)
	ShopStyle.text(_name, NAME_FONT, Color.WHITE)
	ShopStyle.text(_description, TEXT_FONT, UiPalette.HUD_DIM, true)
	ShopStyle.text(_owned, OWNED_FONT, Color(UiPalette.HUD_ICE, OWNED_ALPHA))
	column.add_child(_build_currencies())
	column.add_child(_build_counter())
	column.add_child(_build_buttons())
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_UP)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.hide()
	column.add_child(_message)
	_repeat.one_shot = true
	_repeat.timeout.connect(_on_repeat)
	add_child(_repeat)
	resized.connect(_fit_width)
	hide()


func open(shop_item: Item, pearls_first := false) -> void:
	item = shop_item
	quantity = 1
	_currency_row.visible = item.for_sale() and item.for_pearls()
	_pick_currency(&"pearls" if item.for_pearls() and (pearls_first or not item.for_sale()) else &"coins")
	var color := ShopStyle.category_color(item.item_category_id)
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	var style := ShopStyle.card_box(color, body, RADIUS, STEP)
	_card.add_theme_stylebox_override(&"panel", style.with_margins(PADDING, PADDING))
	_frame_glow.texture = TeamShowcase._radial(color)
	_icon.set_item(item)
	(_tag.get_theme_stylebox(&"panel") as StyleBoxFlat).bg_color = Color(color, TAG_ALPHA)
	_tag_label.add_theme_color_override(&"font_color", color.lightened(TAG_LIGHTEN))
	_tag_label.text = ShopStyle.category_name(item.item_category_id).to_upper()
	_tag.visible = not _tag_label.text.is_empty()
	_name.text = item.name
	_description.text = item.description
	_message.hide()
	_fit_width()
	show()


func close() -> void:
	_repeat.stop()
	hide()


## O contador vai de 1 até 99 ou até o que o saldo paga, o que vier antes.
func set_state(owned: int, coins: int, pearls: int, busy: bool) -> void:
	_owned.text = OWNED_TEXT % owned
	_coins = coins
	_pearls = pearls
	_busy = busy
	_show_quantity()


func reset_quantity() -> void:
	quantity = 1


## O Comprar e o Fechar, para o tour (hub-tour/05).
func buy_rect() -> Rect2:
	return _buy.get_global_rect()


func close_rect() -> Rect2:
	return _close.get_global_rect()


func can_pay_one() -> bool:
	return item != null and (_pearls if currency == &"pearls" else _coins) >= _unit_price()


func _show_quantity() -> void:
	var balance := _pearls if currency == &"pearls" else _coins
	@warning_ignore("integer_division")
	_max_quantity = clampi(balance / maxi(_unit_price(), 1), 1, MAX_QUANTITY)
	quantity = clampi(quantity, 1, _max_quantity)
	_value.text = str(quantity)
	_price.text = NumberFormat.thousands(_unit_price() * quantity)
	_set_enabled(_minus, quantity > 1 and not _busy)
	_set_enabled(_plus, quantity < _max_quantity and not _busy)
	_buy.disabled = balance < _unit_price() * quantity or _busy
	_close.disabled = _busy
	for button: Button in _currency_row.get_children():
		button.disabled = _busy


func _unit_price() -> int:
	return item.pearl_price if currency == &"pearls" else item.price


func _pick_currency(picked: StringName) -> void:
	currency = picked
	if _buy_icon != null:
		_buy_icon.texture = ShopStyle.currency_icon(currency)
	for index: int in _currency_row.get_child_count():
		_paint_currency(_currency_row.get_child(index) as Button, CURRENCIES[index] == currency)
	_show_quantity()


func show_message(text: String, failed: bool) -> void:
	_message.text = text
	_message.add_theme_color_override(&"font_color", UiPalette.HUD_DOWN if failed else UiPalette.HUD_UP)
	_message.show()


func _fit_width() -> void:
	_card.custom_minimum_size.x = minf(MAX_WIDTH, size.x - SIDE * 2.0)


# --- Montagem ---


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


func _build_counter() -> HBoxContainer:
	var counter := ShopStyle.row(18)
	counter.mouse_filter = MOUSE_FILTER_PASS
	_style_stepper(_minus, false)
	_minus.button_down.connect(_start_repeat.bind(-1))
	counter.add_child(_minus)
	ShopStyle.text(_value, VALUE_FONT, Color.WHITE)
	_value.custom_minimum_size.x = VALUE_WIDTH
	_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	counter.add_child(_value)
	_style_stepper(_plus, true)
	_plus.button_down.connect(_start_repeat.bind(1))
	counter.add_child(_plus)
	for button: Button in [_minus, _plus]:
		button.button_up.connect(_repeat.stop)
	return counter


## O "−" e o "+" são desenhados, iguais em qualquer fonte.
func _style_stepper(button: Button, plus: bool) -> void:
	button.custom_minimum_size = Vector2(STEPPER, STEPPER)
	ShopStyle.bar_button(button, STEPPER_RADIUS)
	var mark := Control.new()
	mark.mouse_filter = MOUSE_FILTER_IGNORE
	mark.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mark.draw.connect(func() -> void:
		var center := mark.size / 2.0 - Vector2(0.0, ShopStyle.SHADOW / 2.0)
		mark.draw_rect(Rect2(center - STEPPER_MARK / 2.0, STEPPER_MARK), UiPalette.HUD_ICE)
		if plus:
			var upright := Vector2(STEPPER_MARK.y, STEPPER_MARK.x)
			mark.draw_rect(Rect2(center - upright / 2.0, upright), UiPalette.HUD_ICE))
	button.add_child(mark)


func _build_currencies() -> HBoxContainer:
	_currency_row.add_theme_constant_override(&"separation", 12)
	for index: int in CURRENCIES.size():
		var button := Button.new()
		button.custom_minimum_size.y = CURRENCY_HEIGHT
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.focus_mode = FOCUS_NONE
		button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		var content := ShopStyle.row(8)
		content.add_child(ShopStyle.coin(CURRENCY_ICON, ShopStyle.currency_icon(CURRENCIES[index])))
		var label := Label.new()
		label.name = "Text"
		ShopStyle.text(label, CURRENCY_FONT, UiPalette.HUD_DIM)
		label.text = CURRENCY_NAMES[index]
		content.add_child(label)
		button.add_child(content)
		content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		button.pressed.connect(_pick_currency.bind(CURRENCIES[index]))
		_currency_row.add_child(button)
	return _currency_row


func _paint_currency(button: Button, on: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_BRIGHT if on else UiPalette.HUD_BLUE_DISC
	style.border_color = UiPalette.HUD_ICE if on else UiPalette.HUD_BLUE
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(CURRENCY_HEIGHT / 2.0))
	style.anti_aliasing = true
	if on:
		style.shadow_color = Color(UiPalette.HUD_BLUE_BRIGHT, UiPalette.HUD_GLOW_ALPHA)
		style.shadow_size = CURRENCY_GLOW
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		button.add_theme_stylebox_override(state, style)
	var label := button.find_child("Text", true, false) as Label
	label.add_theme_color_override(&"font_color", Color.WHITE if on else UiPalette.HUD_DIM)


func _build_buttons() -> HBoxContainer:
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	_close.text = "Fechar"
	_close.custom_minimum_size = Vector2(CLOSE_WIDTH, BUTTON_HEIGHT)
	ShopStyle.bar_button(_close, BUTTON_RADIUS)
	_close.add_theme_font_override(&"font", ShopStyle.BLACK)
	_close.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		_close.add_theme_color_override(state, UiPalette.HUD_ICE)
	_close.pressed.connect(close)
	buttons.add_child(_close)
	_buy.custom_minimum_size.y = BUTTON_HEIGHT
	_buy.size_flags_horizontal = SIZE_EXPAND_FILL
	ShopStyle.gold_button(_buy, BUTTON_RADIUS)
	var buy_row := ShopStyle.row(12)
	var buy_text := Label.new()
	ShopStyle.text(buy_text, BUY_FONT, UiPalette.HUD_BROWN)
	buy_text.text = "Comprar"
	buy_row.add_child(buy_text)
	_buy_icon = ShopStyle.coin(COIN_SIZE)
	buy_row.add_child(_buy_icon)
	ShopStyle.text(_price, BUY_FONT, UiPalette.HUD_BROWN)
	buy_row.add_child(_price)
	_buy.add_child(buy_row)
	buy_row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_buy.pressed.connect(func() -> void: buy_pressed.emit(item.id, quantity, currency))
	buttons.add_child(_buy)
	return buttons


# --- O contador ---


func _start_repeat(step: int) -> void:
	if _busy:
		return
	_repeat_step = step
	_change(step)
	_repeat.start(REPEAT_DELAY)


func _on_repeat() -> void:
	var before := quantity
	_change(_repeat_step)
	if quantity != before:
		_repeat.start(REPEAT_EVERY)


func _change(step: int) -> void:
	var wanted := clampi(quantity + step, 1, _max_quantity)
	if wanted == quantity:
		return
	quantity = wanted
	_message.hide()
	_show_quantity()


func _set_enabled(button: Button, enabled: bool) -> void:
	button.disabled = not enabled
	button.modulate.a = 1.0 if enabled else DISABLED_ALPHA


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and not _close.disabled:
		close()
