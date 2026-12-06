extends Control
## A Loja azul (.specs/hub-start/22-shop-screen.md), aberta por cima do Hub ou por uma
## construção de Explorar: o título e as moedas; o banner de destaque; o filtro em pílulas;
## a grade de 3 colunas, que rola; e o rodapé com o Voltar e a Mochila (HudFooter). Tocar num item (ou no
## banner) abre o detalhe com o contador e o Comprar.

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
const PURCHASED_ONE := "Item comprado!"
const PURCHASED_MANY := "%d itens comprados!"
const SECONDS_PER_DAY := 86400.0

## Os filtros: null é a Todos.
var _filters: Array[ItemCategory] = []
var _buying := false

var _title := Label.new()
var _coins := PanelContainer.new()
var _coins_label := Label.new()
var _feature := ShopFeature.new()
var _pill_row := HBoxContainer.new()
var _scroll := ScrollContainer.new()
var _grid := GridContainer.new()
var _fade := TextureRect.new()
var _footer := HudFooter.new()
var _detail := ShopItemPanel.new()


func _ready() -> void:
	var back := TextureRect.new()
	back.texture = TeamShowcase._vertical([UiPalette.HUD_NAVY_DEEP, UiPalette.HUD_NAVY], [0.0, 1.0])
	TeamShowcase._stretch(back)
	add_child(back)
	_build_top_bar()
	_feature.opened.connect(_open_detail)
	add_child(_feature)
	_pill_row.add_theme_constant_override(&"separation", PILL_GAP)
	add_child(_pill_row)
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
	_filters.append(null)
	for category: ItemCategory in GameData.get_item_categories():
		if not _items_of(category).is_empty():
			_filters.append(category)
	for index: int in _filters.size():
		_pill_row.add_child(_make_pill(index))
	_pick_feature()
	resized.connect(_layout)
	Session.player_changed.connect(_refresh)
	_layout()
	_show_filter(0)


func handle_back() -> bool:
	if _buying:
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
	_coins.mouse_filter = MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.HUD_COIN_FILL
	style.border_color = UiPalette.HUD_BLUE_BRIGHT
	style.set_border_width_all(2)
	style.set_corner_radius_all(roundi(COINS_HEIGHT / 2.0))
	style.content_margin_left = 8
	style.content_margin_right = 20
	style.anti_aliasing = true
	_coins.add_theme_stylebox_override(&"panel", style)
	var row := ShopStyle.row(10)
	row.add_child(ShopStyle.coin(COINS_ICON))
	ShopStyle.text(_coins_label, COINS_FONT, Color.WHITE)
	row.add_child(_coins_label)
	_coins.add_child(row)
	add_child(_coins)


func _make_pill(index: int) -> Button:
	var pill := Button.new()
	pill.custom_minimum_size.y = PILL_HEIGHT
	pill.size_flags_horizontal = SIZE_EXPAND_FILL
	pill.focus_mode = FOCUS_NONE
	pill.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	var content := ShopStyle.row(8)
	var category := _filters[index]
	if category != null:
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
	label.text = ALL_TEXT if category == null else category.name
	content.add_child(label)
	pill.add_child(content)
	content.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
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
	_place(_pill_row, Rect2(SIDE, y, width, PILL_HEIGHT))
	y += PILL_HEIGHT + GAP - GRID_BLEED
	var footer_top := size.y - insets[3] - HudFooter.BAR_HEIGHT
	var grid := Rect2(SIDE - GRID_BLEED, y, width + GRID_BLEED * 2.0, footer_top - FOOTER_GAP - y)
	_place(_scroll, grid)
	_place(_fade, Rect2(grid.position.x, grid.end.y - FADE, grid.size.x, FADE))


static func _place(node: Control, rect: Rect2) -> void:
	node.position = rect.position
	node.size = rect.size


# --- Conteúdo ---


func _items_of(category: ItemCategory) -> Array[Item]:
	var items: Array[Item] = []
	for item: Item in GameData.get_items():
		if (category == null or item.item_category_id == category.id) and item.for_sale() and item.required_badges <= Session.player.badges:
			items.append(item)
	return items


## Um item à venda por dia, na ordem do catálogo, até as ofertas usarem o banner.
func _pick_feature() -> void:
	var items := _items_of(null)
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
	for item: Item in _items_of(_filters[index]):
		var card := ShopItemCard.make(item)
		card.pressed.connect(_open_detail.bind(item))
		_grid.add_child(card)
	_scroll.scroll_vertical = 0
	_refresh()


func _open_detail(item: Item) -> void:
	_detail.open(item)
	_refresh()


func _buy(item_id: int, quantity: int) -> void:
	_buying = true
	_footer.back.disabled = true
	_refresh()
	var result: Result = await Session.buy_item(item_id, quantity)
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
	_layout()
	for card: ShopItemCard in _grid.get_children():
		card.set_state(player.quantity_of(card.item.id), player.coins >= card.item.price)
	if _detail.item != null:
		_detail.set_state(player.quantity_of(_detail.item.id), player.coins, _buying)
