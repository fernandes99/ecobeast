class_name PearlPacksPanel
extends Control
## Os pacotes de Pérolas, por cima da Loja (.specs/premium-currency/04-google-play.md): um
## por linha, com as Pérolas, o bônus e o preço que a Google Play devolve. Tocar no preço
## abre o pagamento do Google pelo PearlStore; sem a Google Play, os preços ficam apagados
## e o aviso explica por quê.

const MAX_WIDTH := 656.0
const SIDE := 32.0
const RADIUS := 32.0
const STEP := 10.0
const PADDING := 34.0
const GAP := 14
const DIM_ALPHA := 0.72
const TITLE_FONT := 44
const TEXT_FONT := 22
const ROW_HEIGHT := 96.0
const ROW_RADIUS := 26
const ROW_SIDE := 18
const ICON := 56.0
const PEARLS_FONT := 30
const BONUS_FONT := 20
const PRICE_WIDTH := 180.0
const PRICE_HEIGHT := 64.0
const PRICE_FONT := 26
const BUTTON_HEIGHT := 76.0
const BUTTON_RADIUS := 24.0
const BUTTON_FONT := 28
const MESSAGE_FONT := 22
const TITLE := "Pérolas"
const SUBTITLE := "Compram visual, conforto e itens da Loja."
const PEARLS_TEXT := "%s Pérolas"
const BONUS_TEXT := "+%s de bônus"
const NO_PRICE := "—"
const BOUGHT_TEXT := "Pérolas recebidas!"

var _card := PanelContainer.new()
var _rows := VBoxContainer.new()
var _buttons: Dictionary[String, Button] = {}
var _message := Label.new()
var _close := Button.new()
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
	var body: Array[Color] = [UiPalette.HUD_SHOWCASE, UiPalette.HUD_NAVY]
	var style := ShopStyle.card_box(UiPalette.HUD_BLUE_BRIGHT, body, RADIUS, STEP)
	_card.add_theme_stylebox_override(&"panel", style.with_margins(PADDING, PADDING))
	center.add_child(_card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	_card.add_child(column)
	var title_row := ShopStyle.row(12)
	title_row.add_child(ShopStyle.coin(ICON, ShopStyle.PEARL))
	var title := Label.new()
	ShopStyle.text(title, TITLE_FONT, Color.WHITE)
	title.text = TITLE
	title_row.add_child(title)
	column.add_child(title_row)
	var subtitle := Label.new()
	ShopStyle.text(subtitle, TEXT_FONT, UiPalette.HUD_DIM, true)
	subtitle.text = SUBTITLE
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(subtitle)
	_rows.add_theme_constant_override(&"separation", 12)
	column.add_child(_rows)
	ShopStyle.text(_message, MESSAGE_FONT, UiPalette.HUD_DIM)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.hide()
	column.add_child(_message)
	_close.text = "Fechar"
	_close.custom_minimum_size.y = BUTTON_HEIGHT
	ShopStyle.bar_button(_close, BUTTON_RADIUS)
	_close.add_theme_font_override(&"font", ShopStyle.BLACK)
	_close.add_theme_font_size_override(&"font_size", BUTTON_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		_close.add_theme_color_override(state, UiPalette.HUD_ICE)
	_close.pressed.connect(close)
	column.add_child(_close)
	resized.connect(_fit_width)
	hide()


func _ready() -> void:
	PearlStore.prices_changed.connect(_show_prices)
	PearlStore.purchase_finished.connect(_on_purchase_finished)


func open() -> void:
	for row: Node in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	_buttons.clear()
	for pack: Dictionary in GameData.pearl_packs():
		_rows.add_child(_make_row(pack))
	_busy = false
	if PearlStore.available:
		_message.hide()
	else:
		show_message(PearlStore.off_text(), false)
	_show_prices()
	PearlStore.refresh_prices()
	_fit_width()
	show()


func close() -> void:
	if not _busy:
		hide()


func is_busy() -> bool:
	return _busy


func show_message(text: String, failed: bool) -> void:
	_message.text = text
	_message.add_theme_color_override(&"font_color", UiPalette.HUD_DOWN if failed else UiPalette.HUD_UP if text == BOUGHT_TEXT else UiPalette.HUD_DIM)
	_message.show()


func _make_row(pack: Dictionary) -> PanelContainer:
	var row := PanelContainer.new()
	row.custom_minimum_size.y = ROW_HEIGHT
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_TRACK
	style.set_corner_radius_all(ROW_RADIUS)
	style.content_margin_left = ROW_SIDE
	style.content_margin_right = ROW_SIDE
	style.anti_aliasing = true
	row.add_theme_stylebox_override(&"panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 14)
	row.add_child(line)
	line.add_child(ShopStyle.coin(ICON, ShopStyle.PEARL))
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = SIZE_EXPAND_FILL
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override(&"separation", 0)
	var pearls := Label.new()
	ShopStyle.text(pearls, PEARLS_FONT, Color.WHITE)
	pearls.text = PEARLS_TEXT % NumberFormat.thousands(int(pack["pearls"]))
	texts.add_child(pearls)
	var bonus := int(pack["bonus_pearls"])
	if bonus > 0:
		var bonus_label := Label.new()
		ShopStyle.text(bonus_label, BONUS_FONT, UiPalette.HUD_UP, true)
		bonus_label.text = BONUS_TEXT % NumberFormat.thousands(bonus)
		texts.add_child(bonus_label)
	line.add_child(texts)
	var buy := Button.new()
	buy.custom_minimum_size = Vector2(PRICE_WIDTH, PRICE_HEIGHT)
	buy.size_flags_vertical = SIZE_SHRINK_CENTER
	ShopStyle.gold_button(buy, BUTTON_RADIUS)
	buy.add_theme_font_override(&"font", ShopStyle.BLACK)
	buy.add_theme_font_size_override(&"font_size", PRICE_FONT)
	for state: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_focus_color", &"font_disabled_color"]:
		buy.add_theme_color_override(state, UiPalette.HUD_BROWN)
	var product_id := String(pack["product_id"])
	buy.pressed.connect(_buy.bind(product_id))
	line.add_child(buy)
	_buttons[product_id] = buy
	return row


func _show_prices() -> void:
	for product_id: String in _buttons:
		var price: String = PearlStore.prices.get(product_id, "")
		var button := _buttons[product_id]
		button.text = NO_PRICE if price.is_empty() else price
		button.disabled = price.is_empty() or _busy or not PearlStore.connected
	_close.disabled = _busy


func _buy(product_id: String) -> void:
	_busy = true
	_message.hide()
	_show_prices()
	PearlStore.buy(product_id)


func _on_purchase_finished(result: Result) -> void:
	_busy = false
	_show_prices()
	if visible:
		show_message(BOUGHT_TEXT if result.ok else result.error, not result.ok)


func _fit_width() -> void:
	_card.custom_minimum_size.x = minf(MAX_WIDTH, size.x - SIDE * 2.0)


func _on_dim_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed:
		close()
