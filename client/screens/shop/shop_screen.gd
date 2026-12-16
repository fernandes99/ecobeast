extends Control
## A Loja azul (.specs/hub-start/22-shop-screen.md), aberta por cima do Hub ou por uma
## construção de Explorar: o título e as moedas; o banner de destaque; o filtro em pílulas;
## a grade de 3 colunas, que rola; e o rodapé com o Voltar e a Mochila (HudFooter). Tocar num item (ou no
## banner) abre o detalhe com o contador e o Comprar. O topo mostra as moedas e as Pérolas, e o
## filtro Pérolas, logo depois do Todos, lista o que se compra com elas (premium-currency/03).
## Tocar no saldo abre os pacotes de Pérolas da Google Play (premium-currency/04).

const SIDE := 32.0
const TOP_GAP := 24.0
const BAR := 76.0
const TITLE_FONT := 44
const COINS_HEIGHT := 52.0
const COINS_FONT := 26
const COINS_ICON := 38.0
const GAP := 32.0
const PILL_HEIGHT := 56.0
const PILL_GAP := 12
const PILL_FONT := 24
const PILL_DOT := 14.0
const PILL_GLOW := 8
const COLUMNS := 3
const GRID_GAP := 16
## O contorno e o degrau dos cartões passam da borda: a rolagem tem essa folga.
const GRID_BLEED := 4
const GRID_BLEED_BOTTOM := 12
const FADE := 60.0
const FOOTER_GAP := 16.0
const ALL_TEXT := "Todos"
const PEARLS_TEXT := "Pérolas"
const PILL_ICON := 26.0
const PILL_PAD := 20.0
const PLUS := 30.0
const PLUS_FONT := 26
const PURCHASED_ONE := "Item comprado!"
const PURCHASED_MANY := "%d itens comprados!"
const SECONDS_PER_DAY := 86400.0
const BUY_TARGET := "shop:buy"
const BACK_TARGET := "button:back"
const ITEM_TARGET := "shop:item:"
const NO_COINS := "no_coins"

## Os filtros: null é a Todos (e a Pérolas, no _pearl_index).
var _filters: Array[ItemCategory] = []
var _buying := false
## O índice do filtro Pérolas; -1 sem nada à venda em Pérolas.
var _pearl_index := -1
var _pearls_on := false
var _start_pearls := false

var _title := Label.new()
var _coins := PanelContainer.new()
var _coins_label := Label.new()
var _pearls_label := Label.new()
var _feature := ShopFeature.new()
var _pill_scroll := ScrollContainer.new()
var _pill_row := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _grid := GridContainer.new()
var _fade := TextureRect.new()
var _footer := HudFooter.new()
var _detail := ShopItemPanel.new()
var _packs := PearlPacksPanel.new()


## params.filter = &"pearls" abre no filtro Pérolas (a pílula das Pérolas da Home).
func setup(params: Dictionary) -> void:
	_start_pearls = params.get("filter", &"") == &"pearls"


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	_build_top_bar()
	_feature.opened.connect(_open_detail)
	add_child(_feature)
	_pill_row.add_theme_constant_override(&"separation", PILL_GAP)
	_pill_row.size_flags_horizontal = SIZE_EXPAND_FILL
	_pill_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_pill_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var glow_room := MarginContainer.new()
	glow_room.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		glow_room.add_theme_constant_override(side, PILL_GLOW)
	glow_room.add_child(_pill_row)
	_pill_scroll.add_child(glow_room)
	add_child(_pill_scroll)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	var bleed := MarginContainer.new()
	bleed.size_flags_horizontal = SIZE_EXPAND_FILL
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top"]:
		bleed.add_theme_constant_override(side, GRID_BLEED)
	bleed.add_theme_constant_override(&"margin_bottom", GRID_BLEED_BOTTOM)
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override(&"h_separation", GRID_GAP)
	_grid.add_theme_constant_override(&"v_separation", GRID_GAP)
	bleed.add_child(_grid)
	_scroll.add_child(bleed)
	add_child(_scroll)
	_fade.texture = TeamShowcase._vertical([Color(UiPalette.HUD_NAVY, 0.0), UiPalette.HUD_NAVY], [0.0, 1.0])
	_fade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fade.stretch_mode = TextureRect.STRETCH_SCALE
	_fade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_fade)
	_footer.back.pressed.connect(Router.back)
	_footer.add_button("Mochila").pressed.connect(Router.push.bind(&"bag"))
	add_child(_footer)
	_detail.buy_pressed.connect(_buy)
	add_child(_detail)
	add_child(_packs)
	_filters.append(null)
	for category: ItemCategory in GameData.get_item_categories():
		if not _items_of(category).is_empty():
			_filters.append(category)
	if not _items_of(null, true).is_empty():
		_pearl_index = 1
		_filters.insert(_pearl_index, null)
	for index: int in _filters.size():
		_pill_row.add_child(_make_pill(index))
	_pick_feature()
	resized.connect(_layout)
	Session.player_changed.connect(_refresh)
	_layout()
	_show_filter(_pearl_index if _start_pearls and _pearl_index >= 0 else 0)


## Os alvos do tour (hub-tour/05): o cartão do item na grade, o Comprar e o Voltar, que com o
## painel aberto é o Fechar dele.
func tutorial_target_rect(target: String) -> Rect2:
	if target == BUY_TARGET:
		return _detail.buy_rect() if _detail.visible else Rect2()
	if target == BACK_TARGET:
		return _detail.close_rect() if _detail.visible else _footer.back.get_global_rect()
	if not target.begins_with(ITEM_TARGET) or _detail.visible:
		return Rect2()
	for card: ShopItemCard in _grid.get_children():
		if card.item.slug == target.trim_prefix(ITEM_TARGET) and not card.is_queued_for_deletion():
			_scroll.ensure_control_visible(card)
			return card.get_global_rect().intersection(_scroll.get_global_rect())
	return Rect2()


func tutorial_set_quantity(quantity: int) -> void:
	if _detail.visible:
		_detail.quantity = quantity
		_refresh()


func tutorial_skip(condition: String) -> bool:
	return condition == NO_COINS and _detail.visible and not _detail.can_pay_one()


func handle_back() -> bool:
	if _buying:
		return true
	if _packs.visible:
		_packs.close()
		return true
	if _detail.visible:
		_detail.close()
		return true
	return false


# --- Montagem ---


func _build_top_bar() -> void:
	ShopStyle.text(_title, TITLE_FONT, UiPalette.HUD_ICE)
	_title.text = "Loja"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_title)
	_coins.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	_coins.gui_input.connect(_on_balance_input)
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_COIN_FILL
	style.border_color = UiPalette.HUD_BLUE_BRIGHT
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(COINS_HEIGHT / 2.0))
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.anti_aliasing = true
	_coins.add_theme_stylebox_override(&"panel", style)
	var row := ShopStyle.row(10)
	row.add_child(ShopStyle.coin(COINS_ICON))
	ShopStyle.text(_coins_label, COINS_FONT, Color.WHITE)
	row.add_child(_coins_label)
	row.add_child(ShopStyle.coin(COINS_ICON, ShopStyle.PEARL))
	ShopStyle.text(_pearls_label, COINS_FONT, Color.WHITE)
	row.add_child(_pearls_label)
	row.add_child(_make_plus())
	_coins.add_child(row)
	add_child(_coins)


func _make_plus() -> Label:
	var plus := Label.new()
	ShopStyle.text(plus, PLUS_FONT, UiPalette.HUD_BROWN)
	plus.text = "+"
	plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plus.custom_minimum_size = Vector2(PLUS, PLUS)
	plus.size_flags_vertical = SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_COIN[1]
	style.set_corner_radius_all(roundi(PLUS / 2.0))
	style.anti_aliasing = true
	plus.add_theme_stylebox_override(&"normal", style)
	return plus


func _on_balance_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT and not button.pressed and not _buying:
		_packs.open()


func _make_pill(index: int) -> Button:
	var pill := Button.new()
	pill.custom_minimum_size.y = PILL_HEIGHT
	pill.size_flags_horizontal = SIZE_EXPAND_FILL
	pill.focus_mode = FOCUS_NONE
	pill.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var content := ShopStyle.row(8)
	var category := _filters[index]
	if index == _pearl_index:
		content.add_child(ShopStyle.coin(PILL_ICON, ShopStyle.PEARL))
	elif category != null:
		var dot := Control.new()
		dot.custom_minimum_size = Vector2(PILL_DOT, PILL_DOT)
		dot.size_flags_vertical = SIZE_SHRINK_CENTER
		dot.mouse_filter = MOUSE_FILTER_IGNORE
		var color := ShopStyle.category_color(category.id)
		dot.draw.connect(func() -> void: dot.draw_circle(dot.size / 2.0, PILL_DOT / 2.0, color, true, -1.0, true))
		content.add_child(dot)
	var label := Label.new()
	label.name = "Text"
	ShopStyle.text(label, PILL_FONT, UiPalette.HUD_DIM)
	if index == _pearl_index:
		label.text = PEARLS_TEXT
	else:
		label.text = ALL_TEXT if category == null else category.name
	content.add_child(label)
	pill.add_child(content)
	content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	# Sem caber todos, a fileira rola para o lado em vez de cortar os textos.
	pill.custom_minimum_size.x = content.get_combined_minimum_size().x + PILL_PAD * 2.0
	pill.pressed.connect(_show_filter.bind(index))
	return pill


func _paint_pill(pill: Button, on: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_BLUE_BRIGHT if on else UiPalette.HUD_BLUE_DISC
	style.border_color = UiPalette.HUD_ICE if on else UiPalette.HUD_BLUE
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(PILL_HEIGHT / 2.0))
	style.anti_aliasing = true
	if on:
		style.shadow_color = Color(UiPalette.HUD_BLUE_BRIGHT, UiPalette.HUD_GLOW_ALPHA)
		style.shadow_size = PILL_GLOW
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		pill.add_theme_stylebox_override(state, style)
	var label := pill.find_child("Text", true, false) as Label
	label.add_theme_color_override(&"font_color", Color.WHITE if on else UiPalette.HUD_DIM)


func _layout() -> void:
	var insets := SafeArea.screen_insets(get_viewport())
	var width := size.x - SIDE * 2.0
	var top := insets[1] + TOP_GAP
	_place(_title, Rect2(0.0, top, size.x, BAR))
	var coins := Vector2(_coins.get_combined_minimum_size().x, COINS_HEIGHT)
	_place(_coins, Rect2(Vector2(size.x - SIDE - coins.x, top + (BAR - COINS_HEIGHT) / 2.0), coins))
	var y := top + BAR + GAP
	if _feature.visible:
		_place(_feature, Rect2(SIDE, y, width, ShopFeature.HEIGHT))
		y += ShopFeature.HEIGHT + GAP
	_place(_pill_scroll, Rect2(SIDE, y, width, PILL_HEIGHT).grow(PILL_GLOW))
	y += PILL_HEIGHT + GAP - GRID_BLEED
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var grid := Rect2(SIDE - GRID_BLEED, y, width + GRID_BLEED * 2.0, footer_top - FOOTER_GAP - y)
	_place(_scroll, grid)
	_place(_fade, Rect2(grid.position.x, grid.end.y - FADE, grid.size.x, FADE))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Conteúdo ---


func _items_of(category: ItemCategory, pearls_only := false) -> Array[Item]:
	var items: Array[Item] = []
	for item: Item in GameData.get_items():
		var sold := item.for_pearls() if pearls_only else item.for_sale() or item.for_pearls()
		if (category == null or item.item_category_id == category.id) and sold and item.required_badges <= Session.player.badges:
			items.append(item)
	return items


## Um item à venda por dia, na ordem do catálogo, até as ofertas usarem o banner.
func _pick_feature() -> void:
	var items := _items_of(null).filter(func(item: Item) -> bool: return item.for_sale())
	_feature.visible = not items.is_empty()
	if items.is_empty():
		return
	var day := floori(Time.get_unix_time_from_system() / SECONDS_PER_DAY)
	_feature.set_item(items[day % items.size()])


func _show_filter(index: int) -> void:
	for pill_index: int in _pill_row.get_child_count():
		_paint_pill(_pill_row.get_child(pill_index) as Button, pill_index == index)
	for card: Node in _grid.get_children():
		_grid.remove_child(card)
		card.queue_free()
	_pearls_on = index == _pearl_index
	var items := _items_of(null, true) if _pearls_on else _items_of(_filters[index])
	for item: Item in items:
		var card := ShopItemCard.make(item, _pearls_on)
		card.pressed.connect(_open_detail.bind(item))
		_grid.add_child(card)
	_scroll.scroll_vertical = 0
	_refresh()


func _open_detail(item: Item) -> void:
	_detail.open(item, _pearls_on)
	_refresh()


func _buy(item_id: int, quantity: int, currency: StringName) -> void:
	_buying = true
	_footer.back.disabled = true
	_refresh()
	var result: Result = await Session.buy_item(item_id, quantity, currency)
	_buying = false
	_footer.back.disabled = false
	if result.ok:
		_detail.reset_quantity()
	_refresh()
	var bought := PURCHASED_ONE if quantity == 1 else PURCHASED_MANY % quantity
	_detail.show_message(bought if result.ok else result.error, not result.ok)


func _refresh() -> void:
	var player := Session.player
	# Sem jogador só se o progresso foi apagado em outro aparelho.
	if player == null:
		return
	_coins_label.text = NumberFormat.thousands(player.coins)
	_pearls_label.text = NumberFormat.thousands(player.pearls)
	_layout()
	for card: ShopItemCard in _grid.get_children():
		var balance := player.pearls if card.currency == &"pearls" else player.coins
		card.set_state(player.quantity_of(card.item.id), balance >= card.price())
	if _detail.item != null:
		_detail.set_state(player.quantity_of(_detail.item.id), player.coins, player.pearls, _buying)
